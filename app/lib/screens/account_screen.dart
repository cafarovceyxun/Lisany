import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/account/account_api.dart';
import '../data/account/account_service.dart';
import '../data/account/recovery_code.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'class_join_screen.dart';
import 'teacher_screen.dart';

/// Hesab: yaratmaq, giriş açarı (passkey) ilə daxil olmaq, bərpa, ad/paylaşma, təhlükəsizlik.
/// Hesab istəyə bağlıdır — app onsuz tam işləyir.
class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => const AccountScreen()));

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text('Hesab', style: ui(18, weight: FontWeight.w700)),
    ),
    body: SafeArea(
      child: ListenableBuilder(
        listenable: accountService,
        builder: (context, _) =>
            accountService.signedIn ? const _SignedIn() : const _SignedOut(),
      ),
    ),
  );
}

// ---------------------------------------------------------------- daxil olmayıb

class _SignedOut extends StatefulWidget {
  const _SignedOut();
  @override
  State<_SignedOut> createState() => _SignedOutState();
}

class _SignedOutState extends State<_SignedOut> {
  bool _busy = false;
  String? _error;

  Future<void> _passkey() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await accountService.signInWithPasskey();
    } catch (e) {
      if (mounted) setState(() => _error = accountErrorText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
    children: [
      if (accountService.sessionRevoked) ...[
        Panel(
          borderColor: C.gold.withValues(alpha: 0.4),
          child: Text(
            'Bu telefon hesabdan çıxarıldı (hesab silinib və ya sessiya bitib). '
            'İrəliləyişin telefonda qalıb. Yenidən daxil ola bilərsən.',
            style: ui(13, color: C.gold, height: 1.45),
          ),
        ),
        const SizedBox(height: 16),
      ],
      Text('Hesab istəyə bağlıdır', style: ui(22, weight: FontWeight.w700)),
      const SizedBox(height: 8),
      Text(
        'Hesab açanda irəliləyişin serverdə saxlanır və başqa telefona keçir. '
        'İstəsən özünə ad seçib keçdiyin dərsləri dostlarınla bölüşə bilərsən.\n\n'
        'E-poçt lazım deyil. Giriş açarı (passkey) $systemPasswordManager və ya Bitwarden-də '
        'saxlanır, daxil olanda özü təklif olunur. Parol və bərpa kodu açarı itirəndə '
        'hesabı qaytarmaq üçündür.',
        style: ui(14, color: C.muted, height: 1.5),
      ),
      const SizedBox(height: 24),
      PrimaryButton(
        'Hesab yarat',
        onPressed: _busy ? null : () => _push(context, const _SignupScreen()),
      ),
      const SizedBox(height: 12),
      _Tile(
        Icons.fingerprint_rounded,
        _busy ? 'Gözlənilir…' : 'Giriş açarı ilə daxil ol',
        'Hesabım var',
        _busy ? null : _passkey,
        accent: true,
      ),
      _ErrorText(_error),
      _Tile(
        Icons.help_outline_rounded,
        'Giriş açarı yoxdur?',
        'Bərpa kodu + parol ilə daxil ol',
        _busy ? null : () => _push(context, const _RecoverScreen()),
      ),
    ],
  );
}

Future<T?> _push<T>(BuildContext context, Widget page) =>
    Navigator.of(context).push<T>(MaterialPageRoute(builder: (_) => page));

/// Form səhifələrinin ortaq çərçivəsi.
class _FormPage extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _FormPage({required this.title, required this.children});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(title, style: ui(18, weight: FontWeight.w700)),
    ),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: children,
      ),
    ),
  );
}

