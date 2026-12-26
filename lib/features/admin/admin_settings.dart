part of 'admin_console.dart';

extension _Settings on _ConsoleState {
  Map<String, String> get _registration => {
    'open': l.admOpen,
    'invite_only': l.admInvite,
    'closed': l.admClosed,
  };
  Map<String, String> get _roles => {
    'extraction': l.desktopModel,
    'planning': l.desktopPlanningModel,
    'negotiation': l.desktopNegotiationModel,
  };

  Future<void> _backup() => _run(() async {
    if (!await showConfirmDialog(
      context: context,
      title: l.admBackup,
      message: l.admBackupHint,
    )) {
      return;
    }
    if (!mounted || !_session.unlocked) return;
    final bytes = await _session.backup();
    if (!mounted || !_session.unlocked) return;
    final path = await FilePicker.saveFile(
      fileName: 'oncue-${DateTime.now().millisecondsSinceEpoch}.db',
      bytes: bytes,
      mimeType: 'application/x-sqlite3',
    );
    if (path != null) _notice(l.admSaved);
  });

  Future<void> _probe(AdminData draft, String? role) => _run(() async {
    final model =
        draft[switch (role) {
          'planning' => 'llm_planning_model',
          'negotiation' => 'llm_negotiation_model',
          _ => 'llm_model',
        }];
    final res = await _session.request(
      role == null ? '/settings/llm-models' : '/settings/test-llm',
      method: 'POST',
      data: {
        if ((draft['llm_base_url'] ?? '') != '')
          'base_url': draft['llm_base_url'],
        if (draft.containsKey('llm_api_key')) 'api_key': draft['llm_api_key'],
        'role': ?role,
        if (role != null && model != null && model != '') 'model': model,
      },
    );
    if (!mounted || !_session.unlocked) return;
    if (role != null) {
      _notice(
        res['ok'] == true
            ? '${res['model']}  ·  ${res['latency_ms']} ms'
            : l.desktopAiTestFailed,
      );
    } else {
      final models = (res['models'] as List? ?? const [])
          .whereType<String>()
          .toList();
      _update(() => _models = models);
      if (models.isEmpty) _notice(l.admEmpty);
    }
  });

