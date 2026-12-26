part of 'admin_console.dart';

extension _Accounts on _ConsoleState {
  Widget _metrics(Map<String, dynamic> values) => LayoutBuilder(
    builder: (_, box) {
      final n = box.maxWidth >= 740
          ? 4
          : box.maxWidth >= 330
          ? 2
          : 1;
      return Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          for (final e in values.entries)
            SizedBox(
              width: (box.maxWidth - 12 * (n - 1)) / n,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(e.key, style: OnCueTextStyles.bodyMuted(c)),
                      const SizedBox(height: 6),
                      Text(
                        '${e.value ?? '—'}',
                        style: OnCueTextStyles.monoNum(
                          TextStyle(
                            fontSize: 21,
                            fontWeight: OnCueTextStyles.headingWeight,
                            color: c.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );

  Widget _dashboard() {
    String size(String key) =>
        _stats[key] is int ? formatBytes(_stats[key] as int) : '—';
    final extensions = _rows(_data(_overview['commercial'])['extensions']);
    final runtime = _data(_overview['runtime']);
    final cfg = _settings;
    final details = <(String, String, _Tab?)>[
      (
        l.admRuntime,
        '${runtime['coordination_mode'] ?? 'memory'}${runtime['coordination_mode'] == 'redis' ? ' · ${runtime['redis_healthy'] == true ? l.admRedisHealthy : l.admRedisUnhealthy}' : ''}${runtime['node_id'] != null ? ' · ${runtime['node_id']}' : ''}',
        null,
      ),
      (
        l.admBrand,
        [
          cfg['site_name'],
          cfg['public_base_url'],
        ].whereType<String>().where((s) => s.isNotEmpty).join(' · '),
        _Tab.site,
      ),
      if (_commercial)
        (
          l.admExtensions,
          extensions
              .map((e) => '${e['display_name']} (${e['version']})')
              .join(', '),
          _Tab.billing,
        ),
      (
        l.admStorage,
        '${_overview['blob_backend'] == 's3' ? 'S3' : l.admLocal}  ·  ${_stats['total_attachments'] ?? 0}  ·  ${size('attachment_size_bytes')}',
        null,
      ),
      (
        l.admRegistration,
        _registration[cfg['registration_mode']] ?? '—',
        _Tab.auth,
      ),
      (
        l.admVerifyMail,
        cfg['email_verification_required'] == true
            ? l.admEnabled
            : l.admDisabled,
        _Tab.auth,
      ),
      (
        l.admMail,
        cfg['smtp_configured'] != true
            ? l.admNotSet
            : (cfg['smtp_host'] ?? '') == ''
            ? l.admReady
            : '${cfg['smtp_host']}:${cfg['smtp_port']}',
        _Tab.mail,
      ),
      (
        l.admAI,
        cfg['llm_configured'] != true
            ? l.admNotSet
            : '${cfg['llm_model'] ?? ''}  ·  ${cfg['llm_source'] == 'env' ? l.admEnvironment : l.admSite}',
        _Tab.ai,
      ),
      (
        l.admByok,
        cfg['allow_user_byok'] == true ? l.admEnabled : l.admDisabled,
        _Tab.ai,
      ),
      (
        l.admUsers,
        '${l.commonAdminBadge} ${_stats['admin_users']}  ·  ${l.admVerified} ${_stats['verified_email_users']}',
        _Tab.users,
      ),
      (l.admPending, '${_stats['pending_notifications'] ?? 0}', null),
    ];
    final metrics = [
      (
        l.admTotalUsers,
        _stats['total_users'],
        '${l.admActiveUsers} ${_stats['active_users']} · ${l.admDisabled} ${_stats['disabled_users']}',
      ),
      (
        l.admSessions,
        _stats['active_sessions'],
        '${l.admAdminSessions} ${_stats['active_admin_sessions']}',
      ),
      (
        l.admTotalTasks,
        _stats['total_tasks'],
        '${l.admTotalScopes} ${_stats['total_scopes']}',
      ),
      (
        l.admDatabase,
        size('db_size_bytes'),
        switch (_overview['storage_backend']) {
          'sqlite' => 'SQLite WAL',
          'mysql' => 'MySQL',
          'postgresql' => 'PostgreSQL',
          _ => '—',
        },
      ),
    ];
    return _stack([
      Card(
        child: LayoutBuilder(
          builder: (_, box) {
            final cols = box.maxWidth >= 680 ? 4 : 2;
            return Wrap(
              children: [
                for (final (i, m) in metrics.indexed)
                  Container(
                    width: box.maxWidth / cols,
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      border: Border(
                        left: i % cols != 0
                            ? BorderSide(color: c.hair)
                            : BorderSide.none,
                        top: i >= cols
                            ? BorderSide(color: c.hair)
                            : BorderSide.none,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(m.$1, style: OnCueTextStyles.bodyMuted(c)),
                        const SizedBox(height: 4),
                        Text(
                          '${m.$2 ?? '—'}',
                          style: OnCueTextStyles.monoNum(
                            TextStyle(
                              fontSize: 23,
                              fontWeight: OnCueTextStyles.headingWeight,
                              color: c.ink,
                            ),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(m.$3, style: OnCueTextStyles.bodyMuted(c)),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ),
      Text(l.admInstance, style: OnCueTextStyles.sectionTitle(c)),
      Card(
        child: Column(
          children: [
            for (final (i, row) in details.indexed) ...[
              if (i > 0) const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 32),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          row.$1,
                          style: OnCueTextStyles.bodyMuted(c),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          row.$2,
                          textAlign: TextAlign.right,
                          style: TextStyle(fontSize: 12, color: c.ink),
                        ),
                      ),
                      if (row.$3 != null) ...[
                        const SizedBox(width: 8),
                        TextButton(
                          onPressed: () => _go(row.$3!),
                          child: Text(l.admConfigure),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
      OnCueSectionCard(
        title: l.admRecent,
        trailing: TextButton(
          onPressed: () => _go(_Tab.audit),
          child: Text(l.admAudit),
        ),
        child: _logs(_rows(_page['items'])),
      ),
    ]);
  }

  Widget _logs(List<AdminData> logs) => Column(
    children: [
      for (final item in logs)
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          dense: true,
          title: Text('${item['summary'] ?? item['action']}'),
          subtitle: Text(
            '${_date(item['created_at'])}   ·   ${item['actor_label'] ?? '—'}   ·   ${item['action']}',
          ),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: SelectableText(
                '${item['target_type']}  ${item['target_id'] ?? ''}',
              ),
            ),
            for (final e in _data(item['meta']).entries)
              if (!RegExp(
                    r'password|secret|token|api_key|credential',
                    caseSensitive: false,
                  ).hasMatch(e.key) &&
                  (e.value is String || e.value is num || e.value is bool))
                Align(
                  alignment: Alignment.centerLeft,
                  child: SelectableText('${e.key}  ·  ${e.value}'),
                ),
          ],
        ),
      if (logs.isEmpty) Text(l.admEmpty, style: OnCueTextStyles.bodyMuted(c)),
    ],
  );

  Widget _records() {
    final users = _tab == _Tab.users;
    final items = _rows(_page['items']);
    final total = _page['total'] as int? ?? items.length;
    final filters = {
      '': l.admAll,
      if (users) ...{
        'active': l.admActive,
        'disabled': l.admDisabled,
        'unverified': l.admUnverified,
        'admin': l.commonAdminBadge,
      } else ...{
        'admin.': l.commonAdminBadge,
        'settings.': l.admSite,
        'prompt.': l.admPrompts,
        'user.': l.admUsers,
        'cli.': 'CLI',
      },
    };
    void search(int offset) => _run(() async {
      _offset = offset;
      _search = _query.text.trim();
      await _fetch();
    });
    final list = _stack([
      Wrap(
        spacing: 10,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SizedBox(
            width: 280,
            child: TextField(
              controller: _query,
              decoration: InputDecoration(
                hintText: l.commonSearch,
                prefixIcon: const Icon(Icons.search, size: 17),
              ),
              onSubmitted: (_) => search(0),
            ),
          ),
          DropdownButton<String>(
            value: _filter,
            items: [
              for (final entry in filters.entries)
                DropdownMenuItem(value: entry.key, child: Text(entry.value)),
            ],
            onChanged: (v) {
              _filter = v ?? '';
              search(0);
            },
          ),
          OutlinedButton(
            onPressed: () => search(0),
            child: Text(l.commonSearch),
          ),
        ],
      ),
      if (users)
        Card(
          child: Column(
            children: [
              if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: Text(l.admEmpty),
                ),
              for (final u in items)
                ListTile(
                  key: ValueKey('user-${u['user_id']}'),
                  selected: _selected == u,
                  selectedTileColor: c.brandSoft,
                  title: Wrap(
                    spacing: 9,
                    runSpacing: 3,
                    children: [
                      Text('${u['display_name']}   @${u['username']}'),
                      if (u['is_instance_admin'] == true)
                        Text(
                          l.commonAdminBadge,
                          style: TextStyle(color: c.brand, fontSize: 12),
                        ),
                      if (u['is_disabled'] == true)
                        Text(l.admDisabled, style: TextStyle(color: c.danger)),
                    ],
                  ),
                  subtitle: Text(
                    '${u['email'] ?? '—'}  ·  ${u['email_verified'] == true ? l.admVerified : l.admUnverified}  ·  ${_date(u['created_at'])}',
                  ),
                  trailing: const Icon(Icons.chevron_right, size: 16),
                  onTap: () => _update(() => _selected = u),
                ),
            ],
          ),
        )
      else
        OnCueSectionCard(child: _logs(items)),
      Wrap(
        alignment: WrapAlignment.end,
        spacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            '${items.isEmpty ? 0 : _offset + 1}–${_offset + items.length} / $total',
          ),
          TextButton(
            onPressed: _offset > 0 ? () => search(_offset - _limit) : null,
            child: Text(l.admPrev),
          ),
          TextButton(
            onPressed: _offset + items.length < total
                ? () => search(_offset + _limit)
                : null,
            child: Text(l.admNext),
          ),
        ],
      ),
    ]);
    if (_selected == null) return list;
    return LayoutBuilder(
      builder: (_, box) {
        final drawer = KeyedSubtree(
          key: ValueKey(_selected!['user_id']),
          child: _userDetails(_selected!),
        );
        if (box.maxWidth < 810) return drawer;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: list),
            const SizedBox(width: 16),
            SizedBox(width: 365, child: drawer),
          ],
        );
      },
    );
  }

  Widget _userDetails(AdminData user) {
    final who = '${user['display_name']} (@${user['username']})';
    final other = widget.userId != user['user_id'];
    final path = '/users/${_id(user['user_id'])}';
    return _stack([
      OnCueSectionCard(
        title: who,
        trailing: IconButton(
          onPressed: () => _update(() => _selected = null),
          icon: const Icon(Icons.close, size: 16),
        ),
        child: SelectableText(
          "${user['user_id']}\n${user['email'] ?? '—'}\n${_date(user['created_at'])}",
        ),
      ),
      AdminForm(
        title: l.admUsers,
        initial: user,
        changedOnly: true,
        fields: [
          if (other)
            AdminField(
              'is_instance_admin',
              l.commonAdminBadge,
              switchValue: true,
            ),
          if ((user['email'] as String? ?? '').isNotEmpty)
            AdminField('email_verified', l.admVerified, switchValue: true),
          if (other) AdminField('is_disabled', l.admDisable, switchValue: true),
        ],
        submit: (d) => _write(
          path,
          d,
          method: 'PATCH',
          confirm: '${l.admChangeUser} $who',
          destructive: true,
        ),
      ),
      if (other) ...[
        AdminForm(
          title: l.admReset,
          initial: const {},
          fields: [
            AdminField(
              'new_password',
              l.admPasswordNew,
              secret: true,
              required: true,
            ),
          ],
          label: l.admReset,
          submit: (d) => _write(
            '$path/reset-password',
            d,
            confirm: '${l.admReset} · $who\n${l.admSignOutAll}',
            destructive: true,
          ),
        ),
        OutlinedButton(
          onPressed: () => _write(
            '$path/revoke-sessions',
            null,
            confirm: '${l.admSignOutAll} · $who',
            destructive: true,
          ),
          child: Text(l.admSignOutAll),
        ),
      ],
    ]);
  }
}
