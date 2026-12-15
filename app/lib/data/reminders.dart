import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'app_state.dart';
import 'update/update_platform.dart' show androidChannelDefine;

/// Bir planlanmış xatırlatma.
class PlannedReminder {
  final int id;
  final DateTime at; // yerli vaxt
  final String title, body;

  /// "Ertələ" düyməsi neçə dəqiqə ertələyir.
  final int snooze;
  const PlannedReminder(
    this.id,
    this.at,
    this.title,
    this.body, {
    this.snooze = DailyReminder.defaultSnooze,
  });

  @override
  String toString() => 'PlannedReminder($id, $at, $title)';
}

/// Növbəti [days] gün üçün gündəlik xatırlatmalar (saf funksiya — testdə yoxlanır).
///
/// Təkrarlanan ("hər gün 19:00") bildiriş yox, hər gün üçün ayrıca bildiriş qoyulur: o gün dərs
/// keçilibsə həmin günün bildirişi götürülür ([studiedToday]). App [days] gün açılmasa
/// xatırlatmalar özü kəsilir — istifadəçini sonsuza qədər narahat etmirik.
List<PlannedReminder> planReminders({
  required DateTime now,
  required int hour,
  required int minute,
  required bool studiedToday,
  required bool studiedYesterday,
  required int streak,
  int snooze = DailyReminder.defaultSnooze,
  int days = DailyReminder.days,
}) {
  final out = <PlannedReminder>[];
  for (var d = 0; d < days; d++) {
    final at = DateTime(now.year, now.month, now.day + d, hour, minute);
    if (d == 0 && (studiedToday || !at.isAfter(now))) continue;
    // Seriya o gün hələ qırılmayıbsa onu xatırlat (bu gün: dünən oxuyubsa; sabah: bu gün oxuyubsa).
    final keep =
        streak > 0 &&
        ((d == 0 && studiedYesterday) || (d == 1 && studiedToday));
    final (title, body) = keep
        ? (
            'Seriyan qırılmasın 🔥',
            '$streak gündür ardıcıl oxuyursan. Bu gün də bir dərs və ya təkrar et.',
          )
        : _messages[(at.difference(DateTime(2026)).inDays) % _messages.length];
    out.add(
      PlannedReminder(
        DailyReminder.firstId + d,
        at,
        title,
        body,
        snooze: snooze,
      ),
    );
  }
  return out;
}

const _messages = [
  (
    'Gündəlik dərs vaxtıdır',
    'Bir neçə dəqiqə ayır: yeni sözlər və bir neçə təmrin.',
  ),
  (
    'Ərəbcə bu gün',
    'Kiçik addımlar böyük nəticə verir. Bir dərs keç və ya təkrar et.',
  ),
  (
    'Sözlər yaddan çıxmasın',
    'Qısa təkrar öyrəndiklərini yaddaşda möhkəmləndirir.',
  ),
  ('Quranın dilinə bir addım', 'Bu günün dərsi səni gözləyir.'),
  (
    '5 dəqiqə kifayətdir',
    'Bir təmrin seriyası et — gündəlik vərdiş belə yaranır.',
  ),
];

/// "Ertələ" basılanda qoyulan bildiriş.
PlannedReminder snoozedReminder(DateTime now, int minutes) => PlannedReminder(
  DailyReminder.snoozeId,
  now.add(Duration(minutes: minutes)),
  'Dərs vaxtıdır',
  '$minutes dəqiqə əvvəl ertələmişdin. İndi bir neçə dəqiqə ayır.',
  snooze: minutes,
);

/// Bildirişdəki düymə. Android-də app bağlı olanda da fon isolate-də işləyir, ona görə
/// üst səviyyə funksiyadır (`vm:entry-point`) və [AppState]-ə toxunmur.
@pragma('vm:entry-point')
Future<void> onReminderAction(NotificationResponse r) async {
  if (r.actionId != DailyReminder.snoozeAction) return;
  final m = int.tryParse(r.payload ?? '') ?? DailyReminder.defaultSnooze;
  try {
    final b = _PluginBackend();
    await b.schedule(snoozedReminder(DateTime.now(), m));
  } catch (e) {
    debugPrint('reminder snooze: $e');
  }
}

/// Bildirişin vaxtında gəlməsi üçün lazım olan əlavə icazələr (Android).
enum ReminderNeed {
  /// "Alarmlar və xatırlatmalar" — yoxdursa bildiriş gecikə bilər (Android 14+ susmaya görə yox).
  exact,

