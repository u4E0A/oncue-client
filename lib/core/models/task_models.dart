import 'package:freezed_annotation/freezed_annotation.dart';

import 'fact_models.dart';

part 'task_models.freezed.dart';
part 'task_models.g.dart';

enum TaskState {
  @JsonValue('PENDING_CONFIRM')
  pendingConfirm,
  @JsonValue('WAITING')
  waiting,
  @JsonValue('READY')
  ready,
  @JsonValue('CONFLICT')
  conflict,
  @JsonValue('DONE')
  done,
  @JsonValue('CANCELLED_NOTICE')
  cancelledNotice,
}

enum TaskAction {
  accept('accept'),
  decline('decline'),
  requestReschedule('request_reschedule'),
  complete('complete'),
  undoComplete('undo_complete'),
  handoff('handoff'),
  completeAndRelay('complete_and_relay'),
  toggleRigidity('toggle_rigidity'),
  cancel('cancel'),
  ackCancel('ack_cancel'),
  fillSlot('fill_slot'),
  requestSlotFill('request_slot_fill');

  const TaskAction(this.apiValue);
  final String apiValue;
}

enum Rigidity {
  @JsonValue('HARD_LOCK')
  hardLock,
  @JsonValue('NEGOTIABLE')
  negotiable,
}

enum TimeMode {
  @JsonValue('EXACT')
  exact,
  @JsonValue('FLEXIBLE')
  flexible,
  @JsonValue('TBD')
  tbd,
}

enum TaskNegotiationKind {
  @JsonValue('counter_proposal')
  counterProposal,
  @JsonValue('direct_decline')
  directDecline,
}

enum TaskNegotiationStatus {
  @JsonValue('OPEN')
  open,
  @JsonValue('ACCEPTED')
  accepted,
  @JsonValue('COUNTERED')
  countered,
  @JsonValue('REJECTED')
  rejected,
  @JsonValue('WITHDRAWN')
  withdrawn,
}

enum TaskNegotiationStance {
  @JsonValue('COUNTER_TERMS')
  counterTerms('COUNTER_TERMS'),
  @JsonValue('PROPOSE_CHANGES')
  proposeChanges('PROPOSE_CHANGES'),
  @JsonValue('REQUEST_REASSIGN')
  requestReassign('REQUEST_REASSIGN'),
  @JsonValue('SUGGEST_CANCEL')
  suggestCancel('SUGGEST_CANCEL'),
  @JsonValue('DIRECT_DECLINE')
  directDecline('DIRECT_DECLINE');

  const TaskNegotiationStance(this.apiValue);
  final String apiValue;
}

enum TaskNegotiationLeaderDecision {
  accept('accept'),
  counter('counter'),
  reject('reject'),
  reassign('reassign'),
  releaseUnassigned('release_unassigned'),
  cancelTask('cancel_task');

  const TaskNegotiationLeaderDecision(this.apiValue);
  final String apiValue;
}

@freezed
abstract class TaskPermissions with _$TaskPermissions {
  const factory TaskPermissions({
    @JsonKey(name: 'can_direct_decline') @Default(true) bool canDirectDecline,
    @JsonKey(name: 'decline_block_reason') String? declineBlockReason,
    @JsonKey(name: 'can_negotiate') @Default(false) bool canNegotiate,
    @JsonKey(name: 'negotiate_block_reason') String? negotiateBlockReason,
    @JsonKey(name: 'can_cancel') @Default(true) bool canCancel,
    @JsonKey(name: 'cancel_block_reason') String? cancelBlockReason,
    @JsonKey(name: 'can_assign_others') @Default(true) bool canAssignOthers,
    @JsonKey(name: 'assign_block_reason') String? assignBlockReason,
  }) = _TaskPermissions;

  factory TaskPermissions.fromJson(Map<String, dynamic> json) =>
      _$TaskPermissionsFromJson(json);
}

