import 'dart:async';

import 'package:dio/dio.dart' show CancelToken;
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/api_problem_localizer.dart';
import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/network/oncue_api_client.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/task_rules.dart';
import '../../core/widgets/widgets.dart';
import '../auth/auth_controller.dart';
import '../schedule/composer_commands.dart';
import '../workspace/api_error_feedback.dart';
import '../workspace/workspace_providers.dart';
import 'review_panel.dart';

Future<bool?> showIngestDialog(
  BuildContext context,
  List<Scope> scopes,
  String? scopeId,
  String initial, {
  bool autoStart = false,
  String? initialPerspective,
  String? initialRecipientId,
}) => showDialog<bool>(
  context: context,
  barrierDismissible: false,
  builder: (_) => IngestDialog(
    scopes: scopes,
    scopeId: scopeId,
    initial: initial,
    autoStart: autoStart,
    initialPerspective: initialPerspective,
    initialRecipientId: initialRecipientId,
  ),
);

class IngestDialog extends ConsumerStatefulWidget {
  const IngestDialog({
    super.key,
    required this.scopes,
    required this.scopeId,
    required this.initial,
    this.autoStart = false,
    this.initialPerspective,
    this.initialRecipientId,
  });
  final List<Scope> scopes;
  final String? scopeId;
  final String initial;
  final bool autoStart;
  final String? initialPerspective;
  final String? initialRecipientId;
  @override
  ConsumerState<IngestDialog> createState() => _IngestDialogState();
}

class _IngestDialogState extends ConsumerState<IngestDialog> {
  late final _input = TextEditingController(text: widget.initial);
  late String _scope = widget.scopeId ?? widget.scopes.first.scopeId;
  late final OnCueApiClient _api;
  late final String _user;
  String _mode = 'batch';
  late String _perspective = widget.initialPerspective ?? 'auto';
  late String? _recipient = widget.initialRecipientId;
  String? _error;
  IngestRun? _run;
  ReviewSelection? _selection;
  CancelToken? _start;
  bool _busy = false, _checkStatus = false;
  Timer? _poll;
  StreamSubscription<OnCueDomainEvent>? _progress;
  String? _stage;

  bool _isPersonalScope(String scopeId) {
    final s = widget.scopes.where((x) => x.scopeId == scopeId).firstOrNull;
    return s?.effectiveTier == 'PERSONAL' || scopeId.startsWith('personal/');
  }

  void _clearRecipientIfPersonal() {
    if (_isPersonalScope(_scope)) {
      _recipient = null;
      if (_perspective == 'pasted_dm_from_me') {
        _perspective = 'auto';
      }
    }
  }