class _Field extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final bool obscure;
  final bool enabled;
  final TextCapitalization caps;
  final ValueChanged<String>? onChanged;

  /// Parol menecerinə (Bitwarden, Google) sahənin nə olduğunu deyir. Olmasa Flutter sahəni
  /// Android autofill-ə ümumiyyətlə göstərmir.
  final Iterable<String>? hints;
  final bool readOnly;
  const _Field(
    this.controller,
    this.label, {
    this.hint,
    this.obscure = false,
    this.enabled = true,
    this.caps = TextCapitalization.none,
    this.onChanged,
    this.hints,
    this.readOnly = false,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextField(
      controller: controller,
      obscureText: obscure,
      enabled: enabled,
      autocorrect: false,
      enableSuggestions: !obscure,
      textCapitalization: caps,
      onChanged: onChanged,
      autofillHints: hints,
      readOnly: readOnly,
      style: ui(16),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: ui(14, color: C.muted),
        hintText: hint,
        hintStyle: ui(14, color: C.faint),
        filled: true,
        fillColor: C.surface2,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    ),
  );
}

class _ErrorText extends StatelessWidget {
  final String? text;
  const _ErrorText(this.text);
  @override
  Widget build(BuildContext context) => text == null
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(text!, style: ui(13, color: C.danger, height: 1.4)),
        );
}

/// İstifadəçi adı: kiçik hərf, `@` atılır, boşdursa null.
String? _cleanUsername(String s) {
  final u = s.trim().toLowerCase().replaceFirst(RegExp('^@'), '');
  return u.isEmpty ? null : u;
}