@freezed
abstract class LinkedFactSnapshot with _$LinkedFactSnapshot {
  const factory LinkedFactSnapshot({
    @JsonKey(name: 'fact_id') required String factId,
    required String label,
    required String definition,
    required String value,
    @Default(1) int version,
    @JsonKey(name: 'semantic_version') @Default(1) int semanticVersion,
    @JsonKey(name: 'recently_updated') @Default(false) bool recentlyUpdated,
    @JsonKey(name: 'semantic_change_pending')
    @Default(false)
    bool semanticChangePending,
  }) = _LinkedFactSnapshot;

  factory LinkedFactSnapshot.fromJson(Map<String, dynamic> json) =>
      _$LinkedFactSnapshotFromJson(json);
}

@freezed
abstract class MissingSlot with _$MissingSlot {
  const factory MissingSlot({
    @JsonKey(name: 'slot_id') required String slotId,
    required String label,
    @Default(false) bool requested,
    @JsonKey(name: 'requested_at') DateTime? requestedAt,
  }) = _MissingSlot;

  factory MissingSlot.fromJson(Map<String, dynamic> json) =>
      _$MissingSlotFromJson(json);
}

@freezed
abstract class SubstantiveDiff with _$SubstantiveDiff {
  const factory SubstantiveDiff({
    @JsonKey(name: 'field_name') required String fieldName,
    Object? before,
    Object? after,
  }) = _SubstantiveDiff;

  factory SubstantiveDiff.fromJson(Map<String, dynamic> json) =>
      _$SubstantiveDiffFromJson(json);
}

@freezed
abstract class SourceSpan with _$SourceSpan {
  const factory SourceSpan({
    @JsonKey(name: 'span_id') required String spanId,
    @JsonKey(name: 'start_char') required int startChar,
    @JsonKey(name: 'end_char') required int endChar,
    required String excerpt,
    String? speaker,
  }) = _SourceSpan;

  factory SourceSpan.fromJson(Map<String, dynamic> json) =>
      _$SourceSpanFromJson(json);
}

@freezed
abstract class TaskCard with _$TaskCard {
  const factory TaskCard({
    @JsonKey(name: 'task_id') required String taskId,
    @JsonKey(name: 'scope_id') required String scopeId,
    @JsonKey(name: 'creator_id') required String creatorId,
    @JsonKey(name: 'assignee_id') required String assigneeId,
    @JsonKey(name: 'pending_handoff_to') String? pendingHandoffTo,
    required TaskState state,
    required String title,
    @Default(<String>[]) List<String> checklist,
    String? deliverable,
    @JsonKey(name: 'due_at') DateTime? dueAt,
    @JsonKey(name: 'duration_minutes') @Default(60) int durationMinutes,
    @JsonKey(name: 'time_mode') @Default(TimeMode.tbd) TimeMode timeMode,
    @JsonKey(name: 'flex_window_end') DateTime? flexWindowEnd,
    @Default(Rigidity.negotiable) Rigidity rigidity,
    @JsonKey(name: 'depends_on') @Default(<String>[]) List<String> dependsOn,
    @JsonKey(name: 'fact_refs') @Default(<String>[]) List<String> factRefs,
    @JsonKey(name: 'fact_ack_versions')
    @Default(<String, int>{})
    Map<String, int> factAckVersions,
    @JsonKey(name: 'linked_facts')
    @Default(<LinkedFactSnapshot>[])
    List<LinkedFactSnapshot> linkedFacts,
    @JsonKey(name: 'missing_slots')
    @Default(<MissingSlot>[])
    List<MissingSlot> missingSlots,
    @JsonKey(name: 'locked_fields')
    @Default(<String>[])
    List<String> lockedFields,
    @JsonKey(name: 'pending_diff')
    @Default(<SubstantiveDiff>[])
    List<SubstantiveDiff> pendingDiff,
    @JsonKey(name: 'source_spans')
    @Default(<SourceSpan>[])
    List<SourceSpan> sourceSpans,
    @JsonKey(name: 'source_text') String? sourceText,
    @JsonKey(name: 'contract_bridge_id') String? contractBridgeId,
    @JsonKey(name: 'upstream_cancelled') @Default(false) bool upstreamCancelled,
    @JsonKey(name: 'external_refs')
    @Default(<String, String>{})
    Map<String, String> externalRefs,
    @Default(<String, Map<String, dynamic>>{})
    Map<String, Map<String, dynamic>> extensions,
    TaskPermissions? permissions,
    @Default(1) int version,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  }) = _TaskCard;

