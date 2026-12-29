import '../../core/models/models.dart';
import '../../l10n/generated/app_localizations.dart';

class ComposerSlashCommand {
  const ComposerSlashCommand({
    required this.id,
    required this.en,
    required this.zh,
    required this.mode,
    this.isPrivate = false,
  });

  final String id;
  final String en;
  final String zh;
  final String mode;
  final bool isPrivate;

  String label(AppLocalizations l10n) => switch (id) {
    'assign' => l10n.composerCmdAssignLabel,
    'private' => l10n.composerCmdPrivateLabel,
    'notes' => l10n.composerCmdNotesLabel,
    'plan' => l10n.composerCmdPlanLabel,
    _ => l10n.composerCmdBatchLabel,
  };

  String description(AppLocalizations l10n) => switch (id) {
    'assign' => l10n.composerCmdAssignDesc,
    'private' => l10n.composerCmdPrivateDesc,
    'notes' => l10n.composerCmdNotesDesc,
    'plan' => l10n.composerCmdPlanDesc,
    _ => l10n.composerCmdBatchDesc,
  };
}

const List<ComposerSlashCommand> kComposerSlashCommands =
    <ComposerSlashCommand>[
      ComposerSlashCommand(
        id: 'assign',
        en: '/assign',
        zh: '/安排',
        mode: 'auto',
      ),
      ComposerSlashCommand(
        id: 'private',
        en: '/private',
        zh: '/私事',
        mode: 'auto',
        isPrivate: true,
      ),
      ComposerSlashCommand(
        id: 'notes',
        en: '/notes',
        zh: '/纪要',
        mode: 'parse',
      ),
      ComposerSlashCommand(
        id: 'plan',
        en: '/plan',
        zh: '/规划',
        mode: 'plan',
      ),
      ComposerSlashCommand(
        id: 'batch',
        en: '/batch',
        zh: '/批量',
        mode: 'batch',
      ),
    ];

class ParsedSlashCommand {
  const ParsedSlashCommand({
    required this.command,
    required this.cleanText,
  });

  final ComposerSlashCommand command;
  final String cleanText;

  String get mode => command.mode;
  bool get isPrivate => command.isPrivate;
}

final RegExp _kLeadingSlashRe = RegExp(
  r'^/(assign|private|notes|plan|batch|安排|私事|纪要|规划|批量)(?=\s|$)\s*',
  caseSensitive: false,
);

final RegExp _kSlashQueryRe = RegExp(r'^/([^\s]*)$');
final RegExp _kAtQueryRe = RegExp(r'(?<![A-Za-z0-9._-])@([^\s@]*)$');

/// Parses a leading bilingual slash command (requiring whitespace or end-of-line
/// boundary so ordinary words beginning with the same characters do not match).
ParsedSlashCommand? parseLeadingSlashCommand(String raw) {
  final trimmed = raw.trimLeft();
  final match = _kLeadingSlashRe.firstMatch(trimmed);
  if (match == null) return null;
  final token = '/${match.group(1)!.toLowerCase()}';
  final cmd = kComposerSlashCommands.firstWhere(
    (c) => c.en == token || c.zh == token,
  );
  return ParsedSlashCommand(
    command: cmd,
    cleanText: trimmed.substring(match.end),
  );
}

sealed class ComposerAutocompleteItem {
  const ComposerAutocompleteItem();
}

class SlashAutocompleteItem extends ComposerAutocompleteItem {
  const SlashAutocompleteItem(this.command);
  final ComposerSlashCommand command;
}

class MemberAutocompleteItem extends ComposerAutocompleteItem {
  const MemberAutocompleteItem(this.member);
  final ScopeMember member;
}

List<ComposerAutocompleteItem> computeComposerAutocomplete({
  required String text,
  required int cursorOffset,
  required List<ScopeMember> scopeMembers,
  required bool isPersonalScope,
  required bool isComposing,
  required AppLocalizations l10n,
}) {
  if (isComposing) return const <ComposerAutocompleteItem>[];

  final slashMatch = _kSlashQueryRe.firstMatch(text);
  if (slashMatch != null) {
    final query = slashMatch.group(1)!.toLowerCase();
    return [
      for (final cmd in kComposerSlashCommands)
        if (cmd.en.substring(1).contains(query) ||
            cmd.zh.substring(1).contains(query) ||
            cmd.label(l10n).toLowerCase().contains(query))
          SlashAutocompleteItem(cmd),
    ];
  }

  if (isPersonalScope || scopeMembers.isEmpty) {
    return const <ComposerAutocompleteItem>[];
  }

  final clamped = cursorOffset < 0
      ? text.length
      : (cursorOffset > text.length ? text.length : cursorOffset);
  final beforeCursor = text.substring(0, clamped);
  final atMatch = _kAtQueryRe.firstMatch(beforeCursor);
  if (atMatch == null) return const <ComposerAutocompleteItem>[];

  final query = atMatch.group(1)!.toLowerCase();
  return [
    for (final m in scopeMembers)
      if (m.displayName.toLowerCase().contains(query) ||
          (m.username?.toLowerCase().contains(query) ?? false) ||
          m.uniqueAliases.any((a) => a.toLowerCase().contains(query)))
        MemberAutocompleteItem(m),
  ];
}

({String text, int cursorOffset, bool switchedToPersonal})
applyComposerAutocompleteItem({
  required String text,
  required int cursorOffset,
  required ComposerAutocompleteItem item,
  required bool preferChinese,
}) {
  switch (item) {
    case SlashAutocompleteItem(:final command):
      final token = '${preferChinese ? command.zh : command.en} ';
      return (
        text: token,
        cursorOffset: token.length,
        switchedToPersonal: command.isPrivate,
      );
    case MemberAutocompleteItem(:final member):
      final clamped = cursorOffset < 0
          ? text.length
          : (cursorOffset > text.length ? text.length : cursorOffset);
      final before = text.substring(0, clamped);
      final after = text.substring(clamped);
      final replaced = before.replaceFirst(_kAtQueryRe, '@${member.displayName} ');
      return (
        text: '$replaced$after',
        cursorOffset: replaced.length,
        switchedToPersonal: false,
      );
  }
}