class _SignupScreen extends StatefulWidget {
  const _SignupScreen();
  @override
  State<_SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<_SignupScreen> {
  /// Kod əvvəlcədən yaradılır ki, parol meneceri onu parolla birlikdə "istifadəçi adı" kimi saxlasın —
  /// bərpa ekranında ikisini də özü doldurur.
  final _code = TextEditingController(text: newRecoveryCode());
  final _name = TextEditingController();
  final _pw = TextEditingController();
  final _pw2 = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    _name.dispose();
    _pw.dispose();
    _pw2.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_pw.text.length < 8) {
      setState(() => _error = 'Parol ən azı 8 simvol olmalıdır.');
      return;
    }
    if (_pw.text != _pw2.text) {
      setState(() => _error = 'Parollar eyni deyil.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final code = await accountService.signup(
        password: _pw.text,
        username: _cleanUsername(_name.text),
        code: _code.text,
      );
      // Parol menecerinə "saxla" təklifini göstərməyə icazə.
      TextInput.finishAutofillContext();
      if (!mounted) return;
      final nav = Navigator.of(context);
      await nav.pushReplacement(
        MaterialPageRoute(
          builder: (_) => RecoveryCodeScreen(
            code: code,
            then: () => nav.pushReplacement(
              MaterialPageRoute(
                builder: (_) => const PasskeySetupScreen(afterSignup: true),
              ),
            ),
          ),
        ),
      );
    } catch (e) {
      if (mounted) setState(() => _error = accountErrorText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AutofillGroup(
    // Xəta və ya geri çıxanda yarımçıq məlumatı saxlamağı təklif etməsin.
    onDisposeAction: AutofillContextAction.cancel,
    child: _FormPage(
      title: 'Hesab yarat',
      children: [
        _Field(
          _code,
          'Bərpa kodu',
          readOnly: true,
          hints: const [AutofillHints.newUsername],
        ),
        Text(
          'Parol meneceri (Bitwarden, $systemPasswordManager) saxlamağı təklif etsə, bu kod "istifadəçi adı" '
          'kimi parolla birlikdə saxlanacaq — bərpa ekranında ikisini də özü doldurur.',
          style: ui(12, color: C.muted, height: 1.45),
        ),
        const SizedBox(height: 16),
        _Field(_name, 'İstifadəçi adı (istəyə bağlı)', hint: 'məs. ali_2010'),
        Text(
          'Ad istəyə bağlıdır — irəliləyişini bölüşmək və dost əlavə etmək üçün lazımdır. '
          'Sonra da seçə bilərsən.',
          style: ui(12, color: C.muted, height: 1.45),
        ),
        const SizedBox(height: 16),
        _Field(
          _pw,
          'Parol (ən azı 8 simvol)',
          obscure: true,
          hints: const [AutofillHints.newPassword],
        ),
        _Field(
          _pw2,
          'Parolu təkrarla',
          obscure: true,
          hints: const [AutofillHints.newPassword],
        ),
        Text(
          'Parol bərpa kodu ilə birlikdə hesabı qaytarmaq üçündür (giriş açarı itəndə). '
          'Onu unutma.',
          style: ui(12, color: C.muted, height: 1.45),
        ),
        const SizedBox(height: 16),
        _ErrorText(_error),
        PrimaryButton(
          _busy ? 'Yaradılır…' : 'Yarat',
          onPressed: _busy ? null : _submit,
        ),
      ],
    ),
  );
}

class _RecoverScreen extends StatefulWidget {
  const _RecoverScreen();
  @override
  State<_RecoverScreen> createState() => _RecoverScreenState();
}

class _RecoverScreenState extends State<_RecoverScreen> {
  final _code = TextEditingController();
  final _pw = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    _pw.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!looksLikeRecoveryCode(_code.text)) {
      setState(() => _error = 'Bərpa kodu 24 simvoldur (XXXX-XXXX-…).');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await accountService.recover(_code.text, _pw.text);
      TextInput.finishAutofillContext();
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const PasskeySetupScreen()),
      );
    } catch (e) {
      if (mounted) setState(() => _error = accountErrorText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AutofillGroup(
    onDisposeAction: AutofillContextAction.cancel,
    child: _FormPage(
      title: 'Bərpa kodu ilə daxil ol',
      children: [
        Text(
          'Hesab açanda verilən bərpa kodunu və parolu yaz (parol meneceri saxlayıbsa özü doldurur). '
          'Sonra bu telefonda yeni giriş açarı yarada bilərsən. Bu telefondakı irəliləyiş '
          'hesabdakı ilə birləşəcək — heç nə itmir.',
          style: ui(13, color: C.muted, height: 1.5),
        ),
        const SizedBox(height: 16),
        _Field(
          _code,
          'Bərpa kodu',
          hint: 'XXXX-XXXX-XXXX-XXXX-XXXX-XXXX',
          caps: TextCapitalization.characters,
          hints: const [AutofillHints.username],
        ),
        _Field(
          _pw,
          'Parol',
          obscure: true,
          hints: const [AutofillHints.password],
        ),
        _ErrorText(_error),
        PrimaryButton(
          _busy ? 'Yoxlanılır…' : 'Daxil ol',
          onPressed: _busy ? null : _submit,
        ),
      ],
    ),
  );
}

/// Bu cihazın parol menecerində giriş açarı yaradır (qeydiyyatdan / bərpadan sonra, ayarlardan).
class PasskeySetupScreen extends StatefulWidget {
  final bool afterSignup;
  const PasskeySetupScreen({super.key, this.afterSignup = false});
  @override
  State<PasskeySetupScreen> createState() => _PasskeySetupScreenState();
}

class _PasskeySetupScreenState extends State<PasskeySetupScreen> {
  bool _busy = false;
  String? _error;

  Future<void> _create() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await accountService.registerPasskey();
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop(true);
      messenger.showSnackBar(
        const SnackBar(content: Text('Giriş açarı yaradıldı.')),
      );
    } catch (e) {
      if (mounted) setState(() => _error = accountErrorText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final nameErr = widget.afterSignup ? accountService.usernameError : null;
    return _FormPage(
      title: 'Giriş açarı',
      children: [
        if (nameErr != null) ...[
          Panel(
            borderColor: C.gold.withValues(alpha: 0.4),
            child: Text(
              'Hesab yaradıldı, amma ad qoyulmadı: ${accountErrorText(nameErr)} '
              'Adı sonra Hesab ekranında seçə bilərsən.',
              style: ui(13, color: C.gold, height: 1.45),
            ),
          ),
          const SizedBox(height: 16),
        ],
        Text(
          widget.afterSignup
              ? 'Son addım: giriş açarı'
              : 'Bu telefona giriş açarı',
          style: ui(22, weight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Text(
          'Telefon soruşacaq açarı harada saxlamaq: $systemPasswordManager və ya Bitwarden. '
          'Sonra başqa telefonda "Giriş açarı ilə daxil ol" düyməsi onu özü təklif edir — '
          'kod yazmaq lazım deyil.\n\n'
          '${isApplePlatform ? 'Bitwarden üçün: Ayarlar → Ümumi → Avtomatik doldurma və parollar-da Bitwarden açıq olmalıdır.' : 'Bitwarden üçün: Android 14+ və Ayarlar → Parollar və hesablar-da Bitwarden seçilmiş olmalıdır.'}',
          style: ui(14, color: C.muted, height: 1.5),
        ),
        const SizedBox(height: 24),
        _ErrorText(_error),
        PrimaryButton(
          _busy ? 'Gözlənilir…' : 'Giriş açarı yarat',
          onPressed: _busy ? null : _create,
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(false),
          child: Text('Sonra', style: ui(14, color: C.muted)),
        ),
      ],
    );
  }
}

/// Bərpa kodunu göstərir; istifadəçi yazdığını təsdiqləyənə qədər bağlanmır.
class RecoveryCodeScreen extends StatefulWidget {
  final String code;

  /// "Hazırdır"-dan sonra (null: sadəcə bağla).
  final VoidCallback? then;
  const RecoveryCodeScreen({super.key, required this.code, this.then});
  @override
  State<RecoveryCodeScreen> createState() => _RecoveryCodeScreenState();
}

class _RecoveryCodeScreenState extends State<RecoveryCodeScreen> {
  bool _saved = false;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _saved,
    child: _FormPage(
      title: 'Bərpa kodun',
      children: [
        Text(
          'Bunu yaz və ya təhlükəsiz yerdə saxla (Bitwarden-də qeyd kimi də olar). '
          'Bir daha göstərilməyəcək.',
          style: ui(14, color: C.muted, height: 1.5),
        ),
        const SizedBox(height: 16),
        _CodeBox(
          'Bərpa kodu',
          widget.code,
          'Giriş açarı itsə: bu kod + parol ilə hesaba qayıdırsan. Kimsəyə vermə.',
        ),
        const SizedBox(height: 4),
        CheckboxListTile(
          value: _saved,
          onChanged: (v) => setState(() => _saved = v ?? false),
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          activeColor: C.accent,
          title: Text('Yazdım / saxladım', style: ui(15)),
        ),
        const SizedBox(height: 8),
        PrimaryButton(
          'Hazırdır',
          onPressed: _saved
              ? () => widget.then != null
                    ? widget.then!()
                    : Navigator.of(context).pop()
              : null,
        ),
      ],
    ),
  );
}

class _CodeBox extends StatelessWidget {
  final String label, code, note;
  const _CodeBox(this.label, this.code, this.note);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Panel(
      borderColor: C.accent.withValues(alpha: 0.35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: ui(12, color: C.muted, weight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    code,
                    maxLines: 1,
                    style: ui(17, weight: FontWeight.w700).copyWith(
                      letterSpacing: 1.2,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Kopyala',
                icon: const Icon(Icons.copy_rounded, color: C.accent),
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: code));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('$label kopyalandı.')),
                    );
                  }
                },
              ),
            ],
          ),
          Text(note, style: ui(12, color: C.muted, height: 1.4)),
        ],
      ),
    ),
  );
}