  factory TaskCard.fromJson(Map<String, dynamic> json) =>
      _$TaskCardFromJson(json);
}

@freezed
abstract class TaskAttachmentItem with _$TaskAttachmentItem {
  const factory TaskAttachmentItem({
    @JsonKey(name: 'attachment_id') required String attachmentId,
    @JsonKey(name: 'task_id') required String taskId,
    @JsonKey(name: 'scope_id') required String scopeId,
    @JsonKey(name: 'uploader_id') required String uploaderId,
    @JsonKey(name: 'resource_owner_type')
    @Default('user')
    String resourceOwnerType,
    @JsonKey(name: 'resource_owner_id') @Default('') String resourceOwnerId,
    required String filename,
    @JsonKey(name: 'content_type') required String contentType,
    @JsonKey(name: 'size_bytes') required int sizeBytes,
    required String sha256,
    @JsonKey(name: 'storage_backend') @Default('local') String storageBackend,
    @JsonKey(name: 'download_url') required String downloadUrl,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  }) = _TaskAttachmentItem;

  factory TaskAttachmentItem.fromJson(Map<String, dynamic> json) =>
      _$TaskAttachmentItemFromJson(json);
}

@freezed
abstract class TaskAuditItem with _$TaskAuditItem {
  const factory TaskAuditItem({
    @JsonKey(name: 'audit_id') required String auditId,
    @JsonKey(name: 'task_id') String? taskId,
    @JsonKey(name: 'actor_id') String? actorId,
    required String action,
    @Default(<String, dynamic>{}) Map<String, dynamic> diff,
    @JsonKey(name: 'created_at') required DateTime createdAt,
  }) = _TaskAuditItem;

  factory TaskAuditItem.fromJson(Map<String, dynamic> json) =>
      _$TaskAuditItemFromJson(json);
}

@freezed
abstract class RadarBlock with _$RadarBlock {
  const factory RadarBlock({
    @JsonKey(name: 'start_at') required DateTime startAt,
    @JsonKey(name: 'end_at') required DateTime endAt,
    required Rigidity rigidity,
  }) = _RadarBlock;

  factory RadarBlock.fromJson(Map<String, dynamic> json) =>
      _$RadarBlockFromJson(json);
}

@freezed
abstract class RadarSlot with _$RadarSlot {
  const factory RadarSlot({
    @JsonKey(name: 'start_at') required DateTime startAt,
    @JsonKey(name: 'end_at') required DateTime endAt,
  }) = _RadarSlot;

  factory RadarSlot.fromJson(Map<String, dynamic> json) =>
      _$RadarSlotFromJson(json);
}

@freezed
abstract class RadarSnapshot with _$RadarSnapshot {
  const factory RadarSnapshot({
    @JsonKey(name: 'user_id') required String userId,
    @JsonKey(name: 'active_task_count') @Default(0) int activeTaskCount,
    @Default(<RadarBlock>[]) List<RadarBlock> blocks,
    @JsonKey(name: 'suggested_slots')
    @Default(<RadarSlot>[])
    List<RadarSlot> suggestedSlots,
  }) = _RadarSnapshot;

  factory RadarSnapshot.fromJson(Map<String, dynamic> json) =>
      _$RadarSnapshotFromJson(json);
}

