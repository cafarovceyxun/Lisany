import 'package:material_ui/material_ui.dart';

import '../data/update/app_updater.dart';
import '../data/update/update_models.dart';
import '../data/update/update_source.dart';
import '../theme.dart';
import 'common.dart';

/// Yeniləmə pəncərəsi açıqdırsa "yükləndi" snackbar-ı təkrar göstərilmir.
final ValueNotifier<bool> _dialogOpen = ValueNotifier(false);

String updateErrorText(UpdateError? e) => switch (e) {
  UpdateError.network || UpdateError.incomplete || null => 'İnternet bağlantısı kəsildi. Yenidən cəhd et — endirmə qaldığı yerdən davam edəcək.',
  UpdateError.server => 'Server cavab vermədi. Bir az sonra yenidən cəhd et.',
  UpdateError.corrupt => 'Fayl zədəli endi və silindi. Yenidən endir.',
  UpdateError.wrongPackage =>
    'Endirilən fayl bu app-a aid deyil — yeniləmə dayandırıldı.',
  UpdateError.wrongSigner => 'Bu yeniləmə başqa açarla imzalanıb, üstünə quraşdırmaq olmur. Bizə xəbər ver.',
  UpdateError.storage =>
    'Fayl yazıla bilmədi. Telefonda boş yer olduğunu yoxla.',
  UpdateError.installFailed => 'Quraşdırma alınmadı. Yenidən cəhd et.',
};

String _date(DateTime d) {
  final l = d.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(l.day)}.${two(l.month)}.${l.year}';
}

/// Könüllü yeniləmə pəncərəsi. Endirmə pəncərə bağlansa da arxa planda davam edir.
Future<void> showUpdateDialog(BuildContext context) async {
  if (_dialogOpen.value || appUpdater.release == null) return;
  _dialogOpen.value = true;
  try {
    await showDialog<void>(
      context: context,
      builder: (c) => Dialog(
        backgroundColor: C.surface,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(R.card + 4),
          side: const BorderSide(color: C.border),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
          child: UpdateBody(onClose: () => Navigator.of(c).pop()),
        ),
      ),
    );
  } finally {
    _dialogOpen.value = false;
  }
}

/// Pəncərənin və məcburi ekranın ortaq məzmunu. [onClose] null-dursa (məcburi) bağlamaq olmur.
class UpdateBody extends StatelessWidget {
  final VoidCallback? onClose;
  const UpdateBody({super.key, required this.onClose});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: appUpdater,
    builder: (context, _) {
      final u = appUpdater;
      final r = u.release;
      if (r == null) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Son versiya quraşdırılıb.', style: ui(15)),
            if (onClose != null)
              TextButton(
                onPressed: onClose,
                child: Text('Bağla', style: ui(14, color: C.muted)),
              ),
          ],
        );
      }
      final forced = u.isRequired;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: (forced ? C.gold : C.accent).withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(R.chip),
                ),
                child: Icon(
                  Icons.system_update_rounded,
                  color: forced ? C.gold : C.accent,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      forced ? 'Yeniləmə tələb olunur' : 'Yeni versiya var',
                      style: ui(19, weight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      u.isStore
                          ? '${u.version?.versionName ?? ''} → ${r.versionName} · ${u.channel.storeName}'
                          : '${u.version?.versionName ?? ''} → ${r.versionName} · ${formatMb(r.size)}',
                      style: ui(13, color: C.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (forced) ...[
            const SizedBox(height: 16),
            Text(
              u.policyMessage ?? 'Bu versiya artıq dəstəklənmir. Davam etmək üçün app-ı yenilə — irəliləyişin qalır.',
              style: ui(14, height: 1.45),
            ),
          ],
          if (r.notes.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text(
              r.publishedAt == null
                  ? 'NƏ YENİDİR'
                  : 'NƏ YENİDİR · ${_date(r.publishedAt!)}',
              style: ui(11, color: C.faint, weight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 180),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final n in r.notes)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 7, right: 10),
                              child: Container(
                                width: 5,
                                height: 5,
                                decoration: const BoxDecoration(
                                  color: C.accent,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(n, style: ui(14, height: 1.4)),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 18),
          _Status(u),
          const SizedBox(height: 14),
          _Actions(u, onClose: onClose),
        ],
      );
    },
  );
}

class _Status extends StatelessWidget {
  final AppUpdater u;
  const _Status(this.u);

