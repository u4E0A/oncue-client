// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TaskPermissions _$TaskPermissionsFromJson(Map<String, dynamic> json) =>
    _TaskPermissions(
      canDirectDecline: json['can_direct_decline'] as bool? ?? true,
      declineBlockReason: json['decline_block_reason'] as String?,
      canNegotiate: json['can_negotiate'] as bool? ?? false,
      negotiateBlockReason: json['negotiate_block_reason'] as String?,
      canCancel: json['can_cancel'] as bool? ?? true,
      cancelBlockReason: json['cancel_block_reason'] as String?,
      canAssignOthers: json['can_assign_others'] as bool? ?? true,
      assignBlockReason: json['assign_block_reason'] as String?,
    );

Map<String, dynamic> _$TaskPermissionsToJson(_TaskPermissions instance) =>
    <String, dynamic>{
      'can_direct_decline': instance.canDirectDecline,
      'decline_block_reason': instance.declineBlockReason,
      'can_negotiate': instance.canNegotiate,
      'negotiate_block_reason': instance.negotiateBlockReason,
      'can_cancel': instance.canCancel,
      'cancel_block_reason': instance.cancelBlockReason,
      'can_assign_others': instance.canAssignOthers,
      'assign_block_reason': instance.assignBlockReason,
    };

_LinkedFactSnapshot _$LinkedFactSnapshotFromJson(Map<String, dynamic> json) =>
    _LinkedFactSnapshot(
      factId: json['fact_id'] as String,
      label: json['label'] as String,
      definition: json['definition'] as String,
      value: json['value'] as String,
      version: (json['version'] as num?)?.toInt() ?? 1,
      semanticVersion: (json['semantic_version'] as num?)?.toInt() ?? 1,
      recentlyUpdated: json['recently_updated'] as bool? ?? false,
      semanticChangePending: json['semantic_change_pending'] as bool? ?? false,
    );

Map<String, dynamic> _$LinkedFactSnapshotToJson(_LinkedFactSnapshot instance) =>
    <String, dynamic>{
      'fact_id': instance.factId,
      'label': instance.label,
      'definition': instance.definition,
      'value': instance.value,
      'version': instance.version,
      'semantic_version': instance.semanticVersion,
      'recently_updated': instance.recentlyUpdated,
      'semantic_change_pending': instance.semanticChangePending,
    };

_MissingSlot _$MissingSlotFromJson(Map<String, dynamic> json) => _MissingSlot(
  slotId: json['slot_id'] as String,
  label: json['label'] as String,
  requested: json['requested'] as bool? ?? false,
  requestedAt: json['requested_at'] == null
      ? null
      : DateTime.parse(json['requested_at'] as String),
);

Map<String, dynamic> _$MissingSlotToJson(_MissingSlot instance) =>
    <String, dynamic>{
      'slot_id': instance.slotId,
      'label': instance.label,
      'requested': instance.requested,
      'requested_at': instance.requestedAt?.toIso8601String(),
    };

_SubstantiveDiff _$SubstantiveDiffFromJson(Map<String, dynamic> json) =>
    _SubstantiveDiff(
      fieldName: json['field_name'] as String,
      before: json['before'],
      after: json['after'],
    );

Map<String, dynamic> _$SubstantiveDiffToJson(_SubstantiveDiff instance) =>
    <String, dynamic>{
      'field_name': instance.fieldName,
      'before': instance.before,
      'after': instance.after,
    };

_SourceSpan _$SourceSpanFromJson(Map<String, dynamic> json) => _SourceSpan(
  spanId: json['span_id'] as String,
  startChar: (json['start_char'] as num).toInt(),
  endChar: (json['end_char'] as num).toInt(),
  excerpt: json['excerpt'] as String,
  speaker: json['speaker'] as String?,
);

Map<String, dynamic> _$SourceSpanToJson(_SourceSpan instance) =>
    <String, dynamic>{
      'span_id': instance.spanId,
      'start_char': instance.startChar,
      'end_char': instance.endChar,
      'excerpt': instance.excerpt,
      'speaker': instance.speaker,
    };

