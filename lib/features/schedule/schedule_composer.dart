import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/api_problem_localizer.dart';
import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/task_rules.dart';
import '../../core/widgets/widgets.dart';
import '../auth/auth_controller.dart';
import '../ingest/ingest_dialog.dart';
import 'composer_commands.dart';
import 'schedule_focus.dart';

/// Responsive schedule composer matching the Web inline multi-line card on
/// desktop (all window widths) and tablet viewports (`>= 720dp`) while staying
/// compact on phones.
class ScheduleComposer extends ConsumerStatefulWidget {
  const ScheduleComposer({
    super.key,
    required this.scopes,
    required this.membersByScope,
    required this.scopeFilter,
    required this.onCreate,
  });

  final List<Scope> scopes;
  final Map<String, List<ScopeMember>> membersByScope;
  final String scopeFilter;
  final Future<bool?> Function(String title, String? scopeId) onCreate;

  @override
  ConsumerState<ScheduleComposer> createState() => _ScheduleComposerState();
}

class _ScheduleComposerState extends ConsumerState<ScheduleComposer> {
  final _title = TextEditingController();
  final _draftFocus = ComposerFocusNode();
  String? _draftScopeId;
  bool _acDismissed = false;
  int _acIndex = 0;
  bool _importingFiles = false;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _draftFocus.addListener(_onFocusChanged);
    _title.addListener(_onTextChanged);
  }

  void _onFocusChanged() {
    if (!mounted) return;
    if (_isFocused != _draftFocus.hasFocus) {
      setState(() => _isFocused = _draftFocus.hasFocus);
    }
  }

  void _onTextChanged() {
    if (!mounted) return;
    setState(() {
      _acDismissed = false;
      _acIndex = 0;
    });
  }

  @override
  void didUpdateWidget(ScheduleComposer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scopeFilter != widget.scopeFilter ||
        !widget.scopes.any((s) => s.scopeId == _draftScopeId)) {
      _draftScopeId = null;
    }
  }

  @override
  void dispose() {
    _draftFocus.removeListener(_onFocusChanged);
    _title.removeListener(_onTextChanged);
    _draftFocus.dispose();
    _title.dispose();
    super.dispose();
  }

  Scope? _resolveTargetScope() {
    if (widget.scopes.isEmpty) return null;
    if (_draftScopeId != null) {
      final manual = widget.scopes
          .where((s) => s.scopeId == _draftScopeId)
          .firstOrNull;
      if (manual != null) return manual;
    }
    if (widget.scopeFilter != 'ALL') {
      final filtered = widget.scopes
          .where((s) => s.scopeId == widget.scopeFilter)
          .firstOrNull;
      if (filtered != null) return filtered;
    }
    return widget.scopes
            .where((s) => s.effectiveTier == 'PERSONAL')
            .firstOrNull ??
        widget.scopes.first;
  }

  String? _resolvePersonalScopeId() => widget.scopes
      .where((s) => s.effectiveTier == 'PERSONAL')
      .firstOrNull
      ?.scopeId;

  List<ComposerAutocompleteItem> _currentAutocomplete(Scope? target) {
    if (_acDismissed || !mounted) return const <ComposerAutocompleteItem>[];
    final isComposing =
        _title.value.composing.isValid && !_title.value.composing.isCollapsed;
    final sel = _title.selection;
    final cursor = sel.isValid && sel.baseOffset >= 0
        ? sel.baseOffset
        : _title.text.length;
    final members = target != null
        ? (widget.membersByScope[target.scopeId] ?? const <ScopeMember>[])
        : const <ScopeMember>[];
    return computeComposerAutocomplete(
      text: _title.text,
      cursorOffset: cursor,
      scopeMembers: members,
      isPersonalScope: target?.effectiveTier == 'PERSONAL',
      isComposing: isComposing,
      l10n: context.l10n,
    );
  }

  void _applyAutocomplete(ComposerAutocompleteItem item) {
    final sel = _title.selection;
    final cursor = sel.isValid && sel.baseOffset >= 0
        ? sel.baseOffset
        : _title.text.length;
    final preferZh =
        Localizations.localeOf(context).languageCode.toLowerCase() == 'zh';
    final result = applyComposerAutocompleteItem(
      text: _title.text,
      cursorOffset: cursor,
      item: item,
      preferChinese: preferZh,
    );
    _title.value = TextEditingValue(
      text: result.text,
      selection: TextSelection.collapsed(offset: result.cursorOffset),
    );
    if (result.switchedToPersonal) {
      final personalId = _resolvePersonalScopeId();
      if (personalId != null) {
        _draftScopeId = personalId;
      }
    }
    setState(() {
      _acDismissed = false;
      _acIndex = 0;
    });
    _draftFocus.requestFocus();
  }

  void _selectSlashCommand(ComposerSlashCommand cmd) {
    final preferZh =
        Localizations.localeOf(context).languageCode.toLowerCase() == 'zh';
    final token = preferZh ? cmd.zh : cmd.en;
    final existing = parseLeadingSlashCommand(_title.text);
    final remainder = (existing != null ? existing.cleanText : _title.text)
        .trimLeft();
    final nextText = remainder.isEmpty ? '$token ' : '$token $remainder';
    _title.value = TextEditingValue(
      text: nextText,
      selection: TextSelection.collapsed(offset: nextText.length),
    );
    if (cmd.isPrivate) {
      final personalId = _resolvePersonalScopeId();
      if (personalId != null) {
        _draftScopeId = personalId;
      }
    }
    setState(() {
      _acDismissed = false;
      _acIndex = 0;
    });
    _draftFocus.requestFocus();
  }

  void _clearSlashCommand() {
    final existing = parseLeadingSlashCommand(_title.text);
    if (existing == null) return;
    final nextText = existing.cleanText;
    _title.value = TextEditingValue(
      text: nextText,
      selection: TextSelection.collapsed(offset: nextText.length),
    );
    setState(() {
      _acDismissed = false;
      _acIndex = 0;
    });
    _draftFocus.requestFocus();
  }

  List<PopupMenuEntry<ComposerSlashCommand>> _buildSlashMenuItems(
    BuildContext context,
  ) {
    final c = context.oncueColors;
    final l10n = context.l10n;
    final preferZh =
        Localizations.localeOf(context).languageCode.toLowerCase() == 'zh';
    return [
      for (final cmd in kComposerSlashCommands)
        PopupMenuItem<ComposerSlashCommand>(
          key: ValueKey('composer-slash-item-${cmd.id}'),
          value: cmd,
          child: Row(
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 60),
                child: Text(
                  preferZh ? cmd.zh : cmd.en,
                  style: OnCueTextStyles.monoNum(
                    TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: c.brand,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      cmd.label(l10n),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: OnCueTextStyles.emphasisWeight,
                        color: c.ink,
                      ),
                    ),
                    Text(
                      cmd.description(l10n),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11, color: c.inkMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
    ];
  }

  Future<void> _ingest(String? scopeId, {bool autoStart = false}) async {
    if (widget.scopes.isEmpty) return;
    final raw = _title.text.trim();
    final parsed = parseLeadingSlashCommand(raw);
    final resolvedScope = (parsed?.isPrivate ?? false)
        ? (_resolvePersonalScopeId() ?? scopeId)
        : scopeId;
    final shouldStart =
        autoStart && (parsed != null ? parsed.cleanText.trim().isNotEmpty : raw.isNotEmpty);
    final ok = await showIngestDialog(
      context,
      widget.scopes,
      resolvedScope,
      raw,
      autoStart: shouldStart,
    );
    if (mounted && ok == true) {
      _title.clear();
      setState(() => _draftScopeId = null);
    }
  }

  Future<void> _openQuickCreate(String? scopeId) async {
    final raw = _title.text.trim();
    final parsed = parseLeadingSlashCommand(raw);
    final title = parsed != null ? parsed.cleanText.trim() : raw;
    final resolvedScope = (parsed?.isPrivate ?? false)
        ? (_resolvePersonalScopeId() ?? scopeId)
        : scopeId;
    final created = await widget.onCreate(title, resolvedScope);
    if (mounted && created == true) {
      _title.clear();
      setState(() => _draftScopeId = null);
    }
  }

  Future<void> _importFiles() async {
    if (_importingFiles) return;
    final api = ref.read(apiClientProvider);
    final auth = ref.read(authControllerProvider);
    if (api == null || !auth.isAuthenticated || auth.isOfflineSession) return;
    final originUserId = auth.user?.userId;
    final limits = auth.capabilities?.limits ?? const InstanceLimits();
    setState(() => _importingFiles = true);
    try {
      final picked = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['md', 'markdown', 'txt', 'vtt', 'log'],
      );
      if (picked.isEmpty || !mounted) return;
      final loaded = <String>[];
      for (final file in picked) {
        if (!mounted ||
            ref.read(apiClientProvider) != api ||
            ref.read(authControllerProvider).user?.userId != originUserId) {
          return;
        }
        final length = await file.length();
        if (!mounted) return;
        if (length == null ||
            length <= 0 ||
            length > limits.maxParserUploadBytes) {
          showOnCueSnackBar(
            context,
            '${file.name} · ${context.l10n.ingestInvalidFile}',
          );
          continue;
        }
        final bytes = await file.readAsBytes();
        if (!mounted) return;
        final text = await api.parseDocument(file.name, bytes);
        if (!mounted) return;
        final cleaned = text.trim();
        if (cleaned.isNotEmpty) {
          loaded.add(cleaned);
        }
      }
      if (loaded.isNotEmpty && mounted) {
        final merged = [
          _title.text.trim(),
          ...loaded,
        ].where((s) => s.isNotEmpty).join('\n\n');
        _title.value = TextEditingValue(
          text: merged,
          selection: TextSelection.collapsed(offset: merged.length),
        );
        _draftFocus.requestFocus();
      }
    } on ApiProblemException catch (e) {
      if (mounted) {
        showOnCueSnackBar(context, localizeApiProblem(e, context.l10n));
      }
    } catch (_) {
      if (mounted) {
        showOnCueSnackBar(context, context.l10n.ingestInvalidFile);
      }
    } finally {
      if (mounted) setState(() => _importingFiles = false);
    }
  }

  KeyEventResult _handleKeyEvent(
    FocusNode node,
    KeyEvent event,
    Scope? target,
    List<ComposerAutocompleteItem> acItems,
  ) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final isComposing =
        _title.value.composing.isValid && !_title.value.composing.isCollapsed;
    if (isComposing) return KeyEventResult.ignored;

    final key = event.logicalKey;
    if (acItems.isNotEmpty) {
      if (key == LogicalKeyboardKey.arrowDown) {
        setState(() => _acIndex = (_acIndex + 1) % acItems.length);
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.arrowUp) {
        setState(
          () => _acIndex = (_acIndex - 1 + acItems.length) % acItems.length,
        );
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.escape) {
        setState(() => _acDismissed = true);
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.enter || key == LogicalKeyboardKey.tab) {
        final safeIdx = _acIndex.clamp(0, acItems.length - 1);
        _applyAutocomplete(acItems[safeIdx]);
        return KeyEventResult.handled;
      }
    }

    final isSubmitChord =
        key == LogicalKeyboardKey.enter &&
        (HardwareKeyboard.instance.isControlPressed ||
            HardwareKeyboard.instance.isMetaPressed);
    if (isSubmitChord) {
      _ingest(target?.scopeId, autoStart: true);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  Widget _buildAutocompleteList(
    BuildContext context,
    List<ComposerAutocompleteItem> items,
  ) {
    final c = context.oncueColors;
    final l10n = context.l10n;
    final preferZh =
        Localizations.localeOf(context).languageCode.toLowerCase() == 'zh';
    final isSlash = items.first is SlashAutocompleteItem;
    final safeIndex = _acIndex.clamp(0, items.length - 1);

    return Container(
      key: const ValueKey('composer-autocomplete'),
      margin: const EdgeInsets.only(top: 6),
      constraints: const BoxConstraints(maxHeight: 240),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.hair),
        boxShadow: const [
          BoxShadow(
            color: Color(0x140F172A),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(6),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isSlash ? l10n.composerAcCommands : l10n.composerAcMembers,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: c.inkFaint,
                  ),
                ),
                Text(
                  '↑↓ ↵ · Esc',
                  style: OnCueTextStyles.monoNum(
                    TextStyle(fontSize: 10, color: c.inkFaint),
                  ),
                ),
              ],
            ),
          ),
          for (var i = 0; i < items.length; i++)
            _buildAutocompleteTile(
              context,
              items[i],
              selected: i == safeIndex,
              preferZh: preferZh,
              onTap: () => _applyAutocomplete(items[i]),
            ),
        ],
      ),
    );
  }

  Widget _buildAutocompleteTile(
    BuildContext context,
    ComposerAutocompleteItem item, {
    required bool selected,
    required bool preferZh,
    required VoidCallback onTap,
  }) {
    final c = context.oncueColors;
    final l10n = context.l10n;
    return Material(
      color: selected ? c.brandSoft : Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          child: switch (item) {
            SlashAutocompleteItem(:final command) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: preferZh ? command.zh : command.en,
                        style: OnCueTextStyles.monoNum(
                          TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: c.brand,
                          ),
                        ),
                      ),
                      TextSpan(
                        text: ' · ${preferZh ? command.en : command.zh}',
                        style: TextStyle(fontSize: 12, color: c.inkMuted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  command.description(l10n),
                  style: TextStyle(fontSize: 11, color: c.inkMuted),
                ),
              ],
            ),
            MemberAutocompleteItem(:final member) => Row(
              children: [
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '@${member.displayName}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: selected ? c.brand : c.ink,
                          ),
                        ),
                        if (member.username != null &&
                            member.username!.isNotEmpty)
                          TextSpan(
                            text: '  @${member.username}',
                            style: OnCueTextStyles.monoNum(
                              TextStyle(fontSize: 10, color: c.inkMuted),
                            ),
                          ),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  member.status == MemberStatus.shadow
                      ? l10n.composerMemberShadow
                      : l10n.composerMemberActive,
                  style: TextStyle(fontSize: 11, color: c.inkMuted),
                ),
              ],
            ),
          },
        ),
      ),
    );
  }

  Widget _buildScopeButton(BuildContext context, Scope target, double height) {
    final c = context.oncueColors;
    final l10n = context.l10n;
    return PopupMenuButton<String>(
      key: const ValueKey('schedule-draft-scope'),
      tooltip: l10n.qcTargetWorkspace,
      initialValue: target.scopeId,
      onSelected: (value) => setState(() => _draftScopeId = value),
      itemBuilder: (_) => [
        for (final scope in widget.scopes)
          PopupMenuItem(
            value: scope.scopeId,
            child: Row(
              children: [
                Icon(
                  Icons.circle,
                  size: 8,
                  color: parseHexColor(scope.accentColor, fallback: c.brand),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    scope.localizedLabel(l10n),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
      ],
      child: Container(
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: c.surfaceSubtle,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: c.hair),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.circle,
              size: 8,
              color: parseHexColor(target.accentColor, fallback: c.brand),
            ),
            const SizedBox(width: 6),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 128),
              child: Text(
                target.localizedLabel(l10n),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: OnCueTextStyles.emphasisWeight,
                  color: c.ink,
                ),
              ),
            ),
            const SizedBox(width: 2),
            Icon(Icons.expand_more, size: 16, color: c.inkMuted),
          ],
        ),
      ),
    );
  }

  Widget _buildCardComposer(
    BuildContext context, {
    required Scope? target,
    required bool llmConfigured,
    required List<ComposerAutocompleteItem> acItems,
    required ParsedSlashCommand? activeSlash,
  }) {
    final c = context.oncueColors;
    final l10n = context.l10n;
    final desktop = OnCueTextStyles.isDesktop;
    final btnHeight = desktop ? 32.0 : 36.0;
    final hasText = _title.text.trim().isNotEmpty;

    final outlinedStyle = OutlinedButton.styleFrom(
      minimumSize: Size(0, btnHeight),
      fixedSize: Size.fromHeight(btnHeight),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      visualDensity: VisualDensity.standard,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      foregroundColor: c.inkSec,
      side: BorderSide(color: c.hair),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      textStyle: TextStyle(
        fontSize: 12,
        fontWeight: OnCueTextStyles.emphasisWeight,
      ),
    );

    final filledBrandStyle = FilledButton.styleFrom(
      minimumSize: Size(0, btnHeight),
      fixedSize: Size.fromHeight(btnHeight),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      visualDensity: VisualDensity.standard,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      textStyle: TextStyle(
        fontSize: 12,
        fontWeight: OnCueTextStyles.emphasisWeight,
      ),
    );

    final quickCreateBtn = llmConfigured
        ? OutlinedButton.icon(
            key: const ValueKey('quick-create-fab'),
            style: outlinedStyle,
            onPressed: () => _openQuickCreate(target?.scopeId),
            icon: const Icon(Icons.add_circle_outline, size: 14),
            label: Text(l10n.schedQuickCreate),
          )
        : FilledButton.icon(
            key: const ValueKey('quick-create-fab'),
            style: filledBrandStyle,
            onPressed: () => _openQuickCreate(target?.scopeId),
            icon: const Icon(Icons.add, size: 15),
            label: Text(l10n.schedQuickCreate),
          );

    final addAiBtn = llmConfigured
        ? FilledButton.icon(
            key: const ValueKey('ingest-open'),
            style: filledBrandStyle,
            onPressed: () => _ingest(target?.scopeId, autoStart: hasText),
            icon: const Icon(Icons.auto_awesome_outlined, size: 14),
            label: Text(l10n.composerSubmit),
          )
        : OutlinedButton.icon(
            key: const ValueKey('ingest-open'),
            style: outlinedStyle,
            onPressed: () => _ingest(target?.scopeId, autoStart: hasText),
            icon: const Icon(Icons.auto_awesome_outlined, size: 14),
            label: Text(l10n.composerSubmit),
          );

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AnimatedContainer(
            key: const ValueKey('schedule-composer-card'),
            duration: const Duration(milliseconds: 140),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: _isFocused ? c.brand : c.hair,
                width: 1,
              ),
              boxShadow: _isFocused
                  ? [
                      BoxShadow(
                        color: c.brand.withValues(alpha: 0.10),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ]
                  : const [
                      BoxShadow(
                        color: Color(0x0A0F172A),
                        blurRadius: 10,
                        offset: Offset(0, 2),
                      ),
                    ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Focus(
                    onKeyEvent: (node, event) =>
                        _handleKeyEvent(node, event, target, acItems),
                    child: TextField(
                      key: const ValueKey('schedule-draft-title'),
                      controller: _title,
                      focusNode: _draftFocus,
                      minLines: 2,
                      maxLines: 6,
                      keyboardType: TextInputType.multiline,
                      textInputAction: TextInputAction.newline,
                      style: TextStyle(
                        fontSize: 13.5,
                        height: 1.5,
                        color: c.ink,
                      ),
                      decoration: InputDecoration(
                        filled: false,
                        isCollapsed: true,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                        hintText: llmConfigured
                            ? l10n.composerPlaceholder
                            : l10n.composerPlaceholderNoAi,
                        hintStyle: TextStyle(fontSize: 13.5, color: c.inkFaint),
                      ),
                    ),
                  ),
                ),
                Divider(height: 1, color: c.hair),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final showHints = constraints.maxWidth >= 560;
                      return Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              if (target != null)
                                _buildScopeButton(context, target, btnHeight),
                              if (activeSlash != null)
                                Container(
                                  height: btnHeight - 8,
                                  padding: const EdgeInsets.fromLTRB(
                                    8,
                                    0,
                                    4,
                                    0,
                                  ),
                                  decoration: BoxDecoration(
                                    color: c.brandSoft,
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: c.brandBorder),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        activeSlash.command.label(l10n),
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500,
                                          color: c.brand,
                                        ),
                                      ),
                                      const SizedBox(width: 2),
                                      InkWell(
                                        key: const ValueKey(
                                          'composer-clear-slash',
                                        ),
                                        borderRadius: BorderRadius.circular(4),
                                        onTap: _clearSlashCommand,
                                        child: Padding(
                                          padding: const EdgeInsets.all(2),
                                          child: Icon(
                                            Icons.close,
                                            size: 13,
                                            color: c.brand,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              if (widget.scopes.isNotEmpty)
                                TextButton.icon(
                                  key: const ValueKey('composer-import-file'),
                                  style: TextButton.styleFrom(
                                    minimumSize: Size(0, btnHeight),
                                    fixedSize: Size.fromHeight(btnHeight),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                    visualDensity: VisualDensity.standard,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    foregroundColor: c.inkSec,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    textStyle: const TextStyle(fontSize: 12),
                                  ),
                                  onPressed: _importingFiles
                                      ? null
                                      : _importFiles,
                                  icon: _importingFiles
                                      ? const SizedBox(
                                          width: 13,
                                          height: 13,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 1.8,
                                          ),
                                        )
                                      : const Icon(Icons.attach_file, size: 15),
                                  label: Text(l10n.ingestUpload),
                                ),
                              if (desktop) ...[
                                if (showHints)
                                  Text(
                                    '/ ${l10n.composerHintSlash} · @ ${l10n.composerHintAt}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: c.inkFaint,
                                    ),
                                  ),
                              ] else ...[
                                PopupMenuButton<ComposerSlashCommand>(
                                  key: const ValueKey('composer-slash-menu'),
                                  tooltip: '/ ${l10n.composerHintSlash}',
                                  padding: EdgeInsets.zero,
                                  onSelected: _selectSlashCommand,
                                  itemBuilder: _buildSlashMenuItems,
                                  child: Container(
                                    height: btnHeight,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          '/ ${l10n.composerHintSlash}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: activeSlash != null
                                                ? c.brand
                                                : c.inkSec,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                if (showHints)
                                  Text(
                                    '@ ${l10n.composerHintAt}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: c.inkFaint,
                                    ),
                                  ),
                              ],
                            ],
                          ),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              if (hasText)
                                TextButton(
                                  key: const ValueKey('composer-clear'),
                                  style: TextButton.styleFrom(
                                    minimumSize: Size(0, btnHeight),
                                    fixedSize: Size.fromHeight(btnHeight),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                    visualDensity: VisualDensity.standard,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    foregroundColor: c.inkMuted,
                                    textStyle: const TextStyle(fontSize: 12),
                                  ),
                                  onPressed: () {
                                    _title.clear();
                                    _draftFocus.requestFocus();
                                  },
                                  child: Text(l10n.composerClear),
                                ),
                              quickCreateBtn,
                              if (widget.scopes.isNotEmpty) addAiBtn,
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          if (acItems.isNotEmpty) _buildAutocompleteList(context, acItems),
        ],
      ),
    );
  }

  Widget _buildPhoneComposer(
    BuildContext context, {
    required Scope? target,
    required List<ComposerAutocompleteItem> acItems,
    required ParsedSlashCommand? activeSlash,
  }) {
    final c = context.oncueColors;
    final l10n = context.l10n;
    const controlHeight = 48.0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: SizedBox(
                  height: controlHeight,
                  child: Focus(
                    onKeyEvent: (node, event) =>
                        _handleKeyEvent(node, event, target, acItems),
                    child: TextField(
                      key: const ValueKey('schedule-draft-title'),
                      controller: _title,
                      focusNode: _draftFocus,
                      textInputAction: TextInputAction.next,
                      textAlignVertical: TextAlignVertical.center,
                      onSubmitted: (text) =>
                          widget.scopes.isNotEmpty &&
                              parseLeadingSlashCommand(text) != null
                          ? _ingest(target?.scopeId, autoStart: true)
                          : _openQuickCreate(target?.scopeId),
                      decoration: InputDecoration(
                        hintText: l10n.schedDraftHint,
                        hintMaxLines: 1,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 0,
                        ),
                        prefixIconConstraints: const BoxConstraints(
                          minWidth: 44,
                          minHeight: controlHeight,
                        ),
                        prefixIcon: const Icon(
                          Icons.edit_calendar_outlined,
                          size: 18,
                        ),
                        suffixIconConstraints: const BoxConstraints(
                          minWidth: 36,
                          minHeight: controlHeight,
                        ),
                        suffixIcon: PopupMenuButton<ComposerSlashCommand>(
                          key: const ValueKey('composer-slash-menu'),
                          tooltip: '/ ${l10n.composerHintSlash}',
                          padding: EdgeInsets.zero,
                          onSelected: _selectSlashCommand,
                          itemBuilder: _buildSlashMenuItems,
                          child: SizedBox(
                            width: 36,
                            height: controlHeight,
                            child: Center(
                              child: Text(
                                '/',
                                style: OnCueTextStyles.monoNum(
                                  TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: activeSlash != null
                                        ? c.brand
                                        : c.inkMuted,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (widget.scopes.isNotEmpty) ...[
                IconButton(
                  style: IconButton.styleFrom(
                    minimumSize: const Size.square(controlHeight),
                    fixedSize: const Size.square(controlHeight),
                    padding: EdgeInsets.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  key: const ValueKey('ingest-open'),
                  onPressed: () => _ingest(target?.scopeId),
                  icon: const Icon(Icons.auto_awesome_outlined, size: 18),
                  tooltip: l10n.ingestTitle,
                ),
                const SizedBox(width: 6),
              ],
              IconButton.filled(
                style: IconButton.styleFrom(
                  minimumSize: const Size.square(controlHeight),
                  fixedSize: const Size.square(controlHeight),
                  padding: EdgeInsets.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                key: const ValueKey('quick-create-fab'),
                onPressed: () => _openQuickCreate(target?.scopeId),
                tooltip: l10n.schedQuickCreate,
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          if (acItems.isNotEmpty) _buildAutocompleteList(context, acItems),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final llmConfigured = ref.watch(
      authControllerProvider.select(
        (s) => s.capabilities?.llmConfigured == true,
      ),
    );
    final target = _resolveTargetScope();
    final acItems = _currentAutocomplete(target);
    final activeSlash = parseLeadingSlashCommand(_title.text);
    final useCard = OnCueTextStyles.isDesktopLayout(context);

    if (useCard) {
      return _buildCardComposer(
        context,
        target: target,
        llmConfigured: llmConfigured,
        acItems: acItems,
        activeSlash: activeSlash,
      );
    }
    return _buildPhoneComposer(
      context,
      target: target,
      acItems: acItems,
      activeSlash: activeSlash,
    );
  }
}
