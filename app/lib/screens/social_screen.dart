import 'package:material_ui/material_ui.dart';

import '../data/account/account_api.dart';
import '../data/account/account_service.dart';
import '../data/course.dart';
import '../data/demo_data.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'account_screen.dart';

/// Reytinq və dostlar. Reytinqi hesabsız da görmək olar; dostlar üçün hesab lazımdır.
class SocialScreen extends StatelessWidget {
  const SocialScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => const SocialScreen()));

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 2,
    child: Scaffold(
      appBar: AppBar(
        title: Text(
          'Reytinq və dostlar',
          style: ui(18, weight: FontWeight.w700),
        ),
        bottom: TabBar(
          labelStyle: ui(14, weight: FontWeight.w600),
          unselectedLabelStyle: ui(14),
          labelColor: C.text,
          unselectedLabelColor: C.muted,
          indicatorColor: C.accent,
          tabs: const [
            Tab(text: 'Reytinq'),
            Tab(text: 'Dostlar'),
          ],
        ),
      ),
      body: const TabBarView(children: [_LeaderboardTab(), _FriendsTab()]),
    ),
  );
}

/// Yükləmə / xəta / boş vəziyyəti olan siyahı.
class _Loader<T> extends StatefulWidget {
  final Future<T> Function() load;
  final Widget Function(BuildContext, T, Future<void> Function() reload) build;
  const _Loader({super.key, required this.load, required this.build});
  @override
  State<_Loader<T>> createState() => _LoaderState<T>();
}

class _LoaderState<T> extends State<_Loader<T>> {
  T? _data;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    try {
      final d = await widget.load();
      if (mounted) {
        setState(() {
          _data = d;
          _error = null;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = _data;
    if (d != null) {
      return RefreshIndicator(
        color: C.accent,
        onRefresh: _reload,
        child: widget.build(context, d, _reload),
      );
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                accountErrorText(_error!),
                textAlign: TextAlign.center,
                style: ui(14, color: C.muted, height: 1.45),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () {
                  setState(() => _error = null);
                  _reload();
                },
                child: Text(
                  'Yenidən yoxla',
                  style: ui(14, color: C.accent, weight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      );
    }
    return const Center(child: CircularProgressIndicator(color: C.accent));
  }
}

class _LeaderboardTab extends StatelessWidget {
  const _LeaderboardTab();

  @override
  Widget build(BuildContext context) => _Loader<Leaderboard>(
    load: accountService.leaderboard,
    build: (context, b, _) {
      final me = accountService.profile.username;
      final meInTop = b.me != null && b.top.any((s) => s.username == me);
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          if (b.top.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Text(
                'Hələ heç kim irəliləyişini paylaşmayıb. İlk sən ol!',
                textAlign: TextAlign.center,
                style: ui(14, color: C.muted),
              ),
            ),
          for (final s in b.top) _SummaryRow(s, highlight: s.username == me),
          if (b.me != null && !meInTop) ...[
            const SizedBox(height: 8),
            const Center(child: Icon(Icons.more_vert, color: C.faint)),
            const SizedBox(height: 8),
            _SummaryRow(b.me!, highlight: true),
          ],
          const SizedBox(height: 16),
          Text(
            _hint(),
            textAlign: TextAlign.center,
            style: ui(12, color: C.muted, height: 1.45),
          ),
        ],
      );
    },
  );

  static String _hint() {
    final a = accountService;
    if (!a.signedIn) {
      return 'Reytinqdə görünmək üçün hesab aç, ad seç və irəliləyişini göstər.';
    }
    final p = a.profile;
    if (p.username == null) return 'Reytinqdə görünmək üçün hesabda ad seç.';
    if (!p.shareProgress) {
      return 'Reytinqdə görünmək üçün hesabda "İrəliləyişimi göstər"i aç.';
    }
    if (!p.inLeaderboard) {
      return 'Ümumi reytinqdən çıxmısan — profilin adınla açıqdır.';
    }
    return 'Sıra: keçilmiş dərs, sonra tac, sonra XP.';
  }
}

class _SummaryRow extends StatelessWidget {
  final PublicSummary s;
  final bool highlight;
  const _SummaryRow(this.s, {this.highlight = false});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Panel(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      borderColor: highlight ? C.accent.withValues(alpha: 0.5) : C.border,
      onTap: () => ProfileScreen.open(context, s.username),
      child: Row(
        children: [
          if (s.rank != null)
            SizedBox(
              width: 34,
              child: Text(
                '${s.rank}',
                style: ui(
                  16,
                  weight: FontWeight.w800,
                  color: switch (s.rank) {
                    1 => C.gold,
                    2 || 3 => C.text,
                    _ => C.muted,
                  },
                ),
              ),
            ),
          Expanded(
            child: Text(
              '@${s.username}',
              overflow: TextOverflow.ellipsis,
              style: ui(15, weight: FontWeight.w600),
            ),
          ),
          _Mini(Icons.menu_book_rounded, '${s.lessonsDone}', C.accent),
          _Mini(Icons.workspace_premium_rounded, '${s.crowns}', C.gold),
          _Mini(Icons.local_fire_department_rounded, '${s.streak}', C.danger),
        ],
      ),
    ),
  );
}

class _Mini extends StatelessWidget {
  final IconData icon;
  final String value;
  final Color color;
  const _Mini(this.icon, this.value, this.color);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 10),
    child: Row(
      children: [
        Icon(icon, size: 15, color: color),
        const SizedBox(width: 3),
        Text(value, style: ui(13, weight: FontWeight.w600)),
      ],
    ),
  );
}

