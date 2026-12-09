import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/reminders.dart';
import '../theme.dart';

/// Seçilmiş xatırlatma vaxtı + ertələmə müddəti.
class ReminderTime {
  final int hour, minute, snooze;
  const ReminderTime(this.hour, this.minute, this.snooze);
}

/// Sayğac kimi vaxt seçimi: saat (00–23) və dəqiqə (00–59) barabanları fırlanır.
/// Ləğv edilsə null.
Future<ReminderTime?> showReminderTimeDialog(
  BuildContext context, {
  required int hour,
  required int minute,
  required int snooze,
}) => showDialog<ReminderTime>(
  context: context,
  builder: (_) => _CounterDialog(hour, minute, snooze),
);

String two(int v) => v.toString().padLeft(2, '0');

const _row = 62.0; // bir rəqəm sətrinin hündürlüyü
const _rows = 3; // pəncərədə görünən sətir sayı

class _CounterDialog extends StatefulWidget {
  final int hour, minute, snooze;
  const _CounterDialog(this.hour, this.minute, this.snooze);

  @override
  State<_CounterDialog> createState() => _CounterDialogState();
}

class _CounterDialogState extends State<_CounterDialog> {
  late int h = widget.hour, m = widget.minute, snooze = widget.snooze;

  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: C.surface,
    insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Hər gün saat neçədə xatırladaq?',
            textAlign: TextAlign.center,
            style: ui(17, weight: FontWeight.w600),
          ),
          const SizedBox(height: 18),
          _Counter(
            hour: h,
            minute: m,
            onHour: (v) => setState(() => h = v),
            onMinute: (v) => setState(() => m = v),
          ),
          const SizedBox(height: 22),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Bildirişdəki «Ertələ» düyməsi',
              style: ui(13, color: C.muted),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in DailyReminder.snoozeChoices)
                _Chip(
                  key: Key('snooze-$s'),
                  text: '$s dəq',
                  on: s == snooze,
                  onTap: () => setState(() => snooze = s),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Ləğv et', style: ui(15, color: C.muted)),
              ),
              const SizedBox(width: 4),
              TextButton(
                key: const Key('clock-save'),
                onPressed: () =>
                    Navigator.pop(context, ReminderTime(h, m, snooze)),
                child: Text(
                  'Saxla',
                  style: ui(15, color: C.accent, weight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

/// Sayğac pəncərəsi: iki baraban, ortada seçilmiş sətrin zolağı.
class _Counter extends StatelessWidget {
  final int hour, minute;
  final ValueChanged<int> onHour, onMinute;
  const _Counter({
    required this.hour,
    required this.minute,
    required this.onHour,
    required this.onMinute,
  });

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Container(
        height: _row * _rows + 16,
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
        decoration: BoxDecoration(
          color: C.bg,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: C.border, width: 1.5),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Seçilmiş sətrin "pəncərəsi".
            Container(
              height: _row,
              decoration: BoxDecoration(
                color: C.accent.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: C.accent.withValues(alpha: 0.55)),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: _Drum(
                    key: const Key('wheel-hours'),
                    count: 24,
                    value: hour,
                    label: 'Saat',
                    onChanged: onHour,
                  ),
                ),
                Text(':', style: _digit(C.muted)),
                Expanded(
                  child: _Drum(
                    key: const Key('wheel-minutes'),
                    count: 60,
                    value: minute,
                    label: 'Dəqiqə',
                    onChanged: onMinute,
                  ),
                ),
              ],
            ),
            // Kənarlara doğru qaralma (baraban dərinliyi).
            IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      C.bg,
                      C.bg.withValues(alpha: 0),
                      C.bg.withValues(alpha: 0),
                      C.bg,
                    ],
                    stops: const [0, 0.3, 0.7, 1],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 8),
      Row(
        children: [
          Expanded(
            child: Text(
              'saat',
              textAlign: TextAlign.center,
              style: ui(12, color: C.faint),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              'dəqiqə',
              textAlign: TextAlign.center,
              style: ui(12, color: C.faint),
            ),
          ),
        ],
      ),
    ],
  );
}

TextStyle _digit(Color c) => ui(
  48,
  color: c,
  weight: FontWeight.w700,
  height: 1.1,
).copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

/// Bir baraban (dövrə vurur: 23 → 00).
class _Drum extends StatefulWidget {
  final int count, value;
  final String label;
  final ValueChanged<int> onChanged;
  const _Drum({
    super.key,
    required this.count,
    required this.value,
    required this.label,
    required this.onChanged,
  });

  @override
  State<_Drum> createState() => _DrumState();
}

class _DrumState extends State<_Drum> {
  late final _c = FixedExtentScrollController(initialItem: widget.value);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _go(int delta) => _c.animateToItem(
    _c.selectedItem + delta,
    duration: const Duration(milliseconds: 180),
    curve: Curves.easeOut,
  );

  @override
  Widget build(BuildContext context) {
    final n = widget.count, v = widget.value;
    return Semantics(
      label: widget.label,
      value: two(v),
      increasedValue: two((v + 1) % n),
      decreasedValue: two((v + n - 1) % n),
      onIncrease: () => _go(1),
      onDecrease: () => _go(-1),
      child: ListWheelScrollView.useDelegate(
        controller: _c,
        itemExtent: _row,
        diameterRatio: 1.25,
        perspective: 0.004,
        physics: const FixedExtentScrollPhysics(),
        onSelectedItemChanged: (i) {
          HapticFeedback.selectionClick();
          widget.onChanged(i % n);
        },
        childDelegate: ListWheelChildLoopingListDelegate(
          children: [
            for (var i = 0; i < n; i++)
              Center(
                child: Text(two(i), style: _digit(i == v ? C.text : C.faint)),
              ),
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String text;
  final bool on;
  final VoidCallback onTap;
  const _Chip({
    super.key,
    required this.text,
    required this.on,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: on,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: on ? C.accent : C.surface2,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          text,
          style: ui(
            14,
            color: on ? C.onAccent : C.muted,
            weight: on ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    ),
  );
}
