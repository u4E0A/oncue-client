part of 'admin_console.dart';

extension _Billing on _ConsoleState {
  Map<String, String> get _subjectOptions => {
    'user': l.admSubjectUser,
    'organization': l.admSubjectOrg,
  };
  AdminData get _policy => _data(_page['settings']);
  List<AdminData> get _currencies => _rows(_policy['enabled_currencies']);
  Map<String, String> get _codes => {
    for (final currency in _currencies)
      currency['code'] as String: '${currency['code']} · ${currency['name']}',
  };
  int _digits(String code) =>
      _currencies.where((v) => v['code'] == code).firstOrNull?['minor_unit']
          as int? ??
      2;
  String _money(dynamic amount, dynamic code) => amount is int && code is String
      ? formatBillingPrice(
          amount,
          code,
          _currencies.map(BillingCurrency.fromJson).toList(),
        )
      : '—';

  Widget _billing() {
    if (_page.isEmpty) return const SizedBox.shrink();
    final stats = _data(_page['stats']);
    final sections = {
      'overview': l.admOverview,
      'channels': l.admChannels,
      'plans': l.admPlans,
      'currencies': l.admCurrencies,
      'orders': l.admOrders,
      'subscriptions': l.admSubscriptions,
    };
    return _stack([
      Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final e in sections.entries)
            ChoiceChip(
              key: ValueKey('billing-${e.key}'),
              label: Text(e.value),
              selected: _billingSection == e.key,
              onSelected: (_) => _run(() async {
                _filter = '';
                _billingSection = e.key;
                _selected = null;
                _page = {};
                await _fetch();
              }),
            ),
        ],
      ),
      switch (_billingSection) {
        'channels' => _channels(),
        'plans' => _plans(),
        'currencies' => _currencyRules(),
        'orders' || 'subscriptions' => _transactions(),
        _ => _stack([
          _metrics({
            l.admOrders: stats['total_orders'],
            l.admPaid: stats['paid_orders'],
            l.admDeferredConflict: stats['deferred_conflict_orders'] ?? 0,
            l.admPendingOrder: stats['pending_orders'],
            l.admActiveSubscriptions: stats['active_subscriptions'],
            for (final e in _data(stats['revenue_by_currency']).entries)
              l.admNetRevenue(e.key): _money(e.value, e.key),
          }),
          OnCueSectionCard(
            title: l.admCallbacks,
            child: Column(
              children: [
                for (final event in _rows(_page['recent_webhooks']))
                  ListTile(
                    dense: true,
                    title: Text(
                      '${event['channel_id']} · ${event['event_type']} · ${event['processing_status']}',
                    ),
                    subtitle: Text(
                      '${_date(event['received_at'])} · ${event['summary']}',
                    ),
                    leading: Icon(
                      event['signature_valid'] == true
                          ? Icons.verified_outlined
                          : Icons.warning_amber_outlined,
                      size: 16,
                    ),
                  ),
              ],
            ),
          ),
        ]),
      },
    ]);
  }

  Widget _channels() {
    final cards = <Widget>[];
    for (final channel in _rows(_page['channels'])) {
      final schema = _data(channel['schema']),
          path = '/billing/channels/${_id(channel['channel_id'])}';
      final public = _rows(schema['public_fields']),
          secret = _rows(schema['secret_fields']);
      final fields = _data(channel['secret_fields_set']);
      final supported = channel['supported_currencies'] as List? ?? const [];
      final codes = {..._codes.keys, ...supported.whereType<String>()};
      cards.add(
        AdminForm(
          key: ValueKey(path),
          title: channel['display_name'] as String,
          note: channel['webhook_url'] as String?,
          initial: {
            ...channel,
            for (final code in codes) 'code.$code': supported.contains(code),
            for (final f in public)
              'public.${f['key']}':
                  _data(channel['public_config'])[f['key']] ??
                  f['default_value'],
          },
          fields: [
            AdminField('display_name', l.admName, required: true),
            AdminField(
              'environment',
              l.admEnv,
              options: {'sandbox': l.admSandbox, 'production': l.admLive},
            ),
            AdminField('enabled', l.admEnabled, switchValue: true),
            for (final code in codes)
              AdminField('code.$code', code, switchValue: true),
            for (final f in public)
              AdminField(
                'public.${f['key']}',
                f['label'] as String,
                required: f['required'] == true && channel['enabled'] == true,
                help: f['help_text'] as String?,
                lines: f['input_type'] == 'textarea' ? 3 : 1,
                options: f['input_type'] == 'select'
                    ? {
                        for (final o in _rows(f['options']))
                          o['value'] as String: o['label'] as String,
                      }
                    : null,
              ),
            for (final f in secret) ...[
              AdminField(
                'secret.${f['key']}',
                f['label'] as String,
                secret: true,
                help: fields[f['key']] == true
                    ? l.admSavedSecret
                    : f['help_text'] as String?,
              ),
              if (fields[f['key']] == true)
                AdminField(
                  'clear.${f['key']}',
                  '${l.admClear} · ${f['label']}',
                  switchValue: true,
                ),
            ],
          ],
          extra: (_) => Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => _run(() async {
                final res = await _session.request(
                  '$path/test',
                  method: 'POST',
                );
                _notice(
                  res['message'] as String? ??
                      (res['ok'] == true ? l.admReady : l.admFailed),
                );
              }),
              child: Text(l.admTest),
            ),
          ),
          submit: (d) => _write(
            path,
            {
              'display_name': d['display_name'],
              'enabled': d['enabled'],
              'environment': d['environment'],
              'supported_currencies': [
                for (final code in codes)
                  if (d['code.$code'] == true) code,
              ],
              'public_config': {
                ..._data(channel['public_config']),
                for (final f in public)
                  if (d.containsKey('public.${f['key']}'))
                    f['key']: d['public.${f['key']}'],
              },
              'secrets': {
                for (final f in secret)
                  if (d.containsKey('secret.${f['key']}') &&
                      d['clear.${f['key']}'] != true)
                    f['key']: d['secret.${f['key']}'],
              },
              'clear_secrets': [
                for (final f in secret)
                  if (d['clear.${f['key']}'] == true) f['key'],
              ],
            },
            method: 'PUT',
            confirm: '${l.commonSave} · ${channel['display_name']}',
          ),
        ),
      );
    }
    return cards.isEmpty ? Text(l.admEmpty) : _stack(cards);
  }

  Widget _currencyRules() {
    final entries = [..._currencies, ?_selected];
    return _stack([
      AdminForm(
        title: l.admCurrencies,
        initial: _policy,
        changedOnly: true,
        fields: [
          AdminField('default_currency', l.admCurrency, options: _codes),
          AdminField('order_expire_minutes', l.admExpire, number: true),
          AdminField('grace_period_days', l.admGrace, number: true),
          AdminField('contact_email', l.admContact),
          AdminField('invoice_note', l.admInvoice, lines: 2),
          AdminField('enforcement_enabled', l.admEnforce, switchValue: true),
          AdminField(
            'subscription_management_enabled',
            l.admSubMgmtEnabled,
            switchValue: true,
          ),
          AdminField(
            'checkout_enabled',
            l.admCheckoutEnabled,
            switchValue: true,
          ),
        ],
        submit: (d) => _write(
          '/billing/settings',
          d,
          method: 'PATCH',
          confirm: l.admCurrencies,
        ),
      ),
      for (final item in entries)
        AdminForm(
          key: ValueKey(item),
          title: item['code'] as String? ?? l.commonAdd,
          initial: item,
          fields: [
            if (item == _selected)
              AdminField('code', l.admCurrency, required: true),
            AdminField('name', l.admName, required: true),
            AdminField('symbol', l.admSymbol, required: true),
            AdminField(
              'minor_unit',
              l.admPrecision,
              number: true,
              required: true,
            ),
            if (item['code'] != _policy['default_currency'])
              AdminField('enabled', l.admEnabled, switchValue: true),
          ],
          extra:
              item != _selected && item['code'] != _policy['default_currency']
              ? (_) => Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () => _write(
                      '/billing/settings',
                      {
                        'enabled_currencies': _currencies
                            .where((v) => v != item)
                            .toList(),
                      },
                      method: 'PATCH',
                      confirm: '${l.commonDelete} · ${item['code']}',
                      destructive: true,
                    ),
                    child: Text(l.commonDelete),
                  ),
                )
              : null,
          submit: (d) => _write(
            '/billing/settings',
            {
              'enabled_currencies': [
                for (final c in entries)
                  if (c != _selected || c == item)
                    c == item ? {...item, ...d} : c,
              ],
            },
            method: 'PATCH',
            confirm: l.admCurrencies,
          ),
        ),
      if (_selected == null)
        OutlinedButton(
          onPressed: () => _update(() => _selected = {'enabled': true}),
          child: Text(l.commonAdd),
        ),
    ]);
  }

  Widget _plans() {
    final plans = _rows(_page['plans']);
    final plan = _selected;
    if (plan == null) {
      return _stack([
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton(
            onPressed: () => _update(
              () => _selected = {
                'currency': _policy['default_currency'],
                'subject_type': 'user',
                'sort_order': 0,
                'is_active': true,
              },
            ),
            child: Text(l.commonAdd),
          ),
        ),
        for (final p in plans)
          Card(
            child: ListTile(
              title: Text(
                '${p['display_name']} · ${_subjectOptions[p['subject_type']] ?? p['subject_type'] ?? l.admSubjectUser}',
              ),
              subtitle: Text(
                '${p['plan_id']}   ·   ${_money(p['monthly_price_cents'], p['currency'])} / ${l.billingCycleMonthly}   ·   ${p['is_active'] == true ? l.admEnabled : l.admDisabled}',
              ),
              trailing: const Icon(Icons.edit_outlined, size: 16),
              onTap: () => _update(() => _selected = p),
            ),
          ),
      ]);
    }
    final create = plan['plan_id'] == null;
    final isDefaultFree = plan['is_default_free'] == true;
    final prices = {
      ..._data(plan['pricing_overrides']),
      plan['currency'] as String: plan,
    };
    final codes = {..._codes.keys, ...prices.keys};
    final cycles = {
      'monthly_price_cents': l.billingCycleMonthly,
      'yearly_price_cents': l.billingCycleYearly,
    };
    final gates = _data(plan['gateway_price_map']);
    return _stack([
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton(
          onPressed: () => _update(() => _selected = null),
          child: Text(l.commonBack),
        ),
      ),
      AdminForm(
        key: ValueKey('admin-plan-form-${plan['plan_id'] ?? 'new'}'),
        title: plan['display_name'] as String? ?? l.admPlans,
        note: l.admPriceHint,
        initial: {
          ...plan,
          for (final code in codes)
            for (final cycle in cycles.keys)
              '$code.$cycle': _data(prices[code])[cycle] == null
                  ? ''
                  : billingAmountText(
                      _data(prices[code])[cycle] as int,
                      _digits(code),
                    ),
          'features': (plan['features'] as List? ?? []).join('\n'),
          'gateway': gates.entries.map((e) => '${e.key}=${e.value}').join('\n'),
        },
        fields: [
          if (create) AdminField('plan_id', l.admPlanId, required: true),
          AdminField('display_name', l.admName, required: true),
          AdminField(
            'subject_type',
            l.admSubjectType,
            options: _subjectOptions,
            required: true,
            readOnly: !create,
          ),
          AdminField(
            'currency',
            l.admCurrency,
            options: _codes,
            required: true,
          ),
          for (final code in codes)
            for (final cycle in cycles.entries)
              AdminField(
                '$code.${cycle.key}',
                '$code · ${cycle.value}',
                currencyDigits: _digits(code),
              ),
          AdminField('description', l.admDescription, lines: 2),
          AdminField('features', l.admFeatures, lines: 3),
          AdminField('gateway', l.admGateway, lines: 2),
          for (final e in {
            'daily_ai_limit': l.billingQuotaAi,
            'max_team_members': l.billingQuotaMembers,
            'max_org_seats': l.admMaxOrgSeats,
            'max_free_orgs': l.admMaxFreeOrgs,
            'max_attachment_bytes': '${l.billingQuotaFile} (B)',
            'max_storage_bytes': l.admStorageLimit,
          }.entries)
            AdminField(e.key, e.value, number: true, optionalNumber: true),
          AdminField('sort_order', l.admSort, number: true),
          AdminField(
            'is_active',
            l.admEnabled,
            switchValue: true,
            readOnly: isDefaultFree,
          ),
          AdminField(
            'is_default_free',
            l.admDefaultFree,
            switchValue: true,
            readOnly: isDefaultFree,
          ),
        ],
        submit: (d) {
          final primary = d['currency'];
          final overrides = <String, AdminData>{};
          for (final code in codes) {
            final price = {
              for (final key in cycles.keys) key: d.remove('$code.$key'),
            };
            if (code != primary && price.values.every((v) => v == null)) {
              continue;
            }
            if (price['monthly_price_cents'] == null) {
              _notice('$code · ${l.billingCycleMonthly} · ${l.admRequired}');
              return;
            }
            if (code == primary) {
              d.addAll(price);
            } else {
              overrides[code] = price;
            }
          }
          final map = <String, String>{};
          for (final line in (d.remove('gateway') as String).split('\n')) {
            if (line.trim().isEmpty) continue;
            final i = line.indexOf('=');
            if (i <= 0 || i == line.length - 1) {
              _notice(l.admGateway);
              return;
            }
            map[line.substring(0, i).trim()] = line.substring(i + 1).trim();
          }
          d['plan_id'] ??= plan['plan_id'];
          d['subject_type'] ??= plan['subject_type'];
          if (d['is_default_free'] == true) {
            d['is_active'] = true;
          }
          d['gateway_price_map'] = map;
          d['pricing_overrides'] = overrides;
          d['features'] = (d['features'] as String)
              .split('\n')
              .map((v) => v.trim())
              .where((v) => v.isNotEmpty)
              .toList();
          _write(
            create
                ? '/billing/plans'
                : '/billing/plans/${_id(plan['plan_id'])}',
            d,
            method: create ? 'POST' : 'PUT',
            confirm: '${l.commonSave} · ${d['display_name']}',
          );
        },
      ),
      if (!create && plan['is_default_free'] != true)
        TextButton(
          onPressed: () => _write(
            '/billing/plans/${_id(plan['plan_id'])}',
            null,
            method: 'DELETE',
            confirm: '${l.commonDelete} · ${plan['display_name']}',
            destructive: true,
          ),
          child: Text(l.commonDelete),
        ),
    ]);
  }

  Widget _transactions() {
    final orders = _billingSection == 'orders';
    final items = _rows(_data(_page['listing'])['items']);
    final statuses = orders
        ? {
            for (final status in [
              'paid',
              'deferred_conflict',
              'pending',
              'expired',
              'refunded',
              'failed',
              'canceled',
            ])
              status: localizedOrderStatusLabel(status, l),
          }
        : {
            'active': l.billingSubActive,
            'past_due': l.billingSubPastDue,
            'expired': l.billingSubExpired,
            'canceled': l.billingSubCanceled,
          };
    final plans = {
      for (final plan in _rows(_page['plans']))
        if (plan['is_active'] == true)
          plan['plan_id'] as String: plan['display_name'] as String,
    };
    return _stack([
      if (!orders)
        AdminForm(
          title: l.admGrant,
          initial: const {'action': 'grant', 'subject_type': 'user'},
          fields: [
            AdminField(
              'subject_type',
              l.admSubjectType,
              options: _subjectOptions,
            ),
            AdminField('target_ident', l.admSubjectTarget, required: true),
            AdminField(
              'action',
              l.admAction,
              options: {'grant': l.admIssue, 'revoke': l.admRevoke},
            ),
            AdminField('plan_id', l.desktopOrderPlan, options: plans),
            AdminField(
              'duration_days',
              l.admDays,
              number: true,
              optionalNumber: true,
            ),
          ],
          submit: (d) {
            final grant = d['action'] == 'grant';
            if (grant && (d['plan_id'] == null || d['duration_days'] == null)) {
              _notice(l.admRequired);
              return;
            }
            if (!grant) {
              d.remove('plan_id');
              d.remove('duration_days');
            }
            _write(
              '/billing/subscriptions/grant',
              d,
              confirm:
                  '${grant ? l.admIssue : l.admRevoke} · ${d['target_ident']} ${plans[d['plan_id']] ?? ''} ${d['duration_days'] ?? ''}',
              destructive: !grant,
            );
          },
        ),
      Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final e in {'': l.admAll, ...statuses}.entries)
            ChoiceChip(
              label: Text(e.value),
              selected: _filter == e.key,
              onSelected: (_) => _run(() async {
                _filter = e.key;
                await _fetch();
              }),
            ),
        ],
      ),
      if (items.isEmpty) Text(l.admEmpty),
      for (final item in items)
        Card(
          child: ListTile(
            title: Text(
              [
                item['subject_label'] ??
                    item['user_display_name'] ??
                    item['username'] ??
                    item['user_id'] ??
                    item['subject_id'],
                item['plan_name_snapshot'] ?? item['plan_name'],
                statuses[item['status']] ?? item['status'],
                if (orders && item['deferred_conflict'] == true)
                  l.orderStatusDeferredConflict,
              ].join(' · '),
            ),
            subtitle: SelectableText(
              [
                '${item['order_id'] ?? item['subscription_id']} · ${item['channel_id']} · ${_date(item[orders ? 'created_at' : 'current_period_end'])}',
                if (orders &&
                    item['deferred_conflict'] == true &&
                    (item['conflict_message'] as String?)?.isNotEmpty == true)
                  item['conflict_message'] as String,
              ].join('\n'),
              style: (orders && item['deferred_conflict'] == true)
                  ? TextStyle(color: c.warn)
                  : null,
            ),
            trailing: orders
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(_money(item['amount_cents'], item['currency'])),
                      if (((item['refunded_amount_cents'] as num?)?.toInt() ?? 0) > 0)
                        Text(
                          l.admRefundedAmount(
                            _money(item['refunded_amount_cents'], item['currency']),
                          ),
                          style: TextStyle(fontSize: 10, color: c.warn),
                        ),
                      if (item['deferred_conflict'] == true &&
                          item['status'] == 'paid' &&
                          item['order_id'] is String)
                        Wrap(
                          spacing: 4,
                          children: [
                            TextButton(
                              style: TextButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                                padding: const EdgeInsets.symmetric(horizontal: 6),
                              ),
                              onPressed: () => _write(
                                '/billing/orders/${Uri.encodeComponent(item['order_id'] as String)}/reconcile',
                                const {'action': 'mark_resolved'},
                                confirm: l.admReconcileResolveConfirm,
                              ),
                              child: Text(l.admReconcileResolve),
                            ),
                            TextButton(
                              style: TextButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                                padding: const EdgeInsets.symmetric(horizontal: 6),
                                foregroundColor: c.danger,
                              ),
                              onPressed: () => _write(
                                '/billing/orders/${Uri.encodeComponent(item['order_id'] as String)}/reconcile',
                                const {'action': 'mark_refunded'},
                                confirm: l.admReconcileRefundConfirm,
                                destructive: true,
                              ),
                              child: Text(l.admReconcileRefund),
                            ),
                          ],
                        ),
                    ],
                  )
                : null,
          ),
        ),
    ]);
  }
}