  /// Batareya optimallaşdırması — Samsung və b. app-ı yatırıb bildirişi gecikdirir.
  battery,
}

/// Bildiriş sisteminin özü (plugin). Testdə saxtası qoyulur.
abstract class ReminderBackend {
  Future<void> init();

  /// İcazə istəyir (sistem pəncərəsi). İcazə verildisə true.
  Future<bool> requestPermission();

  /// İcazə hazırda varmı (null = bilinmir).
  Future<bool?> permissionGranted();
  Future<void> cancel(List<int> ids);
  Future<void> schedule(PlannedReminder r);

  /// Telefonun bu app üçün bildiriş ayarlarını aça bilirmi (hazırda yalnız Android).
  bool get canOpenSettings;
  Future<void> openSettings();

  /// Hələ verilməmiş əlavə icazələr.
  Future<Set<ReminderNeed>> missing();

  /// Sistem pəncərəsini / ayar səhifəsini açır (nəticə app-a qayıdanda yoxlanır).
  Future<void> fix(ReminderNeed n);
}

class _PluginBackend implements ReminderBackend {
  final _p = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  static const _category = 'lisany_reminder';

  static AndroidNotificationDetails _android(int snooze) =>
      AndroidNotificationDetails(
        'daily_reminder',
        'Gündəlik xatırlatma',
        channelDescription: 'Hər gün seçdiyin vaxtda dərsi xatırladır',
        icon: 'ic_stat_lisany',
        color: const Color(0xFF2FBF71),
        actions: [
          AndroidNotificationAction(
            DailyReminder.snoozeAction,
            '$snooze dəq ertələ',
          ),
        ],
      );

  @override
  Future<void> init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    try {
      final id = (await FlutterTimezone.getLocalTimezone()).identifier;
      tz.setLocalLocation(tz.getLocation(id));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('Asia/Baku'));
    }
    await _p.initialize(
      settings: InitializationSettings(
        android: const AndroidInitializationSettings('ic_stat_lisany'),
        // İcazəni açılışda yox, istifadəçi xatırlatmanı açanda istəyirik.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestSoundPermission: false,
          requestBadgePermission: false,
          // iOS-da düymələr kateqoriyada bir dəfə təyin olunur — müddət yazılmır.
          notificationCategories: [
            DarwinNotificationCategory(
              _category,
              actions: [
                DarwinNotificationAction.plain(
                  DailyReminder.snoozeAction,
                  'Ertələ',
                ),
              ],
            ),
          ],
        ),
      ),
      onDidReceiveNotificationResponse: onReminderAction,
      onDidReceiveBackgroundNotificationResponse: onReminderAction,
    );
    _ready = true;
  }

  @override
  Future<bool> requestPermission() async {
    await init();
    if (Platform.isAndroid) {
      return await _p
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >()
              ?.requestNotificationsPermission() ??
          false;
    }
    if (Platform.isIOS) {
      return await _p
              .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin
              >()
              ?.requestPermissions(alert: true, sound: true) ??
          false;
    }
    return false;
  }

  @override
  Future<bool?> permissionGranted() async {
    await init();
    if (Platform.isAndroid) {
      return _p
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.areNotificationsEnabled();
    }
    if (Platform.isIOS) {
      final o = await _p
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.checkPermissions();
      return o?.isEnabled;
    }
    return null;
  }

  static const _system = MethodChannel('com.cafarovceyxun.lisany/system');

  @override
  bool get canOpenSettings => Platform.isAndroid;

  @override
  Future<void> openSettings() =>
      _system.invokeMethod<bool>('openNotificationSettings');

  AndroidFlutterLocalNotificationsPlugin? get _droid => _p
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  @override
  Future<Set<ReminderNeed>> missing() async {
    if (!Platform.isAndroid) return {};
    await init();
    return {
      if (await _droid?.canScheduleExactNotifications() == false)
        ReminderNeed.exact,
      // Play variantında bu icazə manifestdə yoxdur (Play siyasəti) — təklif də etmirik.
      if (androidChannelDefine != 'play' &&
          await _system.invokeMethod<bool>('isIgnoringBatteryOptimizations') ==
              false)
        ReminderNeed.battery,
    };
  }

  @override
  Future<void> fix(ReminderNeed n) async {
    if (!Platform.isAndroid) return;
    await init();
    switch (n) {
      case ReminderNeed.exact:
        await _droid?.requestExactAlarmsPermission();
      case ReminderNeed.battery:
        await _system.invokeMethod<bool>('requestIgnoreBatteryOptimizations');
    }
  }

  @override
  Future<void> cancel(List<int> ids) async {
    await init();
    for (final id in ids) {
      await _p.cancel(id: id);
    }
  }

  @override
  Future<void> schedule(PlannedReminder r) async {
    await init();
    // Dəqiq alarm icazəsi varsa seçilən dəqiqədə; yoxsa sistem bir az gecikdirə bilər.
    final exact = await _droid?.canScheduleExactNotifications() ?? false;
    await _p.zonedSchedule(
      id: r.id,
      scheduledDate: tz.TZDateTime.from(r.at, tz.local),
      notificationDetails: NotificationDetails(
        android: _android(r.snooze),
        iOS: const DarwinNotificationDetails(categoryIdentifier: _category),
      ),
      androidScheduleMode: exact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
      title: r.title,
      body: r.body,
      payload: '${r.snooze}',
    );
  }
}