  Widget _settingsPage() {
    final cfg = _settings;
    final fields = switch (_tab) {
      _Tab.site => [
        AdminField('site_name', l.admBrand),
        AdminField('site_subtitle', l.admSubtitle),
        AdminField('public_base_url', l.admUrl, full: true),
        AdminField('default_timezone', l.admZone),
        AdminField(
          'default_locale',
          l.admLocale,
          options: const {'zh-CN': '简体中文', 'en': 'English'},
        ),
        AdminField('icp_number', l.admIcp),
        AdminField('icp_url', l.admIcpLink),
        AdminField('footer_text', l.admFooter, full: true),
        AdminField('announcement_banner', l.admBanner, lines: 2),
        AdminField('notify_users_on_banner', l.admNotify, switchValue: true),
      ],
      _Tab.auth => [
        AdminField(
          'registration_mode',
          l.admRegistration,
          options: _registration,
        ),
        AdminField(
          'email_verification_required',
          l.admVerifyMail,
          switchValue: true,
        ),
      ],
      _Tab.mail => [
        AdminField('smtp_host', l.admSmtp),
        AdminField('smtp_port', l.admPort, number: true),
        AdminField('smtp_username', l.admLogin),
        AdminField(
          'smtp_password',
          l.admSmtpPassword,
          secret: true,
          help: cfg['has_smtp_password'] == true ? l.admSavedSecret : null,
        ),
        AdminField('smtp_from', l.admSender),
        AdminField('smtp_use_tls', l.admTls, switchValue: true),
        if (cfg['has_smtp_password'] == true)
          AdminField('clear_smtp_password', l.admClearMail, switchValue: true),
      ],
      _ => [
        AdminField('llm_base_url', l.desktopAiUrlLabel),
        AdminField(
          'llm_api_key',
          l.admKey,
          secret: true,
          help: cfg['has_llm_api_key'] == true ? l.admSavedSecret : null,
        ),
        AdminField('llm_model', l.desktopModel),
        AdminField('llm_planning_model', l.desktopPlanningModel),
        AdminField('llm_negotiation_model', l.desktopNegotiationModel),
        if (cfg['has_llm_api_key'] == true)
          AdminField('clear_llm_api_key', l.admClearKey, switchValue: true),
        AdminField('allow_user_byok', l.admByok, switchValue: true),
        if (_commercial) ...[
          AdminField('free_daily_ai_limit', l.admDailyFree, number: true),
          AdminField('pro_daily_ai_limit', l.admDailyPro, number: true),
        ],
      ],
    };
    return _stack([
      AdminForm(
        key: ValueKey(_tab),
        title: _nav[_tab]!.$1,
        initial: cfg,
        fields: fields,
        changedOnly: true,
        note: switch (_tab) {
          _Tab.mail || _Tab.auth =>
            'SMTP · ${cfg['smtp_configured'] == true ? l.admReady : l.admNotSet}',
          _Tab.ai =>
            '${cfg['llm_configured'] == true ? l.admReady : l.admNotSet} · ${cfg['llm_source'] == 'env' ? l.admEnvironment : l.admSite}',
          _ => null,
        },
        submit: (d) {
          final clear =
              d['clear_smtp_password'] == true ||
              d['clear_llm_api_key'] == true;
          if (clear) {
            d.remove('smtp_password');
            d.remove('llm_api_key');
          }
          _write(
            '/settings',
            d,
            method: 'PATCH',
            confirm: clear
                ? l.admForget
                : d['notify_users_on_banner'] == true
                ? l.admBroadcastConfirm
                : null,
            destructive: clear,
          );
        },
        extra: (data) => switch (_tab) {
          _Tab.mail => Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              SizedBox(
                width: 270,
                child: TextField(
                  controller: _testTo,
                  decoration: InputDecoration(labelText: l.admTestRecipient),
                ),
              ),
              OutlinedButton(
                onPressed: () => _run(() async {
                  if (_testTo.text.trim().isEmpty) {
                    _notice(l.admRequired);
                    return;
                  }
                  final result = await _session.request(
                    '/settings/test-smtp',
                    method: 'POST',
                    data: {...data, 'to_email': _testTo.text.trim()},
                  );
                  _notice('${result['sent_to']} · ${result['latency_ms']} ms');
                }),
                child: Text(l.admSendTest),
              ),
            ],
          ),
          _Tab.ai => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  OutlinedButton(
                    onPressed: () => _probe(data, null),
                    child: Text(l.desktopFetchModels),
                  ),
                  for (final e in _roles.entries)
                    TextButton(
                      onPressed: () => _probe(data, e.key),
                      child: Text('${l.admTest} · ${e.value}'),
                    ),
                ],
              ),
              if (_models.isNotEmpty)
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 150),
                  child: SingleChildScrollView(
                    child: SelectableText(_models.join('    ')),
                  ),
                ),
            ],
          ),
          _Tab.auth => Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => _go(_Tab.mail),
              child: Text(l.admMail),
            ),
          ),
          _ => const SizedBox.shrink(),
        },
      ),
      if (_tab == _Tab.site) ...[
        AdminForm(
          title: l.admBroadcast,
          initial: const {'category': 'platform'},
          fields: [
            AdminField('title', l.admTitle, required: true),
            AdminField(
              'category',
              l.admCategory,
              options: {
                'platform': l.desktopCategorySystem,
                'security': l.desktopSecurity,
                'schedule': l.desktopCategorySchedule,
              },
            ),
            AdminField('body', l.admContent, lines: 3),
          ],
          label: l.admBroadcast,
          submit: (d) => _write(
            '/notifications/broadcast',
            d,
            confirm: l.admBroadcastConfirm,
          ),
        ),
        OnCueSectionCard(
          title: l.admBackup,
          child: _overview['storage_backend'] == 'sqlite'
              ? Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed: _backup,
                    icon: const Icon(Icons.download, size: 15),
                    label: Text(l.admBackup),
                  ),
                )
              : Text(
                  '${_overview['storage_backend']} · ${l.admExternalBackup}',
                ),
        ),
      ],
    ]);
  }

  Widget _prompts() {
    final items = _rows(_page['items']);
    if (items.isEmpty) return Text(l.admEmpty);
    final prompt = _selected ?? items.first;
    final path = '/prompts/${_id(prompt['prompt_key'])}';
    void restore(int v) => _write(
      '$path/rollback',
      {'version': v},
      confirm: '${l.admRollback} · ${prompt['title']} · v$v',
      destructive: true,
    );
    return _stack([
      Wrap(
        spacing: 8,
        runSpacing: 6,
        children: [
          for (final item in items)
            ChoiceChip(
              label: Text(item['title'] as String),
              selected: item == prompt,
              onSelected: (_) => _update(() => _selected = item),
            ),
        ],
      ),
      AdminForm(
        key: ValueKey(prompt['prompt_key']),
        title: '${prompt['title']}  ·  v${prompt['active_version']}',
        note:
            '${prompt['description'] ?? ''}\n${l.admVariables} · ${(prompt['variables'] as List? ?? []).join('  ')}',
        initial: {'content': prompt['active_content']},
        fields: [
          AdminField('content', l.admContent, lines: 10, required: true),
          AdminField('change_note', l.admChangeNote, full: true),
        ],
        submit: (d) => _write(path, d, method: 'PUT'),
      ),
      OnCueSectionCard(
        title: l.admHistory,
        child: Column(
          children: [
            for (final v in [
              <String, dynamic>{
                'version': 0,
                'content': prompt['default_content'],
                'change_note': l.admDefault,
              },
              ..._rows(prompt['versions']),
            ])
              ExpansionTile(
                title: Text(
                  'v${v['version']}   ${v['change_note'] ?? ''}  ·  ${_date(v['created_at'])}',
                ),
                children: [
                  SelectableText(v['content'] as String? ?? ''),
                  if (v['version'] != prompt['active_version'])
                    OutlinedButton(
                      onPressed: () => restore(v['version'] as int),
                      child: Text(l.admRollback),
                    ),
                ],
              ),
          ],
        ),
      ),
    ]);
  }
}