  @override
  void initState() {
    super.initState();
    // Capture the actor and client before any asynchronous input or file picker.
    _api = ref.read(apiClientProvider)!;
    final auth = ref.read(authControllerProvider);
    final limits = auth.capabilities?.limits ?? const InstanceLimits();
    _user = auth.user!.userId;
    final parsed = parseLeadingSlashCommand(_input.text);
    if (parsed != null) {
      _input.text = parsed.cleanText;
      _mode = parsed.mode;
      if (parsed.isPrivate) {
        _scope =
            widget.scopes
                .where((s) => s.effectiveTier == 'PERSONAL')
                .firstOrNull
                ?.scopeId ??
            _scope;
      }
    } else if (widget.autoStart) {
      _mode = _input.text.trim().length > limits.batchThresholdChars
          ? 'batch'
          : 'auto';
    }
    _clearRecipientIfPersonal();
    if (widget.autoStart &&
        !auth.isOfflineSession &&
        _input.text.trim().isNotEmpty) {
      final scopeMembers =
          ref.read(membersByScopeProvider).valueOrNull?.data[_scope] ??
          const <ScopeMember>[];
      final validRecipients = {
        for (final m in scopeMembers)
          if (m.userId != _user) m.userId,
      };
      final recipientOk =
          _perspective != 'pasted_dm_from_me' ||
          (_recipient != null && validRecipients.contains(_recipient));
      final limit = _mode == 'plan'
          ? limits.maxPlanChars
          : limits.maxIngestChars;
      if (recipientOk) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_active && _run == null && !_busy) {
            _submit(limit);
          }
        });
      }
    }
  }

  @override
  void dispose() {
    _poll?.cancel();
    _start?.cancel();
    _progress?.cancel();
    _input.dispose();
    super.dispose();
  }

  bool get _active {
    if (!mounted) return false;
    final auth = ref.read(authControllerProvider);
    return !auth.isOfflineSession &&
        auth.user?.userId == _user &&
        ref.read(apiClientProvider) == _api;
  }

  void _accept(IngestRun next) {
    if (!_active) return;
    final l = context.l10n;
    if ((next.scopeId != null && next.scopeId != _scope) ||
        (_run != null && next.id != _run!.id)) {
      throw const FormatException('Unexpected run');
    }
    _checkStatus = false;
    if (next.status == 'COMPLETED') {
      invalidateWorkspaceData(ref);
      showOnCueSnackBar(
        context,
        '${l.ingestDone} · ${l.ingestTasks} ${next.count('committed_task_ids')} · ${l.ingestFacts} ${next.count('committed_fact_ids')}',
      );
      Navigator.pop(context, true);
    } else if (next.status == 'CANCELLED') {
      Navigator.pop(context, false);
    } else if (next.waiting) {
      _selection ??= ReviewSelection(next);
      _run = next;
    } else if (next.status == 'RUNNING') {
      _run = next;
      _poll?.cancel();
      _poll = Timer(const Duration(seconds: 2), () {
        if (_active) _refresh();
      });
    } else {
      _run = null;
      _selection = null;
      _error = next.error ?? l.ingestFailed;
    }
  }

  Future<void> _execute(Future<void> Function() action) async {
    if (_busy || !_active) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } on ApiProblemException catch (e) {
      if (mounted && _active && _start?.isCancelled != true) {
        if (_run != null) _checkStatus = true;
        if (e.isStructuredLimitError) {
          await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
        } else {
          _error = e.isLlmNotConfigured
              ? context.l10n.ingestNoModel
              : localizeApiProblem(e, context.l10n);
        }
      }
    } on Exception {
      if (mounted && _active) _error = context.l10n.ingestFailed;
    } finally {
      await _progress?.cancel();
      _progress = null;
      _stage = null;
      _start = null;
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _refresh() =>
      _execute(() async => _accept(await _api.getRun(_run!.id)));

  Future<void> _submit(int limit) => _execute(() async {
    var effectiveLimit = limit;
    var text = _input.text.trim();
    final parsed = parseLeadingSlashCommand(_input.text);
    if (parsed != null) {
      _mode = parsed.mode;
      if (parsed.isPrivate) {
        _scope =
            widget.scopes
                .where((s) => s.effectiveTier == 'PERSONAL')
                .firstOrNull
                ?.scopeId ??
            _scope;
      }
      _clearRecipientIfPersonal();
      _input.text = parsed.cleanText;
      text = parsed.cleanText.trim();
      final limits =
          ref.read(authControllerProvider).capabilities?.limits ??
          const InstanceLimits();
      effectiveLimit = _mode == 'plan'
          ? limits.maxPlanChars
          : limits.maxIngestChars;
    }
    if (text.isEmpty || text.length > effectiveLimit) return;
    final perspective = _perspective == 'auto'
        ? (RegExp(r'^[^:：\n]{1,32}[:：]', multiLine: true).hasMatch(text)
              ? 'group_chat'
              : 'self_composer')
        : _perspective;
    // Until the server returns a run ID, stages are informational only.
    // Never cancel or resume a run using a guessed event ID.
    final since = DateTime.now().subtract(const Duration(seconds: 2));
    _progress = ref.read(sseClientProvider)?.events.listen((event) {
      if (!mounted ||
          !_active ||
          _start == null ||
          event.eventType != 'run.stage_changed' ||
          event.scopeId != _scope ||
          event.actorId != _user ||
          event.occurredAt.isBefore(since) ||
          !const {'ingest', 'planner'}.contains(event.payload['graph_name'])) {
        return;
      }
      final l = context.l10n;
      final phase = switch (event.payload['stage']) {
        'reading_context' => l.ingestReading,
        'checking_conflicts' => l.ingestChecking,
        'extracting' => l.ingestExtracting,
        'planning' => l.ingestPlanning,
        _ => l.ingestWorking,
      };
      final done = event.payload['completed_chunks'],
          total = event.payload['total_chunks'];
      setState(
        () => _stage = done is int && total is int
            ? '$phase  $done / $total'
            : phase,
      );
    });
    _start = CancelToken();
    final next = await _api.startIngest(
      scopeId: _scope,
      text: text,
      mode: _mode,
      speakerId: _user,
      perspective: perspective,
      addresseeId: _recipient,
      cancelToken: _start,
    );
    if (_start?.isCancelled == true) return;
    _accept(next);
  });

  Future<void> _approve() => _execute(() async {
    final selection = _selection!;
    _checkStatus = true;
    _accept(
      await _api.approveRun(
        _run!.id,
        tasks: selection.selectedTasks,
        facts: selection.selectedFacts,
        draftHash: _run!.draftHash,
      ),
    );
  });

  Future<void> _close() async {
    if (_busy) {
      _start?.cancel();
      return;
    }
    if (_run == null) {
      Navigator.pop(context, false);
      return;
    }
    final l = context.l10n;
    _poll?.cancel();
    final discard = await showConfirmDialog(
      context: context,
      title: l.ingestDiscard,
      message: l.ingestDiscardHint,
      destructive: true,
    );
    if (!_active) return;
    if (!discard) {
      if (_run!.status == 'RUNNING') await _refresh();
      return;
    }
    await _execute(() async {
      if (_checkStatus || _run!.status == 'RUNNING') {
        final latest = await _api.getRun(_run!.id);
        if (!_active) return;
        if (!latest.waiting && latest.status != 'RUNNING') {
          _accept(latest);
          return;
        }
      }
      _accept(await _api.cancelRun(_run!.id));
    });
  }

  Future<void> _files(InstanceLimits limits) => _execute(() async {
    final picked = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['md', 'markdown', 'txt', 'vtt', 'log'],
    );
    for (final file in picked) {
      if (!_active) return;
      final length = await file.length();
      if (!mounted || !_active) return;
      if (length == null ||
          length <= 0 ||
          length > limits.maxParserUploadBytes) {
        _error = '${file.name} · ${context.l10n.ingestInvalidFile}';
        continue;
      }
      final bytes = await file.readAsBytes();
      if (!_active) return;
      final text = await _api.parseDocument(file.name, bytes);
      if (!_active) return;
      _input.text = [
        _input.text.trim(),
        text.trim(),
      ].where((s) => s.isNotEmpty).join('\n\n');
    }
  });

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final l = context.l10n;
    final c = context.oncueColors;
    if (ref.watch(apiClientProvider) != _api ||
        auth.user?.userId != _user ||
        auth.isOfflineSession) {
      return AlertDialog(
        content: Text(l.commonOfflineReadOnlyBadge),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l.commonClose),
          ),
        ],
      );
    }
    final limits = auth.capabilities?.limits ?? const InstanceLimits();
    final limit = _mode == 'plan' ? limits.maxPlanChars : limits.maxIngestChars;
    final members =
        ref.watch(membersByScopeProvider).valueOrNull?.data[_scope] ??
        const <ScopeMember>[];
    final names = {
      for (final m in members) m.userId: m.displayName,
      _user: auth.user!.displayName,
    };
    final s = _selection;
    final review = s != null && _run!.waiting;
    final raw = _input.text.trim();
    final parsed = parseLeadingSlashCommand(_input.text);
    final cleanText = (parsed?.cleanText ?? raw).trim();
    final isPersonal = _isPersonalScope(_scope);
    final valid =
        cleanText.isNotEmpty &&
        cleanText.length <= limit &&
        (_perspective != 'pasted_dm_from_me' ||
            (!isPersonal &&
                _recipient != null &&
                _recipient != _user &&
                names.containsKey(_recipient)));
    final scope = widget.scopes.firstWhere(
      (v) => v.scopeId == _scope,
      orElse: () => widget.scopes.first,
    );
    final title = review
        ? (_run!.review['kind'] == 'staging_inbox'
              ? l.ingestStage
              : l.ingestReview)
        : l.ingestTitle;
    final panel = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 12, 10),
          child: Row(
            children: [
              Icon(Icons.auto_awesome_outlined, color: c.brand, size: 18),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  review ? '$title  ·  ${scope.localizedLabel(l)}' : title,
                  style: OnCueTextStyles.cardTitle(c),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                onPressed: _busy && _start == null ? null : _close,
                tooltip: l.commonClose,
                icon: const Icon(Icons.close, size: 18),
              ),
            ],
          ),
        ),
        if (_busy || _run?.status == 'RUNNING')
          const LinearProgressIndicator(minHeight: 2)
        else
          const Divider(height: 1),
        if (_stage != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Text(_stage!, style: OnCueTextStyles.bodyMuted(c)),
          ),
        Expanded(
          child: AbsorbPointer(
            absorbing: _busy,
            child: review
                ? ReviewPanel(
                    selection: s,
                    names: names,
                    limits: limits,
                    changed: () => setState(() {}),
                  )
                : _run != null
                ? Center(child: Text(l.ingestWorking))
                : ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          importChoice(
                            l.qcTargetWorkspace,
                            _scope,
                            {
                              for (final v in widget.scopes)
                                v.scopeId: v.localizedLabel(l),
                            },
                            (v) => setState(() {
                              _scope = v;
                              _recipient = null;
                              _clearRecipientIfPersonal();
                            }),
                          ),
                          importChoice(l.ingestMode, _mode, {
                            'batch': l.ingestTitle,
                            'auto': l.ingestAuto,
                            'parse': l.ingestParse,
                            'plan': l.ingestPlan,
                          }, (v) => setState(() => _mode = v)),
                          importChoice(
                            l.ingestSpeaker,
                            _perspective,
                            {
                              'auto': l.ingestAuto,
                              'self_composer': l.ingestSelf,
                              'pasted_dm_to_me': l.ingestToMe,
                              if (!isPersonal)
                                'pasted_dm_from_me': l.ingestFromMe,
                              'group_chat': l.ingestGroup,
                            },
                            (v) => setState(() {
                              _perspective = v;
                              if (v != 'pasted_dm_from_me') {
                                _recipient = null;
                              }
                            }),
                          ),
                          if (!isPersonal && _perspective == 'pasted_dm_from_me')
                            importChoice(l.ingestRecipient, _recipient, {
                              for (final e in names.entries)
                                if (e.key != _user) e.key: e.value,
                            }, (v) => setState(() => _recipient = v)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        key: const ValueKey('ingest-input'),
                        controller: _input,
                        autofocus: true,
                        minLines: 9,
                        maxLines: 16,
                        readOnly: _busy,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          alignLabelWithHint: true,
                          hintText: l.ingestHint,
                          counterText: '${cleanText.length} / $limit',
                          errorText: cleanText.length > limit
                              ? l.ingestTooLong
                              : null,
                        ),
                      ),
                      Wrap(
                        spacing: 12,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          OutlinedButton.icon(
                            onPressed: _busy ? null : () => _files(limits),
                            icon: const Icon(Icons.attach_file, size: 16),
                            label: Text(l.ingestUpload),
                          ),
                          Text(
                            'TXT · Markdown · VTT · LOG',
                            style: OnCueTextStyles.bodyMuted(c),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l.ingestPrivacy,
                        style: OnCueTextStyles.bodyMuted(c),
                      ),
                    ],
                  ),
          ),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(_error!, style: TextStyle(color: c.danger)),
          ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Wrap(
            alignment: WrapAlignment.end,
            spacing: 9,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (review)
                Text(
                  '${l.ingestTasks} ${s.tasksSelected.length}/${s.tasks.length}  ·  ${l.ingestFacts} ${s.factsSelected.length}/${s.facts.length}',
                  style: OnCueTextStyles.bodyMuted(c),
                ),
              TextButton(
                onPressed: _busy && _start == null ? null : _close,
                child: Text(l.commonCancel),
              ),
              if (_checkStatus)
                FilledButton(
                  onPressed: _busy ? null : _refresh,
                  child: Text(l.ingestCheck),
                )
              else if (review)
                FilledButton(
                  key: const ValueKey('ingest-commit'),
                  onPressed: !_busy && s.valid(limits) ? _approve : null,
                  child: Text(l.ingestCommit),
                )
              else if (_run == null)
                FilledButton(
                  key: const ValueKey('ingest-generate'),
                  onPressed: !_busy && valid ? () => _submit(limit) : null,
                  child: Text(_busy ? l.commonLoading : l.ingestGenerate),
                ),
            ],
          ),
        ),
      ],
    );
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: MediaQuery.sizeOf(context).width < 640
          ? Dialog.fullscreen(child: SafeArea(child: panel))
          : Dialog(
              insetPadding: const EdgeInsets.all(24),
              clipBehavior: Clip.antiAlias,
              child: SizedBox(
                width: review ? 1020 : 800,
                height: review ? 760 : 540,
                child: panel,
              ),
            ),
    );
  }
}