  @override
  Widget build(BuildContext context) {
    Widget bar(double? v) => ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: LinearProgressIndicator(
        value: v,
        minHeight: 6,
        backgroundColor: C.surface2,
        color: C.accent,
      ),
    );
    Widget note(String t, {Color color = C.muted, IconData? icon}) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: Text(t, style: ui(13, color: color, height: 1.4)),
        ),
      ],
    );
    switch (u.phase) {
      case UpdatePhase.downloading:
        final p = u.progress ?? 0;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            bar(p),
            const SizedBox(height: 8),
            Text(
              '${formatMb(u.received)} / ${formatMb(u.total)} · ${(p * 100).floor()}%',
              style: ui(12, color: C.muted),
            ),
          ],
        );
      case UpdatePhase.verifying:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            bar(null),
            const SizedBox(height: 8),
            Text('Fayl yoxlanılır…', style: ui(12, color: C.muted)),
          ],
        );
      case UpdatePhase.ready:
        return note(
          'Yükləndi və yoxlandı. Quraşdıranda app bağlanıb yenidən açılacaq.',
          icon: Icons.check_circle_rounded,
          color: C.accent,
        );
      case UpdatePhase.needsPermission:
        return note(
          'Android bu app-a yeniləmə quraşdırmağa icazə verməlidir. Ayarlarda «Bu mənbədən icazə ver»-i aç və geri qayıt — quraşdırma özü davam edəcək.',
          icon: Icons.lock_open_rounded,
          color: C.gold,
        );
      case UpdatePhase.installing:
        return note(
          'Açılan pəncərədə «Yenilə»-yə toxun.',
          icon: Icons.touch_app_rounded,
        );
      case UpdatePhase.failed:
        return note(
          updateErrorText(u.error),
          icon: Icons.error_outline_rounded,
          color: C.danger,
        );
      default:
        return const SizedBox.shrink();
    }
  }
}

class _Actions extends StatelessWidget {
  final AppUpdater u;
  final VoidCallback? onClose;
  const _Actions(this.u, {required this.onClose});

