import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/api_problem_localizer.dart';
import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/network/admin_session.dart';
import '../../core/network/api_problem.dart';
import '../../core/network/oncue_http_client.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/widgets.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../billing/billing_providers.dart';
import 'admin_form.dart';

part 'admin_accounts.dart';
part 'admin_settings.dart';
part 'admin_billing.dart';

class AdminConsole extends ConsumerWidget {
  const AdminConsole({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final http = ref.watch(httpClientProvider);
    if (!auth.canAdminister || http == null) return const SizedBox.shrink();
    return _Console(
      key: ValueKey((http, auth.user!.userId)),
      http: http,
      userId: auth.user!.userId,
      name: auth.user!.displayName,
      billing: ref.watch(isBillingEnabledProvider),
    );
  }
}

class _Console extends ConsumerStatefulWidget {
  const _Console({
    super.key,
    required this.http,
    required this.userId,
    required this.name,
    required this.billing,
  });
  final OnCueHttpClient http;
  final String userId, name;
  final bool billing;
  @override
  ConsumerState<_Console> createState() => _ConsoleState();
}

enum _Tab { overview, site, users, auth, ai, prompts, mail, billing, audit }

List<AdminData> _rows(dynamic raw) =>
    (raw as List? ?? const []).whereType<AdminData>().toList();
AdminData _data(dynamic raw) => raw as AdminData? ?? const {};
String _id(dynamic value) => Uri.encodeComponent(value as String);

class _ConsoleState extends ConsumerState<_Console> {
  final _password = TextEditingController();
  final _query = TextEditingController();
  final _testTo = TextEditingController();
  List<String> _models = [];
  late final _session = AdminSession(
    widget.http,
    userId: widget.userId,
    onExpired: _expired,
  );
  _Tab _tab = _Tab.overview;
  AdminData _overview = {}, _page = {};
  AdminData? _selected;
  int _offset = 0, _revision = 0;
  bool _busy = false, _locked = true;
  String? _error;
  String _filter = '', _billingSection = 'overview', _search = '';
  AppLocalizations get l => context.l10n;
  OnCueColors get c => context.oncueColors;
  AdminData get _settings => _data(_overview['settings']);
  AdminData get _stats => _data(_overview['stats']);
  bool get _commercial =>
      widget.billing &&
      _data(_overview['commercial'])['billing_enabled'] == true;
  int get _limit => _tab == _Tab.users ? 25 : 50;
  String _date(dynamic value) => value == null
      ? '—'
      : formatShortDateTime(
          DateTime.tryParse(value.toString()),
          locale: context.appLocale,
        );
  Map<_Tab, (String, IconData)> get _nav => {
    _Tab.overview: (l.admOverview, Icons.dashboard_outlined),
    _Tab.site: (l.admSite, Icons.language),
    _Tab.users: (l.admUsers, Icons.people_outline),
    _Tab.auth: (l.admAuth, Icons.shield_outlined),
    _Tab.ai: (
      _commercial ? l.desktopAIQuota : l.admAI,
      Icons.auto_awesome_outlined,
    ),
    _Tab.prompts: (l.admPrompts, Icons.text_snippet_outlined),
    _Tab.mail: (l.admMail, Icons.mail_outline),
    if (_commercial)
      _Tab.billing: (l.settingsBillingTitle, Icons.payments_outlined),
    _Tab.audit: (l.admAudit, Icons.history),
  };

  StreamSubscription<OnCueDomainEvent>? _events;
  Timer? _refreshTimer;
  bool _pending = false;

  @override
  void initState() {
    super.initState();
    _events = ref.read(sseClientProvider)?.events.listen((event) {
      if (_locked ||
          !const {
            'instance.settings_updated',
            'notification.created',
            'billing.updated',
            'stream.resync_required',
          }.contains(event.eventType)) {
        return;
      }
      _refreshTimer?.cancel();
      _refreshTimer = Timer(const Duration(milliseconds: 500), () {
        if (!mounted || _locked) return;
        if (!_busy &&
            _selected == null &&
            const {_Tab.overview, _Tab.audit, _Tab.users}.contains(_tab)) {
          _run(_load);
        } else {
          setState(() => _pending = true);
        }
      });
    });
  }

  @override
  void dispose() {
    _events?.cancel();
    _refreshTimer?.cancel();
    _session.close();
    _password.dispose();
    _query.dispose();
    _testTo.dispose();
    super.dispose();
  }

  void _expired() {
    if (!mounted) return;
    setState(() {
      _locked = true;
      _error = l.admExpired;
    });
  }