@freezed
abstract class DownstreamImpact with _$DownstreamImpact {
  const factory DownstreamImpact({
    @JsonKey(name: 'task_id') required String taskId,
    required String title,
    @JsonKey(name: 'assignee_id') required String assigneeId,
    @JsonKey(name: 'original_due_at') DateTime? originalDueAt,
    @JsonKey(name: 'projected_due_at') DateTime? projectedDueAt,
    @JsonKey(name: 'slack_minutes') int? slackMinutes,
    @JsonKey(name: 'requires_shift') @Default(false) bool requiresShift,
  }) = _DownstreamImpact;

  factory DownstreamImpact.fromJson(Map<String, dynamic> json) =>
      _$DownstreamImpactFromJson(json);
}

@freezed
abstract class RippleImpact with _$RippleImpact {
  const factory RippleImpact({
    @JsonKey(name: 'task_id') required String taskId,
    @JsonKey(name: 'proposed_due_at') required DateTime proposedDueAt,
    @JsonKey(name: 'proposed_duration_minutes')
    required int proposedDurationMinutes,
    @JsonKey(name: 'has_hard_conflict') @Default(false) bool hasHardConflict,
    @JsonKey(name: 'has_negotiable_conflict')
    @Default(false)
    bool hasNegotiableConflict,
    @JsonKey(name: 'causes_cascade') @Default(false) bool causesCascade,
    @JsonKey(name: 'conflicting_blocks')
    @Default(<RadarBlock>[])
    List<RadarBlock> conflictingBlocks,
    @JsonKey(name: 'downstream_impacts')
    @Default(<DownstreamImpact>[])
    List<DownstreamImpact> downstreamImpacts,
  }) = _RippleImpact;

  factory RippleImpact.fromJson(Map<String, dynamic> json) =>
      _$RippleImpactFromJson(json);
}

@freezed
abstract class TaskNegotiationImpactSummary
    with _$TaskNegotiationImpactSummary {
  const factory TaskNegotiationImpactSummary({
    @JsonKey(name: 'has_hard_conflict') @Default(false) bool hasHardConflict,
    @JsonKey(name: 'has_negotiable_conflict')
    @Default(false)
    bool hasNegotiableConflict,
    @JsonKey(name: 'causes_cascade') @Default(false) bool causesCascade,
    @JsonKey(name: 'downstream_shift_count')
    @Default(0)
    int downstreamShiftCount,
    @JsonKey(name: 'downstream_titles')
    @Default(<String>[])
    List<String> downstreamTitles,
  }) = _TaskNegotiationImpactSummary;

  factory TaskNegotiationImpactSummary.fromJson(Map<String, dynamic> json) =>
      _$TaskNegotiationImpactSummaryFromJson(json);
}

@freezed
abstract class TaskNegotiationProposedChanges
    with _$TaskNegotiationProposedChanges {
  const factory TaskNegotiationProposedChanges({
    @JsonKey(name: 'due_at') DateTime? dueAt,
    @JsonKey(name: 'duration_minutes') int? durationMinutes,
    @JsonKey(name: 'time_mode') TimeMode? timeMode,
    String? deliverable,
    List<String>? checklist,
    @JsonKey(name: 'suggested_assignee_id') String? suggestedAssigneeId,
  }) = _TaskNegotiationProposedChanges;

  factory TaskNegotiationProposedChanges.fromJson(Map<String, dynamic> json) =>
      _$TaskNegotiationProposedChangesFromJson(json);
}