_TaskCard _$TaskCardFromJson(Map<String, dynamic> json) => _TaskCard(
  taskId: json['task_id'] as String,
  scopeId: json['scope_id'] as String,
  creatorId: json['creator_id'] as String,
  assigneeId: json['assignee_id'] as String,
  pendingHandoffTo: json['pending_handoff_to'] as String?,
  state: $enumDecode(_$TaskStateEnumMap, json['state']),
  title: json['title'] as String,
  checklist:
      (json['checklist'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  deliverable: json['deliverable'] as String?,
  dueAt: json['due_at'] == null
      ? null
      : DateTime.parse(json['due_at'] as String),
  durationMinutes: (json['duration_minutes'] as num?)?.toInt() ?? 60,
  timeMode:
      $enumDecodeNullable(_$TimeModeEnumMap, json['time_mode']) ?? TimeMode.tbd,
  flexWindowEnd: json['flex_window_end'] == null
      ? null
      : DateTime.parse(json['flex_window_end'] as String),
  rigidity:
      $enumDecodeNullable(_$RigidityEnumMap, json['rigidity']) ??
      Rigidity.negotiable,
  dependsOn:
      (json['depends_on'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  factRefs:
      (json['fact_refs'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  factAckVersions:
      (json['fact_ack_versions'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, (e as num).toInt()),
      ) ??
      const <String, int>{},
  linkedFacts:
      (json['linked_facts'] as List<dynamic>?)
          ?.map((e) => LinkedFactSnapshot.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <LinkedFactSnapshot>[],
  missingSlots:
      (json['missing_slots'] as List<dynamic>?)
          ?.map((e) => MissingSlot.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <MissingSlot>[],
  lockedFields:
      (json['locked_fields'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  pendingDiff:
      (json['pending_diff'] as List<dynamic>?)
          ?.map((e) => SubstantiveDiff.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <SubstantiveDiff>[],
  sourceSpans:
      (json['source_spans'] as List<dynamic>?)
          ?.map((e) => SourceSpan.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <SourceSpan>[],
  sourceText: json['source_text'] as String?,
  contractBridgeId: json['contract_bridge_id'] as String?,
  upstreamCancelled: json['upstream_cancelled'] as bool? ?? false,
  externalRefs:
      (json['external_refs'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as String),
      ) ??
      const <String, String>{},
  extensions:
      (json['extensions'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as Map<String, dynamic>),
      ) ??
      const <String, Map<String, dynamic>>{},
  permissions: json['permissions'] == null
      ? null
      : TaskPermissions.fromJson(json['permissions'] as Map<String, dynamic>),
  version: (json['version'] as num?)?.toInt() ?? 1,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$TaskCardToJson(_TaskCard instance) => <String, dynamic>{
  'task_id': instance.taskId,
  'scope_id': instance.scopeId,
  'creator_id': instance.creatorId,
  'assignee_id': instance.assigneeId,
  'pending_handoff_to': instance.pendingHandoffTo,
  'state': _$TaskStateEnumMap[instance.state]!,
  'title': instance.title,
  'checklist': instance.checklist,
  'deliverable': instance.deliverable,
  'due_at': instance.dueAt?.toIso8601String(),
  'duration_minutes': instance.durationMinutes,
  'time_mode': _$TimeModeEnumMap[instance.timeMode]!,
  'flex_window_end': instance.flexWindowEnd?.toIso8601String(),
  'rigidity': _$RigidityEnumMap[instance.rigidity]!,
  'depends_on': instance.dependsOn,
  'fact_refs': instance.factRefs,
  'fact_ack_versions': instance.factAckVersions,
  'linked_facts': instance.linkedFacts.map((e) => e.toJson()).toList(),
  'missing_slots': instance.missingSlots.map((e) => e.toJson()).toList(),
  'locked_fields': instance.lockedFields,
  'pending_diff': instance.pendingDiff.map((e) => e.toJson()).toList(),
  'source_spans': instance.sourceSpans.map((e) => e.toJson()).toList(),
  'source_text': instance.sourceText,
  'contract_bridge_id': instance.contractBridgeId,
  'upstream_cancelled': instance.upstreamCancelled,
  'external_refs': instance.externalRefs,
  'extensions': instance.extensions,
  'permissions': instance.permissions?.toJson(),
  'version': instance.version,
  'created_at': instance.createdAt?.toIso8601String(),
  'updated_at': instance.updatedAt?.toIso8601String(),
};

const _$TaskStateEnumMap = {
  TaskState.pendingConfirm: 'PENDING_CONFIRM',
  TaskState.waiting: 'WAITING',
  TaskState.ready: 'READY',
  TaskState.conflict: 'CONFLICT',
  TaskState.done: 'DONE',
  TaskState.cancelledNotice: 'CANCELLED_NOTICE',
};

const _$TimeModeEnumMap = {
  TimeMode.exact: 'EXACT',
  TimeMode.flexible: 'FLEXIBLE',
  TimeMode.tbd: 'TBD',
};

const _$RigidityEnumMap = {
  Rigidity.hardLock: 'HARD_LOCK',
  Rigidity.negotiable: 'NEGOTIABLE',
};

_TaskAttachmentItem _$TaskAttachmentItemFromJson(Map<String, dynamic> json) =>
    _TaskAttachmentItem(
      attachmentId: json['attachment_id'] as String,
      taskId: json['task_id'] as String,
      scopeId: json['scope_id'] as String,
      uploaderId: json['uploader_id'] as String,
      resourceOwnerType: json['resource_owner_type'] as String? ?? 'user',
      resourceOwnerId: json['resource_owner_id'] as String? ?? '',
      filename: json['filename'] as String,
      contentType: json['content_type'] as String,
      sizeBytes: (json['size_bytes'] as num).toInt(),
      sha256: json['sha256'] as String,
      storageBackend: json['storage_backend'] as String? ?? 'local',
      downloadUrl: json['download_url'] as String,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$TaskAttachmentItemToJson(_TaskAttachmentItem instance) =>
    <String, dynamic>{
      'attachment_id': instance.attachmentId,
      'task_id': instance.taskId,
      'scope_id': instance.scopeId,
      'uploader_id': instance.uploaderId,
      'resource_owner_type': instance.resourceOwnerType,
      'resource_owner_id': instance.resourceOwnerId,
      'filename': instance.filename,
      'content_type': instance.contentType,
      'size_bytes': instance.sizeBytes,
      'sha256': instance.sha256,
      'storage_backend': instance.storageBackend,
      'download_url': instance.downloadUrl,
      'created_at': instance.createdAt?.toIso8601String(),
    };

_TaskAuditItem _$TaskAuditItemFromJson(Map<String, dynamic> json) =>
    _TaskAuditItem(
      auditId: json['audit_id'] as String,
      taskId: json['task_id'] as String?,
      actorId: json['actor_id'] as String?,
      action: json['action'] as String,
      diff: json['diff'] as Map<String, dynamic>? ?? const <String, dynamic>{},
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$TaskAuditItemToJson(_TaskAuditItem instance) =>
    <String, dynamic>{
      'audit_id': instance.auditId,
      'task_id': instance.taskId,
      'actor_id': instance.actorId,
      'action': instance.action,
      'diff': instance.diff,
      'created_at': instance.createdAt.toIso8601String(),
    };

_RadarBlock _$RadarBlockFromJson(Map<String, dynamic> json) => _RadarBlock(
  startAt: DateTime.parse(json['start_at'] as String),
  endAt: DateTime.parse(json['end_at'] as String),
  rigidity: $enumDecode(_$RigidityEnumMap, json['rigidity']),
);

Map<String, dynamic> _$RadarBlockToJson(_RadarBlock instance) =>
    <String, dynamic>{
      'start_at': instance.startAt.toIso8601String(),
      'end_at': instance.endAt.toIso8601String(),
      'rigidity': _$RigidityEnumMap[instance.rigidity]!,
    };

_RadarSlot _$RadarSlotFromJson(Map<String, dynamic> json) => _RadarSlot(
  startAt: DateTime.parse(json['start_at'] as String),
  endAt: DateTime.parse(json['end_at'] as String),
);

Map<String, dynamic> _$RadarSlotToJson(_RadarSlot instance) =>
    <String, dynamic>{
      'start_at': instance.startAt.toIso8601String(),
      'end_at': instance.endAt.toIso8601String(),
    };

_RadarSnapshot _$RadarSnapshotFromJson(Map<String, dynamic> json) =>
    _RadarSnapshot(
      userId: json['user_id'] as String,
      activeTaskCount: (json['active_task_count'] as num?)?.toInt() ?? 0,
      blocks:
          (json['blocks'] as List<dynamic>?)
              ?.map((e) => RadarBlock.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <RadarBlock>[],
      suggestedSlots:
          (json['suggested_slots'] as List<dynamic>?)
              ?.map((e) => RadarSlot.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <RadarSlot>[],
    );

Map<String, dynamic> _$RadarSnapshotToJson(
  _RadarSnapshot instance,
) => <String, dynamic>{
  'user_id': instance.userId,
  'active_task_count': instance.activeTaskCount,
  'blocks': instance.blocks.map((e) => e.toJson()).toList(),
  'suggested_slots': instance.suggestedSlots.map((e) => e.toJson()).toList(),
};

_DownstreamImpact _$DownstreamImpactFromJson(Map<String, dynamic> json) =>
    _DownstreamImpact(
      taskId: json['task_id'] as String,
      title: json['title'] as String,
      assigneeId: json['assignee_id'] as String,
      originalDueAt: json['original_due_at'] == null
          ? null
          : DateTime.parse(json['original_due_at'] as String),
      projectedDueAt: json['projected_due_at'] == null
          ? null
          : DateTime.parse(json['projected_due_at'] as String),
      slackMinutes: (json['slack_minutes'] as num?)?.toInt(),
      requiresShift: json['requires_shift'] as bool? ?? false,
    );

Map<String, dynamic> _$DownstreamImpactToJson(_DownstreamImpact instance) =>
    <String, dynamic>{
      'task_id': instance.taskId,
      'title': instance.title,
      'assignee_id': instance.assigneeId,
      'original_due_at': instance.originalDueAt?.toIso8601String(),
      'projected_due_at': instance.projectedDueAt?.toIso8601String(),
      'slack_minutes': instance.slackMinutes,
      'requires_shift': instance.requiresShift,
    };

_RippleImpact _$RippleImpactFromJson(Map<String, dynamic> json) =>
    _RippleImpact(
      taskId: json['task_id'] as String,
      proposedDueAt: DateTime.parse(json['proposed_due_at'] as String),
      proposedDurationMinutes: (json['proposed_duration_minutes'] as num)
          .toInt(),
      hasHardConflict: json['has_hard_conflict'] as bool? ?? false,
      hasNegotiableConflict: json['has_negotiable_conflict'] as bool? ?? false,
      causesCascade: json['causes_cascade'] as bool? ?? false,
      conflictingBlocks:
          (json['conflicting_blocks'] as List<dynamic>?)
              ?.map((e) => RadarBlock.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <RadarBlock>[],
      downstreamImpacts:
          (json['downstream_impacts'] as List<dynamic>?)
              ?.map((e) => DownstreamImpact.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <DownstreamImpact>[],
    );

Map<String, dynamic> _$RippleImpactToJson(_RippleImpact instance) =>
    <String, dynamic>{
      'task_id': instance.taskId,
      'proposed_due_at': instance.proposedDueAt.toIso8601String(),
      'proposed_duration_minutes': instance.proposedDurationMinutes,
      'has_hard_conflict': instance.hasHardConflict,
      'has_negotiable_conflict': instance.hasNegotiableConflict,
      'causes_cascade': instance.causesCascade,
      'conflicting_blocks': instance.conflictingBlocks
          .map((e) => e.toJson())
          .toList(),
      'downstream_impacts': instance.downstreamImpacts
          .map((e) => e.toJson())
          .toList(),
    };

_TaskNegotiationImpactSummary _$TaskNegotiationImpactSummaryFromJson(
  Map<String, dynamic> json,
) => _TaskNegotiationImpactSummary(
  hasHardConflict: json['has_hard_conflict'] as bool? ?? false,
  hasNegotiableConflict: json['has_negotiable_conflict'] as bool? ?? false,
  causesCascade: json['causes_cascade'] as bool? ?? false,
  downstreamShiftCount: (json['downstream_shift_count'] as num?)?.toInt() ?? 0,
  downstreamTitles:
      (json['downstream_titles'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
);

Map<String, dynamic> _$TaskNegotiationImpactSummaryToJson(
  _TaskNegotiationImpactSummary instance,
) => <String, dynamic>{
  'has_hard_conflict': instance.hasHardConflict,
  'has_negotiable_conflict': instance.hasNegotiableConflict,
  'causes_cascade': instance.causesCascade,
  'downstream_shift_count': instance.downstreamShiftCount,
  'downstream_titles': instance.downstreamTitles,
};

_TaskNegotiationProposedChanges _$TaskNegotiationProposedChangesFromJson(
  Map<String, dynamic> json,
) => _TaskNegotiationProposedChanges(
  dueAt: json['due_at'] == null
      ? null
      : DateTime.parse(json['due_at'] as String),
  durationMinutes: (json['duration_minutes'] as num?)?.toInt(),
  timeMode: $enumDecodeNullable(_$TimeModeEnumMap, json['time_mode']),
  deliverable: json['deliverable'] as String?,
  checklist: (json['checklist'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  suggestedAssigneeId: json['suggested_assignee_id'] as String?,
);

Map<String, dynamic> _$TaskNegotiationProposedChangesToJson(
  _TaskNegotiationProposedChanges instance,
) => <String, dynamic>{
  'due_at': instance.dueAt?.toIso8601String(),
  'duration_minutes': instance.durationMinutes,
  'time_mode': _$TimeModeEnumMap[instance.timeMode],
  'deliverable': instance.deliverable,
  'checklist': instance.checklist,
  'suggested_assignee_id': instance.suggestedAssigneeId,
};

_TaskNegotiationItem _$TaskNegotiationItemFromJson(Map<String, dynamic> json) =>
    _TaskNegotiationItem(
      negotiationId: json['negotiation_id'] as String,
      taskId: json['task_id'] as String,
      scopeId: json['scope_id'] as String,
      initiatorId: json['initiator_id'] as String,
      initiatorName: json['initiator_name'] as String?,
      recipientId: json['recipient_id'] as String,
      recipientName: json['recipient_name'] as String?,
      kind: $enumDecode(_$TaskNegotiationKindEnumMap, json['kind']),
      status: $enumDecode(_$TaskNegotiationStatusEnumMap, json['status']),
      stance: $enumDecode(_$TaskNegotiationStanceEnumMap, json['stance']),
      rawMessage: json['raw_message'] as String? ?? '',
      summaryForRecipient: json['summary_for_recipient'] as String? ?? '',
      proposedChanges: json['proposed_changes'] == null
          ? const TaskNegotiationProposedChanges()
          : TaskNegotiationProposedChanges.fromJson(
              json['proposed_changes'] as Map<String, dynamic>,
            ),
      impactSummary: json['impact_summary'] == null
          ? const TaskNegotiationImpactSummary()
          : TaskNegotiationImpactSummary.fromJson(
              json['impact_summary'] as Map<String, dynamic>,
            ),
      parseSource: json['parse_source'] as String? ?? 'manual',
      leaderDecision: json['leader_decision'] as String?,
      leaderReply: json['leader_reply'] as String?,
      decidedBy: json['decided_by'] as String?,
      decidedAt: json['decided_at'] == null
          ? null
          : DateTime.parse(json['decided_at'] as String),
      taskTitle: json['task_title'] as String?,
      taskState: $enumDecodeNullable(_$TaskStateEnumMap, json['task_state']),
      taskDueAt: json['task_due_at'] == null
          ? null
          : DateTime.parse(json['task_due_at'] as String),
      taskDurationMinutes: (json['task_duration_minutes'] as num?)?.toInt(),
      taskTimeMode: $enumDecodeNullable(
        _$TimeModeEnumMap,
        json['task_time_mode'],
      ),
      taskDeliverable: json['task_deliverable'] as String?,
      taskChecklist:
          (json['task_checklist'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      taskFlexWindowEnd: json['task_flex_window_end'] == null
          ? null
          : DateTime.parse(json['task_flex_window_end'] as String),
      suggestedAssigneeName: json['suggested_assignee_name'] as String?,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$TaskNegotiationItemToJson(
  _TaskNegotiationItem instance,
) => <String, dynamic>{
  'negotiation_id': instance.negotiationId,
  'task_id': instance.taskId,
  'scope_id': instance.scopeId,
  'initiator_id': instance.initiatorId,
  'initiator_name': instance.initiatorName,
  'recipient_id': instance.recipientId,
  'recipient_name': instance.recipientName,
  'kind': _$TaskNegotiationKindEnumMap[instance.kind]!,
  'status': _$TaskNegotiationStatusEnumMap[instance.status]!,
  'stance': _$TaskNegotiationStanceEnumMap[instance.stance]!,
  'raw_message': instance.rawMessage,
  'summary_for_recipient': instance.summaryForRecipient,
  'proposed_changes': instance.proposedChanges.toJson(),
  'impact_summary': instance.impactSummary.toJson(),
  'parse_source': instance.parseSource,
  'leader_decision': instance.leaderDecision,
  'leader_reply': instance.leaderReply,
  'decided_by': instance.decidedBy,
  'decided_at': instance.decidedAt?.toIso8601String(),
  'task_title': instance.taskTitle,
  'task_state': _$TaskStateEnumMap[instance.taskState],
  'task_due_at': instance.taskDueAt?.toIso8601String(),
  'task_duration_minutes': instance.taskDurationMinutes,
  'task_time_mode': _$TimeModeEnumMap[instance.taskTimeMode],
  'task_deliverable': instance.taskDeliverable,
  'task_checklist': instance.taskChecklist,
  'task_flex_window_end': instance.taskFlexWindowEnd?.toIso8601String(),
  'suggested_assignee_name': instance.suggestedAssigneeName,
  'created_at': instance.createdAt?.toIso8601String(),
  'updated_at': instance.updatedAt?.toIso8601String(),
};

const _$TaskNegotiationKindEnumMap = {
  TaskNegotiationKind.counterProposal: 'counter_proposal',
  TaskNegotiationKind.directDecline: 'direct_decline',
};

const _$TaskNegotiationStatusEnumMap = {
  TaskNegotiationStatus.open: 'OPEN',
  TaskNegotiationStatus.accepted: 'ACCEPTED',
  TaskNegotiationStatus.countered: 'COUNTERED',
  TaskNegotiationStatus.rejected: 'REJECTED',
  TaskNegotiationStatus.withdrawn: 'WITHDRAWN',
};

const _$TaskNegotiationStanceEnumMap = {
  TaskNegotiationStance.counterTerms: 'COUNTER_TERMS',
  TaskNegotiationStance.proposeChanges: 'PROPOSE_CHANGES',
  TaskNegotiationStance.requestReassign: 'REQUEST_REASSIGN',
  TaskNegotiationStance.suggestCancel: 'SUGGEST_CANCEL',
  TaskNegotiationStance.directDecline: 'DIRECT_DECLINE',
};

_RebalanceItem _$RebalanceItemFromJson(Map<String, dynamic> json) =>
    _RebalanceItem(
      rebalanceId: json['rebalance_id'] as String,
      viewerRole: json['viewer_role'] as String,
      userId: json['user_id'] as String,
      teamATaskId: json['team_a_task_id'] as String?,
      teamATaskTitle: json['team_a_task_title'] as String?,
      teamAScopeId: json['team_a_scope_id'] as String?,
      teamADueAt: json['team_a_due_at'] == null
          ? null
          : DateTime.parse(json['team_a_due_at'] as String),
      teamBScopeId: json['team_b_scope_id'] as String?,
      teamBTitle: json['team_b_title'] as String?,
      teamBChecklist: (json['team_b_checklist'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      teamBStartAt: json['team_b_start_at'] == null
          ? null
          : DateTime.parse(json['team_b_start_at'] as String),
      teamBDurationMinutes: (json['team_b_duration_minutes'] as num?)?.toInt(),
      proposedNewStartAt: json['proposed_new_start_at'] == null
          ? null
          : DateTime.parse(json['proposed_new_start_at'] as String),
      proposedNewEndAt: json['proposed_new_end_at'] == null
          ? null
          : DateTime.parse(json['proposed_new_end_at'] as String),
      slackSummary: json['slack_summary'] as String? ?? '',
      sanitizedReason: json['sanitized_reason'] as String?,
      status: json['status'] as String,
      attemptCount: (json['attempt_count'] as num?)?.toInt() ?? 1,
      lastRejectionReason: json['last_rejection_reason'] as String?,
      version: (json['version'] as num?)?.toInt() ?? 1,
    );

Map<String, dynamic> _$RebalanceItemToJson(_RebalanceItem instance) =>
    <String, dynamic>{
      'rebalance_id': instance.rebalanceId,
      'viewer_role': instance.viewerRole,
      'user_id': instance.userId,
      'team_a_task_id': instance.teamATaskId,
      'team_a_task_title': instance.teamATaskTitle,
      'team_a_scope_id': instance.teamAScopeId,
      'team_a_due_at': instance.teamADueAt?.toIso8601String(),
      'team_b_scope_id': instance.teamBScopeId,
      'team_b_title': instance.teamBTitle,
      'team_b_checklist': instance.teamBChecklist,
      'team_b_start_at': instance.teamBStartAt?.toIso8601String(),
      'team_b_duration_minutes': instance.teamBDurationMinutes,
      'proposed_new_start_at': instance.proposedNewStartAt?.toIso8601String(),
      'proposed_new_end_at': instance.proposedNewEndAt?.toIso8601String(),
      'slack_summary': instance.slackSummary,
      'sanitized_reason': instance.sanitizedReason,
      'status': instance.status,
      'attempt_count': instance.attemptCount,
      'last_rejection_reason': instance.lastRejectionReason,
      'version': instance.version,
    };

_MyScheduleResponse _$MyScheduleResponseFromJson(Map<String, dynamic> json) =>
    _MyScheduleResponse(
      scheduledTasks:
          (json['scheduled_tasks'] as List<dynamic>?)
              ?.map((e) => TaskCard.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <TaskCard>[],
      flexTasks:
          (json['flex_tasks'] as List<dynamic>?)
              ?.map((e) => TaskCard.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <TaskCard>[],
      rebalanceRequests:
          (json['rebalance_requests'] as List<dynamic>?)
              ?.map((e) => RebalanceItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <RebalanceItem>[],
    );

Map<String, dynamic> _$MyScheduleResponseToJson(
  _MyScheduleResponse instance,
) => <String, dynamic>{
  'scheduled_tasks': instance.scheduledTasks.map((e) => e.toJson()).toList(),
  'flex_tasks': instance.flexTasks.map((e) => e.toJson()).toList(),
  'rebalance_requests': instance.rebalanceRequests
      .map((e) => e.toJson())
      .toList(),
};

_MyInboxResponse _$MyInboxResponseFromJson(Map<String, dynamic> json) =>
    _MyInboxResponse(
      cancelledNotices:
          (json['cancelled_notices'] as List<dynamic>?)
              ?.map((e) => TaskCard.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <TaskCard>[],
      conflicts:
          (json['conflicts'] as List<dynamic>?)
              ?.map((e) => TaskCard.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <TaskCard>[],
      pendingConfirm:
          (json['pending_confirm'] as List<dynamic>?)
              ?.map((e) => TaskCard.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <TaskCard>[],
      slotRequests:
          (json['slot_requests'] as List<dynamic>?)
              ?.map((e) => TaskCard.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <TaskCard>[],
      myRebalances:
          (json['my_rebalances'] as List<dynamic>?)
              ?.map((e) => RebalanceItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <RebalanceItem>[],
      teamAApprovals:
          (json['team_a_approvals'] as List<dynamic>?)
              ?.map((e) => RebalanceItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <RebalanceItem>[],
      taskNegotiations:
          (json['task_negotiations'] as List<dynamic>?)
              ?.map(
                (e) => TaskNegotiationItem.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const <TaskNegotiationItem>[],
    );

Map<String, dynamic> _$MyInboxResponseToJson(
  _MyInboxResponse instance,
) => <String, dynamic>{
  'cancelled_notices': instance.cancelledNotices
      .map((e) => e.toJson())
      .toList(),
  'conflicts': instance.conflicts.map((e) => e.toJson()).toList(),
  'pending_confirm': instance.pendingConfirm.map((e) => e.toJson()).toList(),
  'slot_requests': instance.slotRequests.map((e) => e.toJson()).toList(),
  'my_rebalances': instance.myRebalances.map((e) => e.toJson()).toList(),
  'team_a_approvals': instance.teamAApprovals.map((e) => e.toJson()).toList(),
  'task_negotiations': instance.taskNegotiations
      .map((e) => e.toJson())
      .toList(),
};

_TaskActionResponse _$TaskActionResponseFromJson(Map<String, dynamic> json) =>
    _TaskActionResponse(
      task: TaskCard.fromJson(json['task'] as Map<String, dynamic>),
      meta: json['meta'] as Map<String, dynamic>? ?? const <String, dynamic>{},
    );

Map<String, dynamic> _$TaskActionResponseToJson(_TaskActionResponse instance) =>
    <String, dynamic>{'task': instance.task.toJson(), 'meta': instance.meta};

_NegotiationSuggestionItem _$NegotiationSuggestionItemFromJson(
  Map<String, dynamic> json,
) => _NegotiationSuggestionItem(
  suggestionId: json['suggestion_id'] as String,
  source: json['source'] as String? ?? 'deterministic',
  label: json['label'] as String,
  description: json['description'] as String? ?? '',
  stance: $enumDecode(_$TaskNegotiationStanceEnumMap, json['stance']),
  rawMessage: json['raw_message'] as String? ?? '',
  summaryForRecipient: json['summary_for_recipient'] as String? ?? '',
  proposedChanges: json['proposed_changes'] == null
      ? const TaskNegotiationProposedChanges()
      : TaskNegotiationProposedChanges.fromJson(
          json['proposed_changes'] as Map<String, dynamic>,
        ),
  impactSummary: json['impact_summary'] == null
      ? null
      : TaskNegotiationImpactSummary.fromJson(
          json['impact_summary'] as Map<String, dynamic>,
        ),
  suggestedAssigneeName: json['suggested_assignee_name'] as String?,
);

Map<String, dynamic> _$NegotiationSuggestionItemToJson(
  _NegotiationSuggestionItem instance,
) => <String, dynamic>{
  'suggestion_id': instance.suggestionId,
  'source': instance.source,
  'label': instance.label,
  'description': instance.description,
  'stance': _$TaskNegotiationStanceEnumMap[instance.stance]!,
  'raw_message': instance.rawMessage,
  'summary_for_recipient': instance.summaryForRecipient,
  'proposed_changes': instance.proposedChanges.toJson(),
  'impact_summary': instance.impactSummary?.toJson(),
  'suggested_assignee_name': instance.suggestedAssigneeName,
};

_GlobalSearchMember _$GlobalSearchMemberFromJson(Map<String, dynamic> json) =>
    _GlobalSearchMember(
      userId: json['user_id'] as String,
      username: json['username'] as String?,
      displayName: json['display_name'] as String,
      scopeId: json['scope_id'] as String,
    );

Map<String, dynamic> _$GlobalSearchMemberToJson(_GlobalSearchMember instance) =>
    <String, dynamic>{
      'user_id': instance.userId,
      'username': instance.username,
      'display_name': instance.displayName,
      'scope_id': instance.scopeId,
    };

_GlobalSearchResponse _$GlobalSearchResponseFromJson(
  Map<String, dynamic> json,
) => _GlobalSearchResponse(
  tasks:
      (json['tasks'] as List<dynamic>?)
          ?.map((e) => TaskCard.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <TaskCard>[],
  facts:
      (json['facts'] as List<dynamic>?)
          ?.map((e) => CanonicalFact.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <CanonicalFact>[],
  members:
      (json['members'] as List<dynamic>?)
          ?.map((e) => GlobalSearchMember.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <GlobalSearchMember>[],
);

Map<String, dynamic> _$GlobalSearchResponseToJson(
  _GlobalSearchResponse instance,
) => <String, dynamic>{
  'tasks': instance.tasks.map((e) => e.toJson()).toList(),
  'facts': instance.facts.map((e) => e.toJson()).toList(),
  'members': instance.members.map((e) => e.toJson()).toList(),
};