  void _leave() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/schedule');
    }
  }

  void _update(VoidCallback fn) => setState(fn);
  void _notice(String message) {
    if (mounted && _session.unlocked) showOnCueSnackBar(context, message);
  }

  Future<void> _run(Future<void> Function() work) async {
    if (_busy || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await work();
    } on ApiProblemException catch (e) {
      if (mounted && _error == null) _error = localizeApiProblem(e, l);
    } catch (_) {
      if (mounted && _error == null) _error = l.admFailed;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _unlock() => _run(() async {
    if (!_session.unlocked) {
      final pw = _password.text;
      if (pw.isEmpty) return;
      _password.clear();
      await _session.unlock(pw);
    }
    if (!mounted) return;
    await _load(preserve: _overview.isNotEmpty);
    if (mounted && _session.unlocked) _locked = false;
  });

  Future<void> _load({bool preserve = false}) async {
    final overview = await _session.request('/overview');
    if (!mounted || !_session.unlocked) return;
    _overview = overview;
    _pending = false;
    if (!_nav.containsKey(_tab)) _tab = _Tab.overview;
    if (preserve) return;
    await _fetch();
  }

  Future<void> _fetch() async {
    final tab = _tab;
    final query = {
      'limit': _limit,
      'offset': _offset,
      if (_search.isNotEmpty) 'q': _search,
    };
    final data = switch (tab) {
      _Tab.users => await _session.request(
        '/users',
        query: {...query, 'status': _filter.isEmpty ? 'all' : _filter},
      ),
      _Tab.audit => await _session.request(
        '/audit-logs',
        query: {...query, if (_filter.isNotEmpty) 'action': _filter},
      ),
      _Tab.prompts => await _session.request('/prompts'),
      _Tab.billing when _commercial => await _session.request(
        '/billing/overview',
      ),
      _Tab.overview => await _session.request(
        '/audit-logs',
        query: {'limit': 10},
      ),
      _ => <String, dynamic>{},
    };
    if (!mounted || !_session.unlocked) return;
    if (tab == _Tab.billing &&
        _commercial &&
        const {'orders', 'subscriptions'}.contains(_billingSection)) {
      data['listing'] = await _session.request(
        '/billing/$_billingSection',
        query: {'limit': 100, 'status': _filter.isEmpty ? 'all' : _filter},
      );
    }
    _page = data;
    _revision++;
    _selected = null;
  }

  Future<void> _go(_Tab target) => _run(() async {
    if (!_nav.containsKey(target)) return;
    _tab = target;
    _offset = 0;
    _filter = '';
    _search = '';
    _billingSection = 'overview';
    _query.clear();
    _models = [];
    _page = {};
    _selected = null;
    if (target == _Tab.overview) {
      await _load();
    } else {
      await _fetch();
    }
  });

  Future<void> _write(
    String path,
    AdminData? data, {
    String method = 'POST',
    String? confirm,
    bool destructive = false,
  }) => _run(() async {
    if (confirm != null &&
        !await showConfirmDialog(
          context: context,
          title: l.commonConfirm,
          message: confirm,
          destructive: destructive,
        )) {
      return;
    }
    if (!mounted ||
        !_session.unlocked ||
        (path.startsWith('/billing/') && !_commercial)) {
      return;
    }
    final response = await _session.request(path, method: method, data: data);
    if (!mounted || !_session.unlocked) return;
    final count = response['sent_count'] ?? response['revoked_sessions'];
    _notice(count == null ? l.admSaved : '${l.admProcessed} · $count');
    if (path == '/settings' || path.startsWith('/billing/')) {
      unawaited(
        ref.read(authControllerProvider.notifier).refreshCapabilitiesOnly(),
      );
      if (_commercial) {
        ref.invalidate(billingSummaryProvider);
        ref.invalidate(billingPlansProvider);
      }
    }
    _selected = null;
    _page = {};
    _revision++;
    await _load();
  });

  Widget _stack(List<Widget> items) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, item) in items.indexed) ...[
        if (i > 0) const SizedBox(height: 14),
        item,
      ],
    ],
  );

  Widget _gate() => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 410),
        child: OnCueSectionCard(
          title: l.admConsole,
          leading: Icon(Icons.admin_panel_settings_outlined, color: c.brand),
          child: _stack([
            Text(widget.name, style: OnCueTextStyles.cardTitle(c)),
            Text(l.admVerifyHint, style: OnCueTextStyles.bodyMuted(c)),
            if (!_session.unlocked)
              TextField(
                key: const ValueKey('admin-password'),
                controller: _password,
                autofocus: true,
                obscureText: true,
                enableSuggestions: false,
                autocorrect: false,
                enabled: !_busy,
                decoration: InputDecoration(labelText: l.admPassword),
                onSubmitted: (_) => _unlock(),
              ),
            if (_error != null)
              Text(_error!, style: TextStyle(color: c.danger)),
            FilledButton(
              key: const ValueKey('admin-unlock'),
              onPressed: _busy ? null : _unlock,
              child: Text(
                _busy
                    ? l.commonLoading
                    : _session.unlocked
                    ? l.commonRetry
                    : l.admVerify,
              ),
            ),
            TextButton(onPressed: _leave, child: Text(l.admBack)),
          ]),
        ),
      ),
    ),
  );

  Widget _side(bool drawer) => Material(
    color: c.sidebar,
    child: SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 20, 14, 18),
            child: Text(
              '${_settings['site_name'] ?? 'OnCue'}  /  ${l.admConsole}',
              style: OnCueTextStyles.cardTitle(c),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              children: [
                for (final entry in _nav.entries)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: ListTile(
                      key: ValueKey('admin-${entry.key.name}'),
                      dense: true,
                      visualDensity: VisualDensity.compact,
                      selected: entry.key == _tab,
                      selectedTileColor: c.brandSoft,
                      selectedColor: c.brand,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(7),
                      ),
                      leading: Icon(entry.value.$2, size: 17),
                      horizontalTitleGap: 8,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                      ),
                      title: Text(entry.value.$1),
                      trailing: entry.key == _Tab.users
                          ? Text('${_stats['total_users'] ?? 0}')
                          : null,
                      onTap: _busy
                          ? null
                          : () {
                              if (drawer) Navigator.pop(context);
                              _go(entry.key);
                            },
                    ),
                  ),
              ],
            ),
          ),
          const Divider(height: 1),
          ListTile(
            dense: true,
            leading: const Icon(Icons.arrow_back, size: 16),
            title: Text(l.admBack),
            onTap: () {
              if (drawer) Navigator.pop(context);
              _leave();
            },
          ),
          ListTile(
            dense: true,
            leading: const Icon(Icons.lock_outline, size: 16),
            title: Text(l.admLock),
            subtitle: Text(widget.name),
            onTap: _busy
                ? null
                : () {
                    if (drawer) Navigator.pop(context);
                    _session.close();
                    _leave();
                  },
          ),
        ],
      ),
    ),
  );

  Widget _content() => switch (_tab) {
    _Tab.overview => _dashboard(),
    _Tab.users || _Tab.audit => _records(),
    _Tab.prompts => _prompts(),
    _Tab.billing => _commercial ? _billing() : const SizedBox.shrink(),
    _ => _settingsPage(),
  };

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 870;
    final active = _nav[_tab] ?? _nav[_Tab.overview]!;
    final shell = Scaffold(
      drawer: wide || _locked ? null : Drawer(width: 240, child: _side(true)),
      body: SafeArea(
        child: Row(
          children: [
            if (wide) SizedBox(width: 224, child: _side(false)),
            if (wide) const VerticalDivider(width: 1),
            Expanded(
              child: Column(
                children: [
                  SizedBox(
                    height: 52,
                    child: Row(
                      children: [
                        if (!wide)
                          Builder(
                            builder: (ctx) => IconButton(
                              icon: const Icon(Icons.menu),
                              onPressed: () => Scaffold.of(ctx).openDrawer(),
                            ),
                          )
                        else
                          const SizedBox(width: 24),
                        Expanded(
                          child: Text(
                            active.$1,
                            style: OnCueTextStyles.cardTitle(c),
                          ),
                        ),
                        if (_pending && wide)
                          Text(
                            l.admUpdate,
                            style: OnCueTextStyles.bodyMuted(c),
                          ),
                        IconButton(
                          tooltip: l.admRefresh,
                          onPressed: _busy ? null : () => _run(_load),
                          icon: Icon(
                            Icons.refresh,
                            size: 17,
                            color: _pending ? c.brand : null,
                          ),
                        ),
                        const SizedBox(width: 15),
                      ],
                    ),
                  ),
                  if (_busy)
                    const LinearProgressIndicator(minHeight: 2)
                  else
                    const Divider(height: 1),
                  if (_error != null)
                    OnCueBanner(
                      icon: Icons.error_outline,
                      message: _error,
                      tone: OnCueBannerTone.danger,
                      trailing: IconButton(
                        onPressed: () => setState(() => _error = null),
                        icon: const Icon(Icons.close, size: 16),
                      ),
                    ),
                  Expanded(
                    child: AbsorbPointer(
                      absorbing: _busy,
                      child: SingleChildScrollView(
                        key: ValueKey((_tab, _revision)),
                        padding: EdgeInsets.all(wide ? 24 : 12),
                        child: OnCueContentContainer(
                          maxWidth: 1024,
                          child: _content(),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    if (_overview.isEmpty) return Scaffold(body: SafeArea(child: _gate()));
    return Stack(
      children: [
        Offstage(
          offstage: _locked,
          child: ExcludeFocus(excluding: _locked, child: shell),
        ),
        if (_locked) Scaffold(body: SafeArea(child: _gate())),
      ],
    );
  }
}