class _FriendsTab extends StatefulWidget {
  const _FriendsTab();
  @override
  State<_FriendsTab> createState() => _FriendsTabState();
}

class _FriendsTabState extends State<_FriendsTab> {
  final _name = TextEditingController();
  Key _listKey = UniqueKey();
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _refresh() => setState(() => _listKey = UniqueKey());

  Future<void> _act(Future<void> Function() f, [String? done]) async {
    setState(() => _busy = true);
    try {
      await f();
      if (done != null && mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(done)));
      }
      _refresh();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(accountErrorText(e))));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _add() async {
    final u = _name.text.trim().toLowerCase().replaceFirst(RegExp('^@'), '');
    if (u.isEmpty) return;
    await _act(() async {
      final bool friends;
      try {
        friends = await accountService.addFriend(u);
      } on AccountException catch (e) {
        // Gizli profil ad ilə tapılmır (server «yoxdur» ilə eyni cavab verir) — yolu izah et.
        if (e.code == 'not_found') {
          throw const AccountException('friend_not_found');
        }
        rethrow;
      }
      _name.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              friends
                  ? '@$u ilə artıq dostsunuz.'
                  : 'Sorğu göndərildi. @$u səni əlavə edəndə dost olacaqsınız.',
            ),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: accountService,
    builder: (context, _) {
      final a = accountService;
      if (!a.signedIn || a.profile.username == null) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.group_rounded, color: C.muted, size: 40),
                const SizedBox(height: 12),
                Text(
                  !a.signedIn
                      ? 'Dost əlavə etmək üçün hesab aç və özünə ad seç.'
                      : 'Dost əlavə etmək üçün hesabda özünə ad seç.',
                  textAlign: TextAlign.center,
                  style: ui(14, color: C.muted, height: 1.45),
                ),
                const SizedBox(height: 16),
                PrimaryButton(
                  !a.signedIn ? 'Hesab' : 'Ad seç',
                  onPressed: () => AccountScreen.open(context),
                ),
              ],
            ),
          ),
        );
      }
      return _Loader<FriendsList>(
        key: _listKey,
        load: a.friends,
        build: (context, f, _) => ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _name,
                    autocorrect: false,
                    style: ui(15),
                    onSubmitted: (_) => _add(),
                    decoration: InputDecoration(
                      hintText: 'Dostun adı (@ad)',
                      hintStyle: ui(14, color: C.faint),
                      filled: true,
                      fillColor: C.surface2,
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  tooltip: 'Əlavə et',
                  style: IconButton.styleFrom(
                    backgroundColor: C.accent,
                    foregroundColor: C.onAccent,
                  ),
                  onPressed: _busy ? null : _add,
                  icon: const Icon(Icons.person_add_alt_1_rounded),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Sənin adın: @${a.profile.username}. Dostlar bir-birini əlavə edəndə irəliləyişi görür.'
              '${a.profile.shareProgress ? '' : ' İrəliləyişin gizlidir: başqaları səni ad ilə tapa bilmir — sən onları əlavə et.'}',
              style: ui(12, color: C.muted, height: 1.4),
            ),
            if (f.incoming.isNotEmpty) ...[
              const SizedBox(height: 20),
              const SectionLabel('Dostluq sorğuları'),
              for (final u in f.incoming)
                _NameRow(
                  u,
                  actions: [
                    TextButton(
                      onPressed: _busy
                          ? null
                          : () => _act(
                              () => a.addFriend(u),
                              '@$u ilə dost oldunuz.',
                            ),
                      child: Text(
                        'Qəbul et',
                        style: ui(13, color: C.accent, weight: FontWeight.w700),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Rədd et',
                      onPressed: _busy
                          ? null
                          : () => _act(() => a.removeFriend(u)),
                      icon: const Icon(Icons.close_rounded, color: C.muted),
                    ),
                  ],
                ),
            ],
            const SizedBox(height: 20),
            SectionLabel('Dostlar · ${f.friends.length}'),
            if (f.friends.isEmpty)
              Text(
                'Hələ dostun yoxdur. Yuxarıda adını yazıb əlavə et.',
                style: ui(13, color: C.muted),
              ),
            for (final s in f.friends) _SummaryRow(s),
            if (f.outgoing.isNotEmpty) ...[
              const SizedBox(height: 20),
              const SectionLabel('Göndərilən sorğular'),
              for (final u in f.outgoing)
                _NameRow(
                  u,
                  sub: 'Cavab gözlənilir',
                  actions: [
                    TextButton(
                      onPressed: _busy
                          ? null
                          : () => _act(() => a.removeFriend(u)),
                      child: Text(
                        'Geri al',
                        style: ui(13, color: C.muted, weight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
            ],
          ],
        ),
      );
    },
  );
}

class _NameRow extends StatelessWidget {
  final String username;
  final String? sub;
  final List<Widget> actions;
  const _NameRow(this.username, {this.sub, required this.actions});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Panel(
      padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('@$username', style: ui(15, weight: FontWeight.w600)),
                if (sub != null) Text(sub!, style: ui(12, color: C.muted)),
              ],
            ),
          ),
          ...actions,
        ],
      ),
    ),
  );
}