// ---------------------------------------------------------------- daxil olub

class _SignedIn extends StatelessWidget {
  const _SignedIn();

  // ⚠️ `const` uşaq valideyn yenidən qurulanda qurulmur — hesab dəyişikliyini özü dinləyir.
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: accountService,
    builder: (context, _) => _build(context),
  );

  Widget _build(BuildContext context) {
    final a = accountService;
    final p = a.profile;
    final (String sync, Color syncColor) = switch (a.status) {
      SyncStatus.syncing => ('Sinxronlanır…', C.muted),
      SyncStatus.offline => (
        'İnternet yoxdur — dəyişikliklər sonra göndəriləcək',
        C.gold,
      ),
      SyncStatus.error => ('Sinxron alınmadı — yenidən yoxla', C.danger),
      SyncStatus.idle when a.lastSynced != null => (
        'Sinxronlanıb · ${_time(a.lastSynced!)}',
        C.accent,
      ),
      SyncStatus.idle => ('Sinxronlanmayıb', C.muted),
      SyncStatus.locked => ('Şifrəli — bu telefonda açılmayıb', C.gold),
    };
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Panel(
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: C.accent.withValues(alpha: 0.15),
                child: const Icon(Icons.person_rounded, color: C.accent),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.username != null ? '@${p.username}' : 'Adsız hesab',
                      style: ui(17, weight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(sync, style: ui(12, color: syncColor)),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'İndi sinxronla',
                onPressed: a.status == SyncStatus.syncing ? null : a.sync,
                icon: const Icon(Icons.sync_rounded, color: C.muted),
              ),
            ],
          ),
        ),
        if (a.needsUnlock) ...[
          const SizedBox(height: 10),
          Panel(
            onTap: () => promptUnlock(context),
            borderColor: C.gold.withValues(alpha: 0.45),
            child: Row(
              children: [
                const Icon(Icons.lock_outline_rounded, color: C.gold, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Parolunu yaz',
                        style: ui(15, weight: FontWeight.w700),
                      ),
                      Text(
                        'İrəliləyişin serverdə şifrəlidir. Bu telefonda açmaq üçün '
                        'parol bir dəfə lazımdır.',
                        style: ui(12, color: C.muted, height: 1.4),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: C.faint),
              ],
            ),
          ),
        ],
        if (p.hidden) ...[
          const SizedBox(height: 10),
          Text(
            'Profilin moderator tərəfindən gizlədilib: reytinqdə və axtarışda görünmür.',
            style: ui(12, color: C.gold, height: 1.4),
          ),
        ],
        const SizedBox(height: 24),
        const SectionLabel('Ad və paylaşma'),
        const _ProfileEditor(),
        const SizedBox(height: 24),
        const SectionLabel('Müəllim və sinif'),
        _Tile(
          Icons.school_outlined,
          'Sinfə qoşul',
          'Müəllimin kodu ilə — razılığınla irəliləyişini görür',
          () => ClassJoinScreen.open(context),
        ),
        _Tile(
          Icons.groups_rounded,
          'Müəllim modu',
          'Sinif yarat, şagirdlərin gündəlik işini və səhvlərini izlə',
          () => TeacherScreen.open(context),
        ),
        const SizedBox(height: 24),
        const SectionLabel('Təhlükəsizlik'),
        _Tile(
          Icons.fingerprint_rounded,
          'Giriş açarları',
          'Bitwarden / $systemPasswordManager',
          () => _push(context, const _PasskeysScreen()),
        ),
        _Tile(
          Icons.health_and_safety_outlined,
          'Yeni bərpa kodu',
          'Köhnə bərpa kodu işləməyəcək',
          () => _withPassword(
            context,
            'Yeni bərpa kodu',
            'Köhnə bərpa kodu dərhal etibarsız olacaq. Parol menecerində saxlamısansa, '
                'oradakı «istifadəçi adı»nı da yeni kodla əvəz et.',
            (pw) async {
              final r = await accountService.newRecoveryCode(pw);
              if (context.mounted) {
                await _push(context, RecoveryCodeScreen(code: r));
              }
            },
          ),
        ),
        _Tile(
          Icons.password_rounded,
          'Parolu dəyiş',
          null,
          () => _changePassword(context),
        ),
        const SizedBox(height: 24),
        _Tile(
          Icons.logout_rounded,
          'Bu telefondan çıx',
          'İrəliləyiş telefonda qalır, hesab serverdə qalır',
          () => _confirmLogout(context),
        ),
        _Tile(
          Icons.delete_outline_rounded,
          'Hesabı sil',
          'Serverdəki irəliləyiş, ad və dostluqlar silinir',
          () => _withPassword(
            context,
            'Hesab silinsin?',
            'Serverdəki bütün məlumat silinəcək, geri qaytarmaq olmur. Telefondakı irəliləyiş qalır.',
            accountService.deleteAccount,
            danger: true,
          ),
          danger: true,
        ),
      ],
    );
  }

  static String _time(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  static Future<void> _confirmLogout(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: C.surface,
        title: Text('Çıxılsın?', style: ui(18, weight: FontWeight.w700)),
        content: Text(
          'Yenidən giriş açarı ilə və ya bərpa kodu + parolla daxil olacaqsan.',
          style: ui(14, color: C.muted, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text('Ləğv et', style: ui(14, color: C.muted)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(
              'Çıx',
              style: ui(14, color: C.danger, weight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
    if (ok == true) await accountService.logout();
  }

  static Future<void> _changePassword(BuildContext context) async {
    final old = TextEditingController(), neu = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (c) => DisposeWith(
        [old, neu],
        child: _AsyncDialog(
          title: 'Parolu dəyiş',
          fields: [
            _Field(
              old,
              'İndiki parol',
              obscure: true,
              hints: const [AutofillHints.password],
            ),
            _Field(
              neu,
              'Yeni parol (ən azı 8 simvol)',
              obscure: true,
              hints: const [AutofillHints.newPassword],
            ),
          ],
          action: 'Dəyiş',
          run: () async {
            await accountService.changePassword(old.text, neu.text);
            if (context.mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('Parol dəyişdi.')));
            }
          },
        ),
      ),
    );
  }
}

/// Hesaba bağlı giriş açarları: siyahı, yenisi, silmək.
class _PasskeysScreen extends StatefulWidget {
  const _PasskeysScreen();
  @override
  State<_PasskeysScreen> createState() => _PasskeysScreenState();
}

class _PasskeysScreenState extends State<_PasskeysScreen> {
  late Future<List<PasskeyInfo>> _list = accountService.passkeys();

  void _reload() => setState(() => _list = accountService.passkeys());

  Future<void> _add() async {
    final ok = await _push<bool>(context, const PasskeySetupScreen());
    if (ok == true && mounted) _reload();
  }

  Future<void> _delete(PasskeyInfo p, bool last) async {
    await showDialog<void>(
      context: context,
      builder: (c) => _AsyncDialog(
        title: 'Giriş açarı silinsin?',
        body:
            '${p.name ?? 'Giriş açarı'} bu hesaba daha daxil ola bilməyəcək. '
            'Parol menecerindəki qeydi özün sil.'
            '${last ? '\n\nBu sonuncudur: sonra yalnız bərpa kodu + parolla daxil olmaq olar.' : ''}',
        fields: const [],
        action: 'Sil',
        danger: true,
        run: () => accountService.deletePasskey(p.id),
      ),
    );
    if (mounted) _reload();
  }

  static String _date(DateTime t) {
    final l = t.toLocal();
    return '${l.day.toString().padLeft(2, '0')}.${l.month.toString().padLeft(2, '0')}.${l.year}';
  }

  @override
  Widget build(BuildContext context) => _FormPage(
    title: 'Giriş açarları',
    children: [
      FutureBuilder<List<PasskeyInfo>>(
        future: _list,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          if (snap.hasError) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _ErrorText(accountErrorText(snap.error!)),
                TextButton(
                  onPressed: _reload,
                  child: Text('Yenidən yoxla', style: ui(14, color: C.accent)),
                ),
              ],
            );
          }
          final list = snap.data!;
          if (list.isEmpty) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                'Hələ giriş açarı yoxdur — hesaba yalnız bərpa kodu + parolla daxil olmaq olar.',
                style: ui(14, color: C.gold, height: 1.45),
              ),
            );
          }
          return Column(
            children: [
              for (final p in list)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Panel(
                    child: Row(
                      children: [
                        const Icon(
                          Icons.fingerprint_rounded,
                          color: C.accent,
                          size: 22,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p.name ?? 'Giriş açarı',
                                style: ui(15, weight: FontWeight.w600),
                              ),
                              Text(
                                'Yaradılıb ${_date(p.createdAt)}'
                                '${p.lastUsedAt != null ? ' · son giriş ${_date(p.lastUsedAt!)}' : ''}',
                                style: ui(12, color: C.muted),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Sil',
                          onPressed: () => _delete(p, list.length == 1),
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: C.danger,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
      const SizedBox(height: 12),
      PrimaryButton('Yeni giriş açarı', onPressed: _add),
      const SizedBox(height: 12),
      Text(
        'Hər parol meneceri ($systemPasswordManager, Bitwarden) üçün ayrıca açar yarada bilərsən. '
        'Telefon itəndə onun açarını buradan sil.',
        style: ui(12, color: C.muted, height: 1.45),
      ),
    ],
  );
}

/// Parol soruşub [run]-ı işlədir; xəta dialoqun içində göstərilir.
Future<void> _withPassword(
  BuildContext context,
  String title,
  String body,
  Future<void> Function(String password) run, {
  bool danger = false,
}) async {
  final pw = TextEditingController();
  await showDialog<void>(
    context: context,
    builder: (c) => DisposeWith(
      [pw],
      child: _AsyncDialog(
        title: title,
        body: body,
        fields: [
          _Field(
            pw,
            'Parol',
            obscure: true,
            hints: const [AutofillHints.password],
          ),
        ],
        action: 'Təsdiqlə',
        danger: danger,
        run: () => run(pw.text),
      ),
    ),
  );
}

class _AsyncDialog extends StatefulWidget {
  final String title, action;
  final String? body;
  final List<Widget> fields;
  final bool danger;
  final Future<void> Function() run;
  const _AsyncDialog({
    required this.title,
    required this.fields,
    required this.action,
    required this.run,
    this.body,
    this.danger = false,
  });
  @override
  State<_AsyncDialog> createState() => _AsyncDialogState();
}

class _AsyncDialogState extends State<_AsyncDialog> {
  bool _busy = false;
  String? _error;

  Future<void> _go() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final nav = Navigator.of(context);
      await widget.run();
      if (mounted && nav.canPop()) nav.pop();
    } catch (e) {
      if (mounted) setState(() => _error = accountErrorText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: C.surface,
    title: Text(widget.title, style: ui(18, weight: FontWeight.w700)),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.body != null) ...[
            Text(widget.body!, style: ui(14, color: C.muted, height: 1.4)),
            const SizedBox(height: 16),
          ],
          ...widget.fields,
          _ErrorText(_error),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: _busy ? null : () => Navigator.pop(context),
        child: Text('Ləğv et', style: ui(14, color: C.muted)),
      ),
      TextButton(
        onPressed: _busy ? null : _go,
        child: Text(
          _busy ? '…' : widget.action,
          style: ui(
            14,
            color: widget.danger ? C.danger : C.accent,
            weight: FontWeight.w700,
          ),
        ),
      ),
    ],
  );
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? sub;
  final VoidCallback? onTap;
  final bool danger, accent;
  const _Tile(
    this.icon,
    this.title,
    this.sub,
    this.onTap, {
    this.danger = false,
    this.accent = false,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Panel(
      onTap: onTap,
      child: Row(
        children: [
          Icon(
            icon,
            color: danger
                ? C.danger
                : accent
                ? C.accent
                : C.muted,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: ui(
                    15,
                    weight: accent ? FontWeight.w600 : FontWeight.w500,
                    color: danger ? C.danger : C.text,
                  ),
                ),
                if (sub != null) Text(sub!, style: ui(12, color: C.muted)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: C.faint),
        ],
      ),
    ),
  );
}

/// Ad + "irəliləyişimi göstər" + "ümumi reytinqdə görün".
class _ProfileEditor extends StatefulWidget {
  const _ProfileEditor();
  @override
  State<_ProfileEditor> createState() => _ProfileEditorState();
}

class _ProfileEditorState extends State<_ProfileEditor> {
  late final _name = TextEditingController(
    text: accountService.profile.username ?? '',
  );
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save({
    String? username,
    bool clearName = false,
    bool? share,
    bool? board,
  }) async {
    final p = accountService.profile;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final u = clearName ? null : (username ?? p.username);
      await accountService.updateProfile(
        username: u,
        // Adsız paylaşmaq mənasızdır: ad silinəndə paylaşma da söndürülür.
        share: u == null ? false : (share ?? p.shareProgress),
        leaderboard: board ?? p.inLeaderboard,
      );
      _name.text = accountService.profile.username ?? '';
    } catch (e) {
      if (mounted) setState(() => _error = accountErrorText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: accountService,
    builder: (context, _) => _build(context),
  );

  Widget _build(BuildContext context) {
    final p = accountService.profile;
    final typed = _cleanUsername(_name.text);
    final changed = typed != p.username;
    final hasName = p.username != null;
    // Sinif üzvü adı silə bilməz (server `in_class` qaytarır): müəllim şagirdi adla görür, adsız üzv
    // siyahıdan düşürdü və çıxarıla bilmirdi. Siyahı köhnədirsə (müəllim və s.) server özü deyir.
    final clearBlocked =
        changed &&
        typed == null &&
        hasName &&
        accountService.joinedClasses.isNotEmpty;
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _Field(
                  _name,
                  'İstifadəçi adı',
                  hint: 'məs. ali_2010',
                  enabled: !_busy,
                  onChanged: (_) => setState(() {}),
                ),
              ),
              if (changed && !clearBlocked) ...[
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: TextButton(
                    onPressed: _busy
                        ? null
                        : () => typed == null
                              ? _save(clearName: true)
                              : _save(username: typed),
                    child: Text(
                      'Saxla',
                      style: ui(14, color: C.accent, weight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ],
          ),
          Text(
            '3–20 simvol: kiçik latın hərfi, rəqəm, _ və nöqtə.',
            style: ui(12, color: C.faint),
          ),
          if (clearBlocked)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                accountErrorText(const AccountException('in_class')),
                style: ui(12, color: C.muted, height: 1.4),
              ),
            ),
          _ErrorText(_error),
          const SizedBox(height: 4),
          _Switch(
            'İrəliləyişimi göstər',
            hasName
                ? 'Adını bilən hər kəs keçdiyin dərsləri, seriyanı və XP-ni görür'
                : 'Əvvəl ad seç',
            p.shareProgress,
            hasName && !_busy ? (v) => _save(share: v) : null,
          ),
          _Switch(
            'Ümumi reytinqdə görün',
            p.shareProgress
                ? 'Söndürsən profilin açıq qalır, amma siyahıda çıxmırsan'
                : 'Yalnız irəliləyişi göstərəndə',
            p.shareProgress && p.inLeaderboard,
            p.shareProgress && !_busy ? (v) => _save(board: v) : null,
          ),
          const SizedBox(height: 4),
          Text(
            'Dostların (bir-birinizi əlavə etdikdə) irəliləyişini bu ayarlardan asılı olmayaraq görür.',
            style: ui(12, color: C.muted, height: 1.4),
          ),
        ],
      ),
    );
  }
}

class _Switch extends StatelessWidget {
  final String title, sub;
  final bool value;
  final ValueChanged<bool>? onChanged;
  const _Switch(this.title, this.sub, this.value, this.onChanged);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: ui(
                  15,
                  weight: FontWeight.w500,
                  color: onChanged == null ? C.faint : C.text,
                ),
              ),
              Text(sub, style: ui(12, color: C.muted, height: 1.35)),
            ],
          ),
        ),
        Switch(value: value, activeTrackColor: C.accent, onChanged: onChanged),
      ],
    ),
  );
}

/// Yeni telefonda şifrələmə açarını parolla açır (giriş açarı ilə daxil olandan sonra).
Future<void> promptUnlock(BuildContext context) async {
  final pw = TextEditingController();
  await showDialog<void>(
    context: context,
    builder: (c) => DisposeWith(
      [pw],
      child: _AsyncDialog(
        title: 'İrəliləyişi aç',
        fields: [
          _Field(
            pw,
            'Hesabın parolu',
            obscure: true,
            hints: const [AutofillHints.password],
          ),
        ],
        action: 'Aç',
        run: () => accountService.unlock(pw.text),
      ),
    ),
  );
}