  @override
  Widget build(BuildContext context) {
    final r = u.release!;
    final Widget main = u.isStore
        ? PrimaryButton(
            '${u.channel.storeIn} yenilə',
            onPressed: () => _openStore(context, u),
          )
        : switch (u.phase) {
            UpdatePhase.downloading => PrimaryButton(
              'Dayandır',
              onPressed: u.cancelDownload,
              color: C.surface2,
              textColor: C.text,
            ),
            UpdatePhase.verifying => const PrimaryButton('Yoxlanılır…'),
            UpdatePhase.installing => const PrimaryButton('Quraşdırılır…'),
            UpdatePhase.ready => PrimaryButton(
              'Quraşdır',
              onPressed: u.install,
            ),
            UpdatePhase.needsPermission => PrimaryButton(
              'Ayarlara keç',
              onPressed: u.openInstallSettings,
            ),
            UpdatePhase.failed => PrimaryButton(
              'Yenidən cəhd et',
              onPressed: u.error == UpdateError.installFailed
                  ? u.install
                  : u.download,
            ),
            _ => PrimaryButton(
              u.received > 0 ? 'Davam et' : 'Yenilə · ${formatMb(r.size)}',
              onPressed: u.download,
            ),
          };
    final close = onClose;
    final canDefer = close != null && !u.isRequired;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        main,
        if (canDefer)
          Row(
            children: [
              if (!u.busy && u.phase != UpdatePhase.ready)
                TextButton(
                  onPressed: () async {
                    await u.skip();
                    close();
                  },
                  child: Text(
                    'Bu versiyanı ötür',
                    style: ui(13, color: C.faint),
                  ),
                ),
              const Spacer(),
              TextButton(
                onPressed: close,
                child: Text(
                  u.phase == UpdatePhase.downloading ? 'Arxa planda' : 'Sonra',
                  style: ui(14, color: C.muted, weight: FontWeight.w600),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

/// Mağaza açılmadısa (məs. Play Store-suz telefon) istifadəçi səbəbsiz düymə ilə qalmasın.
Future<void> _openStore(BuildContext context, AppUpdater u) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (await u.openStore()) return;
  messenger?.showSnackBar(
    SnackBar(
      content: Text(
        '${u.channel.storeName} açılmadı. Mağazada «Lisany»-ni axtarıb yenilə.',
      ),
    ),
  );
}

/// `MaterialApp.builder`-də: məcburi yeniləmə bütün app-ı örtür (naviqasiya və pəncərələr daxil).
class UpdateGate extends StatelessWidget {
  final Widget child;
  const UpdateGate({super.key, required this.child});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: appUpdater,
    builder: (context, _) => Stack(
      children: [
        child,
        if (appUpdater.supported && appUpdater.isRequired)
          Positioned.fill(
            child: Material(
              color: C.bg,
              child: SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: const UpdateBody(onClose: null),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

/// Shell-in içində: açılışda yoxlayır, tapılanda bir dəfə pəncərə açır, endirmə arxa planda
/// bitəndə snackbar göstərir.
class UpdatePrompter extends StatefulWidget {
  final Widget child;
  const UpdatePrompter({super.key, required this.child});
  @override
  State<UpdatePrompter> createState() => _UpdatePrompterState();
}

class _UpdatePrompterState extends State<UpdatePrompter> {
  bool _prompted = false;
  UpdatePhase _last = UpdatePhase.idle;

  @override
  void initState() {
    super.initState();
    appUpdater.addListener(_onChange);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) appUpdater.checkIfStale();
    });
  }

  void _onChange() {
    final u = appUpdater;
    final phase = u.phase;
    final prev = _last;
    _last = phase;
    if (!mounted || !u.supported || u.isRequired) return;
    final onTop = ModalRoute.of(context)?.isCurrent ?? true;
    if (phase == UpdatePhase.available &&
        prev == UpdatePhase.checking &&
        !_prompted &&
        onTop) {
      _prompted = true;
      showUpdateDialog(context);
    } else if (phase == UpdatePhase.ready &&
        prev == UpdatePhase.verifying &&
        !_dialogOpen.value) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text('Yeniləmə yükləndi (${u.release?.versionName}).'),
          duration: const Duration(seconds: 8),
          action: SnackBarAction(
            label: 'Quraşdır',
            textColor: C.accent,
            onPressed: u.install,
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    appUpdater.removeListener(_onChange);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Ayarlar sətri (İrəliləyiş ekranı). Android + backend olmayanda görünmür.
class UpdateTile extends StatelessWidget {
  const UpdateTile({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: appUpdater,
    builder: (context, _) {
      final u = appUpdater;
      if (!u.supported) return const SizedBox.shrink();
      final r = u.release;
      final (String sub, Color color) = switch (u.phase) {
        UpdatePhase.checking => ('Yoxlanılır…', C.muted),
        UpdatePhase.downloading => (
          'Yüklənir · ${((u.progress ?? 0) * 100).floor()}%',
          C.accent,
        ),
        UpdatePhase.verifying => ('Fayl yoxlanılır…', C.accent),
        UpdatePhase.ready => ('Yükləndi — quraşdırmağa hazırdır', C.accent),
        UpdatePhase.needsPermission => ('Quraşdırma icazəsi lazımdır', C.gold),
        UpdatePhase.installing => ('Quraşdırılır…', C.accent),
        UpdatePhase.failed when r == null => ('Yoxlamaq alınmadı', C.danger),
        UpdatePhase.failed => ('Yeniləmə alınmadı — yenidən cəhd et', C.danger),
        _ when r != null => (
          u.isStore
              ? 'Yeni versiya: ${r.versionName} · ${u.channel.storeName}'
              : 'Yeni versiya: ${r.versionName} · ${formatMb(r.size)}',
          C.accent,
        ),
        UpdatePhase.upToDate => ('Son versiya quraşdırılıb', C.muted),
        _ => ('Yeniləmələri yoxla', C.muted),
      };
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Panel(
          borderColor: r != null ? C.accent.withValues(alpha: 0.35) : C.border,
          onTap: () => _tap(context),
          child: Row(
            children: [
              Icon(
                Icons.system_update_rounded,
                color: r != null ? C.accent : C.muted,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Versiya ${u.version!.versionName} (${u.version!.versionCode})',
                      style: ui(15, weight: FontWeight.w500),
                    ),
                    Text(sub, style: ui(12, color: color)),
                  ],
                ),
              ),
              if (u.phase == UpdatePhase.checking)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: C.muted,
                  ),
                )
              else
                const Icon(Icons.chevron_right_rounded, color: C.faint),
            ],
          ),
        ),
      );
    },
  );

  static Future<void> _tap(BuildContext context) async {
    final u = appUpdater;
    if (u.release == null) {
      await u.check(manual: true);
      if (!context.mounted) return;
      if (u.release == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              u.phase == UpdatePhase.failed
                  ? updateErrorText(u.error)
                  : 'Son versiya quraşdırılıb.',
            ),
          ),
        );
        return;
      }
    }
    if (context.mounted) await showUpdateDialog(context);
  }
}