@freezed
abstract class TaskNegotiationItem with _$TaskNegotiationItem {
  const factory TaskNegotiationItem({
    @JsonKey(name: 'negotiation_id') required String negotiationId,
    @JsonKey(name: 'task_id') required String taskId,
    @JsonKey(name: 'scope_id') required String scopeId,
    @JsonKey(name: 'initiator_id') required String initiatorId,
    @JsonKey(name: 'initiator_name') String? initiatorName,
    @JsonKey(name: 'recipient_id') required String recipientId,
    @JsonKey(name: 'recipient_name') String? recipientName,
    required TaskNegotiationKind kind,
    required TaskNegotiationStatus status,
    required TaskNegotiationStance stance,
    @JsonKey(name: 'raw_message') @Default('') String rawMessage,
    @JsonKey(name: 'summary_for_recipient')
    @Default('')
    String summaryForRecipient,
    @JsonKey(name: 'proposed_changes')
    @Default(TaskNegotiationProposedChanges())
    TaskNegotiationProposedChanges proposedChanges,
    @JsonKey(name: 'impact_summary')
    @Default(TaskNegotiationImpactSummary())
    TaskNegotiationImpactSummary impactSummary,
    @JsonKey(name: 'parse_source') @Default('manual') String parseSource,
    @JsonKey(name: 'leader_decision') String? leaderDecision,
    @JsonKey(name: 'leader_reply') String? leaderReply,
    @JsonKey(name: 'decided_by') String? decidedBy,
    @JsonKey(name: 'decided_at') DateTime? decidedAt,
    @JsonKey(name: 'task_title') String? taskTitle,
    @JsonKey(name: 'task_state') TaskState? taskState,
    @JsonKey(name: 'task_due_at') DateTime? taskDueAt,
    @JsonKey(name: 'task_duration_minutes') int? taskDurationMinutes,
    @JsonKey(name: 'task_time_mode') TimeMode? taskTimeMode,
    @JsonKey(name: 'task_deliverable') String? taskDeliverable,
    @JsonKey(name: 'task_checklist')
    @Default(<String>[])
    List<String> taskChecklist,
    @JsonKey(name: 'task_flex_window_end') DateTime? taskFlexWindowEnd,
    @JsonKey(name: 'suggested_assignee_name') String? suggestedAssigneeName,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  }) = _TaskNegotiationItem;

  factory TaskNegotiationItem.fromJson(Map<String, dynamic> json) =>
      _$TaskNegotiationItemFromJson(json);
}

@freezed
abstract class RebalanceItem with _$RebalanceItem {
  const factory RebalanceItem({
    @JsonKey(name: 'rebalance_id') required String rebalanceId,
    @JsonKey(name: 'viewer_role') required String viewerRole,
    @JsonKey(name: 'user_id') required String userId,
    @JsonKey(name: 'team_a_task_id') String? teamATaskId,
    @JsonKey(name: 'team_a_task_title') String? teamATaskTitle,
    @JsonKey(name: 'team_a_scope_id') String? teamAScopeId,
    @JsonKey(name: 'team_a_due_at') DateTime? teamADueAt,
    @JsonKey(name: 'team_b_scope_id') String? teamBScopeId,
    @JsonKey(name: 'team_b_title') String? teamBTitle,
    @JsonKey(name: 'team_b_checklist') List<String>? teamBChecklist,
    @JsonKey(name: 'team_b_start_at') DateTime? teamBStartAt,
    @JsonKey(name: 'team_b_duration_minutes') int? teamBDurationMinutes,
    @JsonKey(name: 'proposed_new_start_at') DateTime? proposedNewStartAt,
    @JsonKey(name: 'proposed_new_end_at') DateTime? proposedNewEndAt,
    @JsonKey(name: 'slack_summary') @Default('') String slackSummary,
    @JsonKey(name: 'sanitized_reason') String? sanitizedReason,
    required String status,
    @JsonKey(name: 'attempt_count') @Default(1) int attemptCount,
    @JsonKey(name: 'last_rejection_reason') String? lastRejectionReason,
    @Default(1) int version,
  }) = _RebalanceItem;

  factory RebalanceItem.fromJson(Map<String, dynamic> json) =>
      _$RebalanceItemFromJson(json);
}

@freezed
abstract class MyScheduleResponse with _$MyScheduleResponse {
  const factory MyScheduleResponse({
    @JsonKey(name: 'scheduled_tasks')
    @Default(<TaskCard>[])
    List<TaskCard> scheduledTasks,
    @JsonKey(name: 'flex_tasks')
    @Default(<TaskCard>[])
    List<TaskCard> flexTasks,
    @JsonKey(name: 'rebalance_requests')
    @Default(<RebalanceItem>[])
    List<RebalanceItem> rebalanceRequests,
  }) = _MyScheduleResponse;