/// Gündəlik dərs xatırlatması: ayar (açıq/vaxt) cihazda saxlanır, bildirişlər hər açılışda,
/// dərs keçiləndə və ayar dəyişəndə yenidən planlanır.
class DailyReminder extends ChangeNotifier with WidgetsBindingObserver {
  DailyReminder({
    required this._backend,
    required this._state,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final ReminderBackend _backend;
  final AppState _state;
  final DateTime Function() _clock;

  /// Neçə gün qabağa planlanır.
  static const days = 14;
  static const firstId = 7100;

  /// Ertələnmiş bildiriş (bir dənə; təkrar ertələnəndə üstünə yazılır).
  static const snoozeId = 7099;
  static const snoozeAction = 'snooze';
  static const snoozeChoices = [5, 10, 15, 30, 60];
  static const defaultSnooze = 10;

  static const _kOn = 'reminder.on';
  static const _kTime = 'reminder.time'; // dəqiqə (0..1439)
  static const _kOffered = 'reminder.offered';
  static const _kSnooze = 'reminder.snooze'; // dəqiqə

  SharedPreferences? _prefs;
  bool enabled = false;
  int hour = 19, minute = 0;
  int snooze = defaultSnooze;

  /// Xatırlatma açıqdır, amma sistem bildirişə icazə vermir.
  bool permissionDenied = false;

  /// "Hər gün xatırladaq?" təklifi artıq göstərilib.
  bool offered = false;

  /// İstifadəçi açmaq istədi, amma icazə yox idi: Ayarlarda icazə verib qayıdanda özü açılır.
  bool _wantOn = false;

  bool get canOpenSettings => _backend.canOpenSettings;

  /// Xatırlatma açıqdır, amma vaxtında gəlməsi üçün bu icazələr hələ yoxdur.
  Set<ReminderNeed> missing = {};

  Future<void> _checkMissing() async {
    Set<ReminderNeed> now;
    try {
      now = enabled ? await _backend.missing() : {};
    } catch (_) {
      now = {};
    }
    if (now.length != missing.length || !now.containsAll(missing)) {
      missing = now;
      notifyListeners();
    }
  }

  /// İcazəni istəyir; nəticə app-a qayıdanda ([didChangeAppLifecycleState]) yoxlanır.
  Future<void> fix(ReminderNeed n) async {
    try {
      await _backend.fix(n);
    } catch (e) {
      debugPrint('reminder fix: $e');
    }
  }

  /// Telefonun bildiriş ayarları (icazə rədd ediləndən sonra Android bir daha soruşmur).
  Future<void> openSettings() async {
    try {
      await _backend.openSettings();
    } catch (e) {
      debugPrint('reminder settings: $e');
    }
  }

  bool _studied = false;
  int _streak = 0;
  bool _started = false;

  Future<void> init() async {
    final p = _prefs = await SharedPreferences.getInstance();
    enabled = p.getBool(_kOn) ?? false;
    offered = p.getBool(_kOffered) ?? false;
    final t = p.getInt(_kTime);
    if (t != null && t >= 0 && t < 24 * 60) {
      hour = t ~/ 60;
      minute = t % 60;
    }
    final z = p.getInt(_kSnooze);
    if (z != null && snoozeChoices.contains(z)) snooze = z;
    _studied = _state.studiedToday;
    _streak = _state.streak;
    if (!_started) {
      _started = true;
      _state.addListener(_onState);
      WidgetsBinding.instance.addObserver(this);
    }
    if (enabled) unawaited(_refresh());
  }

  void _onState() {
    if (_state.studiedToday == _studied && _state.streak == _streak) return;
    _studied = _state.studiedToday;
    _streak = _state.streak;
    if (enabled) unawaited(reschedule());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Gün dəyişib / icazə Ayarlardan verilib-alınıb ola bilər.
    if (state == AppLifecycleState.resumed && (enabled || _wantOn)) {
      unawaited(_refresh());
    }
  }

  Future<void> _refresh() async {
    try {
      final ok = await _backend.permissionGranted();
      if (_wantOn && ok == true) {
        // Ayarlarda icazə verilib — istədiyi xatırlatmanı açırıq.
        _wantOn = false;
        enabled = true;
        permissionDenied = false;
        await _prefs?.setBool(_kOn, true);
        notifyListeners();
      } else if ((ok == false) != permissionDenied) {
        permissionDenied = ok == false;
        notifyListeners();
      }
    } catch (_) {}
    await _checkMissing();
    await reschedule();
  }

  /// Test üçün: app ön plana qayıdıb.
  @visibleForTesting
  Future<void> resumed() => _refresh();

  Future<bool> _granted() async {
    try {
      return await _backend.permissionGranted() == true;
    } catch (e) {
      debugPrint('reminder permission check: $e');
      return false;
    }
  }

  /// Açır/bağlayır. Açanda icazə istənir; verilməsə false qaytarır (ayar bağlı qalır).
  Future<bool> setEnabled(bool on) async {
    await _markOffered();
    if (on) {
      // İcazə artıq varsa (məs. Ayarlarda verilib) sistem pəncərəsinə ehtiyac yoxdur.
      var granted = await _granted();
      if (!granted) {
        try {
          granted = await _backend.requestPermission();
        } catch (e) {
          debugPrint('reminder permission: $e');
          granted = await _granted();
        }
      }
      permissionDenied = !granted;
      _wantOn = !granted;
      if (!granted) {
        notifyListeners();
        return false;
      }
    } else {
      permissionDenied = false;
      _wantOn = false;
    }
    enabled = on;
    await _prefs?.setBool(_kOn, on);
    notifyListeners();
    await reschedule();
    await _checkMissing();
    // Batareya: bir toxunuşluq sistem pəncərəsi — dərhal soruşuruq. Dəqiq vaxt ayar səhifəsidir,
    // onu ekrandakı siyahıdan istifadəçi özü açır.
    if (on && missing.contains(ReminderNeed.battery)) {
      await fix(ReminderNeed.battery);
    }
    return true;
  }

  Future<void> setTime(int h, int m, {int? snooze}) async {
    hour = h;
    minute = m;
    if (snooze != null && snoozeChoices.contains(snooze)) {
      this.snooze = snooze;
      await _prefs?.setInt(_kSnooze, snooze);
    }
    await _prefs?.setInt(_kTime, h * 60 + m);
    notifyListeners();
    if (enabled) await reschedule();
  }

  /// Təklif göstərildi (bir daha göstərilmir).
  Future<void> _markOffered() async {
    if (offered) return;
    offered = true;
    await _prefs?.setBool(_kOffered, true);
  }

  Future<void> dismissOffer() async {
    await _markOffered();
    notifyListeners();
  }

  /// Bütün xatırlatmaları silib yenidən qoyur. Xətalar udulur (bildiriş app-ı yıxmamalıdır).
  Future<void> reschedule() async {
    try {
      await _backend.cancel([
        for (var i = 0; i < days; i++) firstId + i,
        // Ertələnmiş bildiriş: dərs keçilibsə və ya xatırlatma bağlanıbsa lazım deyil.
        if (!enabled || _state.studiedToday) snoozeId,
      ]);
      if (!enabled) return;
      final now = _clock();
      final y = DateTime(
        now.year,
        now.month,
        now.day - 1,
      ); // təqvim günü (yay vaxtı)
      final yesterday =
          '${y.year}-${y.month.toString().padLeft(2, '0')}-${y.day.toString().padLeft(2, '0')}';
      for (final r in planReminders(
        now: now,
        hour: hour,
        minute: minute,
        studiedToday: _state.studiedToday,
        studiedYesterday: _state.lastStudyDay == yesterday,
        streak: _state.streak,
        snooze: snooze,
      )) {
        await _backend.schedule(r);
      }
    } catch (e) {
      debugPrint('reminder: $e');
    }
  }

  String get timeLabel =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  @override
  void dispose() {
    _state.removeListener(_onState);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}

/// Testlər saxta backend ilə əvəzləyir.
DailyReminder dailyReminder = DailyReminder(
  backend: _PluginBackend(),
  state: appState,
);
