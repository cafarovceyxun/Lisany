import 'package:flutter_test/flutter_test.dart';
import 'package:lisany/data/app_state.dart';
import 'package:lisany/data/reminders.dart';
import 'package:lisany/theme.dart';
import 'package:lisany/widgets/clock_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeBackend implements ReminderBackend {
  bool grant = true;
  final scheduled = <int, PlannedReminder>{};

  @override
  Future<void> init() async {}
  @override
  Future<bool> requestPermission() async => grant;
  @override
  Future<bool?> permissionGranted() async => grant;
  @override
  Future<void> cancel(List<int> ids) async => ids.forEach(scheduled.remove);
  @override
  Future<void> schedule(PlannedReminder r) async => scheduled[r.id] = r;
  var need = <ReminderNeed>{};
  final fixed = <ReminderNeed>[];
  @override
  Future<Set<ReminderNeed>> missing() async => {...need};
  @override
  Future<void> fix(ReminderNeed n) async => fixed.add(n);
  var settingsOpened = 0;
  @override
  bool get canOpenSettings => true;
  @override
  Future<void> openSettings() async => settingsOpened++;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('planReminders', () {
    test('bu gün oxuyubsa bu günün bildirişi yoxdur', () {
      final now = DateTime(2026, 12, 8, 10);
      final a = planReminders(
        now: now,
        hour: 19,
        minute: 30,
        studiedToday: false,
        studiedYesterday: false,
        streak: 0,
      );
      expect(a, hasLength(DailyReminder.days));
      expect(a.first.at, DateTime(2026, 12, 8, 19, 30));
      final b = planReminders(
        now: now,
        hour: 19,
        minute: 30,
        studiedToday: true,
        studiedYesterday: false,
        streak: 1,
      );
      expect(b, hasLength(DailyReminder.days - 1));
      expect(b.first.at, DateTime(2026, 12, 9, 19, 30));
      // Sabahkı bildiriş seriyanı xatırladır.
      expect(b.first.body, contains('1 gündür'));
    });

    test('vaxt keçibsə bu gün üçün qoyulmur; ay sonu düzgün keçir', () {
      final a = planReminders(
        now: DateTime(2026, 12, 31, 20),
        hour: 8,
        minute: 0,
        studiedToday: false,
        studiedYesterday: true,
        streak: 5,
      );
      expect(a.first.at, DateTime(2027, 1, 1, 8));
      // Bu gün oxumayıb → sabah seriya artıq qırılıb, ümumi mətn.
      expect(a.first.body, isNot(contains('gündür')));
      expect({for (final r in a) r.id}.length, a.length);
    });

    test('dünən oxuyubsa bu günün bildirişi seriyanı xatırladır', () {
      final a = planReminders(
        now: DateTime(2026, 12, 8, 9),
        hour: 18,
        minute: 0,
        studiedToday: false,
        studiedYesterday: true,
        streak: 3,
      );
      expect(a.first.title, contains('Seriyan'));
      expect(a.first.body, contains('3 gündür'));
    });
  });

  group('DailyReminder', () {
    late DateTime now;
    late AppState state;
    late _FakeBackend backend;
    late DailyReminder r;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      now = DateTime(2026, 12, 8, 10);
      state = AppState(clock: () => now);
      await state.load();
      backend = _FakeBackend();
      r = DailyReminder(backend: backend, state: state, clock: () => now);
      await r.init();
    });
    tearDown(() {
      r.dispose();
      state.dispose();
    });

    test('susmaya görə bağlıdır, heç nə planlanmır', () {
      expect(r.enabled, isFalse);
      expect(backend.scheduled, isEmpty);
    });

    test('açanda istifadəçinin vaxtı ilə planlanır, dərsdən sonra bu gün götürülür', () async {
      await r.setTime(21, 15);
      expect(await r.setEnabled(true), isTrue);
      expect(backend.scheduled, hasLength(DailyReminder.days));
      expect(
        backend.scheduled[DailyReminder.firstId]!.at,
        DateTime(2026, 12, 8, 21, 15),
      );

      state.completeLesson(1, 90, earnedXp: 10);
      await Future<void>.delayed(Duration.zero);
      expect(backend.scheduled.containsKey(DailyReminder.firstId), isFalse);
      expect(backend.scheduled, hasLength(DailyReminder.days - 1));

      await r.setEnabled(false);
      expect(backend.scheduled, isEmpty);
    });

    test('icazə verilməsə açılmır', () async {
      backend.grant = false;
      expect(await r.setEnabled(true), isFalse);
      expect(r.enabled, isFalse);
      expect(r.permissionDenied, isTrue);
      expect(backend.scheduled, isEmpty);
      // Ayarlarda icazə verib qayıdır → istədiyi xatırlatma özü açılır.
      await r.openSettings();
      expect(backend.settingsOpened, 1);
      backend.grant = true;
      await r.resumed();
      expect((r.enabled, r.permissionDenied), (true, false));
      expect(backend.scheduled, hasLength(DailyReminder.days));
    });

    test(
      'ertələmə müddəti bildirişə gedir; dərs keçiləndə ertələnmiş silinir',
      () async {
        await r.setTime(21, 0, snooze: 30);
        await r.setEnabled(true);
        expect(backend.scheduled[DailyReminder.firstId]!.snooze, 30);
        // "Ertələ" basılıb (fon isolate-i bunu qoyur).
        final z = snoozedReminder(DateTime(2026, 12, 8, 21), 30);
        expect(
          (z.id, z.at),
          (DailyReminder.snoozeId, DateTime(2026, 12, 8, 21, 30)),
        );
        backend.scheduled[z.id] = z;
        await r.reschedule(); // açılış: hələ oxumayıb — ertələnmiş qalır
        expect(backend.scheduled.containsKey(DailyReminder.snoozeId), isTrue);
        state.completeLesson(1, 90, earnedXp: 10);
        await Future<void>.delayed(Duration.zero);
        expect(backend.scheduled.containsKey(DailyReminder.snoozeId), isFalse);
        // Siyahıda olmayan müddət qəbul olunmur.
        await r.setTime(21, 0, snooze: 7);
        expect(r.snooze, 30);
      },
    );

    test('vaxtında gəlməsi üçün icazələr: batareya dərhal soruşulur, qayıdanda yoxlanır', () async {
      backend.need = {ReminderNeed.exact, ReminderNeed.battery};
      await r.setEnabled(true);
      expect(r.missing, {ReminderNeed.exact, ReminderNeed.battery});
      expect(backend.fixed, [
        ReminderNeed.battery,
      ]); // dəqiq vaxtı istifadəçi özü açır
      backend.need = {ReminderNeed.exact};
      await r.resumed();
      expect(r.missing, {ReminderNeed.exact});
      await r.setEnabled(false);
      expect(r.missing, isEmpty);
    });

    test('ayar yadda qalır', () async {
      await r.setTime(7, 5, snooze: 15);
      await r.setEnabled(true);
      final again = DailyReminder(
        backend: backend,
        state: state,
        clock: () => now,
      );
      await again.init();
      expect((again.enabled, again.hour, again.minute), (true, 7, 5));
      expect(again.snooze, 15);
      expect(again.offered, isTrue);
      again.dispose();
    });
  });

  testWidgets('sayğac: barabanları fırladıb vaxt və ertələmə seçilir', (
    t,
  ) async {
    ReminderTime? got;
    await t.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => got = await showReminderTimeDialog(
              context,
              hour: 19,
              minute: 0,
              snooze: 10,
            ),
            child: const Text('aç'),
          ),
        ),
      ),
    );
    await t.tap(find.text('aç'));
    await t.pumpAndSettle();
    // Saat barabanı 2 sətir yuxarı: 19 → 21. Dəqiqə 1 sətir aşağı: 00 → 59 (dövrə vurur).
    await t.drag(find.byKey(const Key('wheel-hours')), const Offset(0, -124));
    await t.pumpAndSettle();
    await t.drag(find.byKey(const Key('wheel-minutes')), const Offset(0, 62));
    await t.pumpAndSettle();
    await t.ensureVisible(find.byKey(const Key('snooze-5')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('snooze-5')));
    await t.pump();
    await t.ensureVisible(find.byKey(const Key('clock-save')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('clock-save')));
    await t.pumpAndSettle();
    expect((got!.hour, got!.minute, got!.snooze), (21, 59, 5));
    // Şriftlər asinxron yüklənir (account_test-dəki kimi).
    await t.runAsync(() => Future.delayed(const Duration(milliseconds: 500)));
    await t.pumpAndSettle();
  });
}