  factory MyScheduleResponse.fromJson(Map<String, dynamic> json) =>
      _$MyScheduleResponseFromJson(json);
}

@freezed
abstract class MyInboxResponse with _$MyInboxResponse {
  const factory MyInboxResponse({
    @JsonKey(name: 'cancelled_notices')
    @Default(<TaskCard>[])
    List<TaskCard> cancelledNotices,
    @Default(<TaskCard>[]) List<TaskCard> conflicts,
    @JsonKey(name: 'pending_confirm')
    @Default(<TaskCard>[])
    List<TaskCard> pendingConfirm,
    @JsonKey(name: 'slot_requests')
    @Default(<TaskCard>[])
    List<TaskCard> slotRequests,
    @JsonKey(name: 'my_rebalances')
    @Default(<RebalanceItem>[])
    List<RebalanceItem> myRebalances,
    @JsonKey(name: 'team_a_approvals')
    @Default(<RebalanceItem>[])
    List<RebalanceItem> teamAApprovals,
    @JsonKey(name: 'task_negotiations')
    @Default(<TaskNegotiationItem>[])
    List<TaskNegotiationItem> taskNegotiations,
  }) = _MyInboxResponse;

  factory MyInboxResponse.fromJson(Map<String, dynamic> json) =>
      _$MyInboxResponseFromJson(json);
}

@freezed
abstract class TaskActionResponse with _$TaskActionResponse {
  const factory TaskActionResponse({
    required TaskCard task,
    @Default(<String, dynamic>{}) Map<String, dynamic> meta,
  }) = _TaskActionResponse;

  factory TaskActionResponse.fromJson(Map<String, dynamic> json) =>
      _$TaskActionResponseFromJson(json);
}

@freezed
abstract class NegotiationSuggestionItem with _$NegotiationSuggestionItem {
  const factory NegotiationSuggestionItem({
    @JsonKey(name: 'suggestion_id') required String suggestionId,
    @Default('deterministic') String source,
    required String label,
    @Default('') String description,
    required TaskNegotiationStance stance,
    @JsonKey(name: 'raw_message') @Default('') String rawMessage,
    @JsonKey(name: 'summary_for_recipient')
    @Default('')
    String summaryForRecipient,
    @JsonKey(name: 'proposed_changes')
    @Default(TaskNegotiationProposedChanges())
    TaskNegotiationProposedChanges proposedChanges,
    @JsonKey(name: 'impact_summary')
    TaskNegotiationImpactSummary? impactSummary,
    @JsonKey(name: 'suggested_assignee_name') String? suggestedAssigneeName,
  }) = _NegotiationSuggestionItem;

  factory NegotiationSuggestionItem.fromJson(Map<String, dynamic> json) =>
      _$NegotiationSuggestionItemFromJson(json);
}

@freezed
abstract class GlobalSearchMember with _$GlobalSearchMember {
  const factory GlobalSearchMember({
    @JsonKey(name: 'user_id') required String userId,
    String? username,
    @JsonKey(name: 'display_name') required String displayName,
    @JsonKey(name: 'scope_id') required String scopeId,
  }) = _GlobalSearchMember;

  factory GlobalSearchMember.fromJson(Map<String, dynamic> json) =>
      _$GlobalSearchMemberFromJson(json);
}

@freezed
abstract class GlobalSearchResponse with _$GlobalSearchResponse {
  const factory GlobalSearchResponse({
    @Default(<TaskCard>[]) List<TaskCard> tasks,
    @Default(<CanonicalFact>[]) List<CanonicalFact> facts,
    @Default(<GlobalSearchMember>[]) List<GlobalSearchMember> members,
  }) = _GlobalSearchResponse;

  factory GlobalSearchResponse.fromJson(Map<String, dynamic> json) =>
      _$GlobalSearchResponseFromJson(json);
}
