import 'package:material_ui/material_ui.dart';

import '../data/reminders.dart';
import '../theme.dart';
import 'clock_picker.dart';
import 'common.dart';

/// Ayarlarda: "Gündəlik xatırlatma" açarı + vaxt.
class ReminderTile extends StatelessWidget {
  const ReminderTile({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: dailyReminder,
    builder: (context, _) {
      final r = dailyReminder;
      final denied = r.permissionDenied;
      return Panel(
        child: Column(
          children: [
            Row(
              children: [
                Icon(
                  r.enabled
                      ? Icons.notifications_active_rounded
                      : Icons.notifications_none_rounded,
                  color: r.enabled ? C.accent : C.muted,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Gündəlik xatırlatma',
                        style: ui(15, weight: FontWeight.w500),
                      ),
                      Text(
                        denied
                            ? 'Bildiriş icazəsi yoxdur. Ayarlarda Lisany üçün bildirişləri aç'
                            : r.enabled
                            ? 'Hər gün ${r.timeLabel}, o gün dərs keçməmisənsə'
                            : 'Dərs vaxtını xatırladaq',
                        style: ui(12, color: denied ? C.gold : C.muted),
                      ),
                    ],
                  ),
                ),
                if (denied && !r.enabled && r.canOpenSettings)
                  TextButton(
                    key: const Key('reminder-settings'),
                    onPressed: r.openSettings,
                    child: Text(
                      'Ayarlar',
                      style: ui(15, color: C.gold, weight: FontWeight.w700),
                    ),
                  )
                else if (r.enabled)
                  TextButton(
                    key: const Key('reminder-time'),
                    onPressed: () => pickReminderTime(context),
                    child: Text(
                      r.timeLabel,
                      style: ui(15, color: C.accent, weight: FontWeight.w700),
                    ),
                  ),
                Switch(
                  key: const Key('reminder-switch'),
                  value: r.enabled,
                  activeTrackColor: C.accent,
                  onChanged: (v) =>
                      v ? enableReminder(context) : r.setEnabled(false),
                ),
              ],
            ),
            if (r.enabled)
              for (final n in r.missing) _NeedRow(n),
          ],
        ),
      );
    },
  );
}

/// Vaxtında gəlməsi üçün çatışmayan icazə: izah + "İcazə ver".
class _NeedRow extends StatelessWidget {
  final ReminderNeed need;
  const _NeedRow(this.need);

  @override
  Widget build(BuildContext context) {
    final (title, sub) = switch (need) {
      ReminderNeed.exact => (
        'Dəqiq vaxt',
        'Bildiriş seçdiyin dəqiqədə gəlsin. Ayarda «Alarmlar və xatırlatmalar»-a icazə ver.',
      ),
      ReminderNeed.battery => (
        'Batareya qənaəti',
        'Telefon Lisany-ni yatırıb bildirişi gecikdirməsin. «İcazə ver» → «İcazə ver».',
      ),
    };
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: C.gold, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: ui(14, weight: FontWeight.w500)),
                Text(sub, style: ui(12, color: C.muted)),
              ],
            ),
          ),
          TextButton(
            key: Key('reminder-fix-${need.name}'),
            onPressed: () => dailyReminder.fix(need),
            child: Text(
              'İcazə ver',
              style: ui(14, color: C.gold, weight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

/// Saat seçimi (analoq saat). Seçilməsə (ləğv) null.
Future<ReminderTime?> _askTime(BuildContext context) {
  final r = dailyReminder;
  return showReminderTimeDialog(
    context,
    hour: r.hour,
    minute: r.minute,
    snooze: r.snooze,
  );
}

Future<void> pickReminderTime(BuildContext context) async {
  final t = await _askTime(context);
  if (t != null) {
    await dailyReminder.setTime(t.hour, t.minute, snooze: t.snooze);
  }
}

/// Xatırlatmanı açır: vaxtı istifadəçi özü seçir, sonra bildiriş icazəsi istənir.
/// Saat seçilməsə xatırlatma açılmır.
Future<void> enableReminder(BuildContext context) async {
  final r = dailyReminder;
  final t = await _askTime(context);
  if (t == null) return;
  await r.setTime(t.hour, t.minute, snooze: t.snooze);
  final ok = await r.setEnabled(true);
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text(
          'Bildiriş icazəsi verilmədi. Ayarlarda Lisany üçün bildirişləri aç — sonra xatırlatma özü açılacaq.',
        ),
        action: r.canOpenSettings
            ? SnackBarAction(label: 'Ayarlar', onPressed: r.openSettings)
            : null,
      ),
    );
  }
}

/// Dərs bitəndə bir dəfə: "Hər gün xatırladaq?" Rədd edilsə və ya açılsa bir daha görünmür.
class ReminderOffer extends StatelessWidget {
  const ReminderOffer({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: dailyReminder,
    builder: (context, _) {
      final r = dailyReminder;
      if (r.offered || r.enabled) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Panel(
          padding: const EdgeInsets.fromLTRB(16, 10, 6, 10),
          borderColor: C.accent.withValues(alpha: 0.35),
          child: Row(
            children: [
              const Icon(
                Icons.notifications_active_rounded,
                color: C.accent,
                size: 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hər gün xatırladaq?',
                      style: ui(15, weight: FontWeight.w600),
                    ),
                    Text(
                      'Vaxtı özün seç — o gün dərs keçmisənsə bildiriş gəlmir',
                      style: ui(12, color: C.muted),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => enableReminder(context),
                child: Text(
                  'Vaxt seç',
                  style: ui(15, color: C.accent, weight: FontWeight.w700),
                ),
              ),
              IconButton(
                tooltip: 'Lazım deyil',
                onPressed: r.dismissOffer,
                icon: const Icon(Icons.close_rounded, color: C.faint, size: 20),
              ),
            ],
          ),
        ),
      );
    },
  );
}