/// Başqasının (və ya özünün) irəliləyişi: statistikalar + keçdiyi dərslər.
class ProfileScreen extends StatefulWidget {
  final String username;
  const ProfileScreen({super.key, required this.username});

  static Future<void> open(BuildContext context, String username) =>
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => ProfileScreen(username: username)),
      );

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Key _key = UniqueKey();
  bool _busy = false;

  Future<void> _act(Future<void> Function() f) async {
    setState(() => _busy = true);
    try {
      await f();
      if (mounted) setState(() => _key = UniqueKey());
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(accountErrorText(e))));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        '@${widget.username}',
        style: ui(18, weight: FontWeight.w700),
      ),
    ),
    body: _Loader<PublicProfile>(
      key: _key,
      load: () => accountService.publicProfile(widget.username),
      build: (context, p, _) {
        final s = p.summary;
        final done = [
          for (final l in course)
            if ((p.lessonLevels[l.n] ?? 0) > 0) l,
        ];
        final canFriend =
            accountService.signedIn &&
            accountService.profile.username != null &&
            !p.isMe;
        return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            Row(
              children: [
                Expanded(child: _Stat('${s.lessonsDone}', 'Dərs', C.accent)),
                const SizedBox(width: 8),
                Expanded(child: _Stat('${s.crowns}', 'Tac', C.gold)),
                const SizedBox(width: 8),
                Expanded(child: _Stat('${s.streak}', 'Gün', C.danger)),
                const SizedBox(width: 8),
                Expanded(child: _Stat('${s.xp}', 'XP', C.text)),
              ],
            ),
            if (canFriend) ...[
              const SizedBox(height: 16),
              if (p.isFriend)
                _FriendButton(
                  'Dostluqdan çıxar',
                  Icons.person_remove_rounded,
                  C.muted,
                  _busy
                      ? null
                      : () => _act(
                          () => accountService.removeFriend(widget.username),
                        ),
                )
              else if (p.requestSent)
                _FriendButton(
                  'Sorğu göndərilib — geri al',
                  Icons.hourglass_top_rounded,
                  C.muted,
                  _busy
                      ? null
                      : () => _act(
                          () => accountService.removeFriend(widget.username),
                        ),
                )
              else
                _FriendButton(
                  p.requestReceived ? 'Sorğunu qəbul et' : 'Dost əlavə et',
                  Icons.person_add_alt_1_rounded,
                  C.accent,
                  _busy
                      ? null
                      : () => _act(
                          () => accountService.addFriend(widget.username),
                        ),
                ),
            ],
            const SizedBox(height: 24),
            SectionLabel('Keçdiyi dərslər · ${done.length}'),
            if (done.isEmpty)
              Text('Hələ dərs keçməyib.', style: ui(14, color: C.muted)),
            for (final l in done)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Panel(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              lessonLabel(l.n),
                              style: ui(12, color: C.muted),
                            ),
                            Text(
                              l.az,
                              overflow: TextOverflow.ellipsis,
                              style: ui(15, weight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                      for (var i = 1; i <= Lesson.levelCount; i++)
                        Icon(
                          i <= p.lessonLevels[l.n]!
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          size: 18,
                          color: i <= p.lessonLevels[l.n]! ? C.gold : C.faint,
                        ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}

class _Stat extends StatelessWidget {
  final String value, label;
  final Color color;
  const _Stat(this.value, this.label, this.color);
  @override
  Widget build(BuildContext context) => Panel(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Column(
      children: [
        Text(
          value,
          style: ui(18, weight: FontWeight.w800, color: color),
        ),
        Text(label, style: ui(11, color: C.muted)),
      ],
    ),
  );
}

class _FriendButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback? onPressed;
  const _FriendButton(this.label, this.icon, this.color, this.onPressed);
  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: onPressed,
    icon: Icon(icon, color: color, size: 18),
    label: Text(
      label,
      style: ui(14, color: color, weight: FontWeight.w600),
    ),
    style: OutlinedButton.styleFrom(
      minimumSize: const Size.fromHeight(46),
      side: BorderSide(color: color.withValues(alpha: 0.5)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}
