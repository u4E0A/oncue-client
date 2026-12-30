import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_x.dart';
import '../../core/models/models.dart';
import '../../core/network/api_problem.dart';
import '../../core/providers/core_providers.dart';
import '../../core/theme/oncue_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/widgets.dart';
import '../auth/auth_controller.dart';
import '../billing/billing_providers.dart';
import '../workspace/api_error_feedback.dart';
import '../workspace/workspace_providers.dart';
import 'task_detail_providers.dart';

class TaskAttachmentsSection extends ConsumerStatefulWidget {
  const TaskAttachmentsSection({
    super.key,
    required this.revision,
    required this.isReadOnly,
    this.scopeId,
  });

  final TaskRevision revision;
  final bool isReadOnly;
  final String? scopeId;

  @override
  ConsumerState<TaskAttachmentsSection> createState() =>
      _TaskAttachmentsSectionState();
}

class _TaskAttachmentsSectionState extends ConsumerState<TaskAttachmentsSection>
    with AutomaticKeepAliveClientMixin {
  bool _uploadingAttachment = false;

  // The list may scroll offscreen while the platform file picker is open.
  @override
  bool get wantKeepAlive => true;

  void _refreshAfterChange() {
    ref.invalidate(taskAttachmentsProvider(widget.revision));
    ref.invalidate(taskHistoryProvider(widget.revision));
    if (ref.read(isBillingEnabledProvider)) {
      ref.invalidate(billingSummaryProvider);
    }
  }

  Future<void> _deleteAttachment(TaskAttachmentItem attachment) async {
    final l10n = context.l10n;
    final confirmed = await showConfirmDialog(
      context: context,
      title: l10n.taskAttDeleteTitle,
      message: l10n.taskAttDeleteMsg(attachment.filename),
      confirmLabel: l10n.commonDelete,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    final api = ref.read(apiClientProvider);
    if (api == null) return;
    try {
      await api.deleteTaskAttachment(attachment.attachmentId);
      if (mounted) _refreshAfterChange();
    } on ApiProblemException catch (e) {
      if (mounted) {
        await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
      }
    }
  }

  ({
    int maxCount,
    int serverMaxBytes,
    int? planMaxBytes,
    int effectiveMaxBytes,
    int? planMaxStorage,
    int usedStorage,
  })
  _resolveAttachmentLimits({
    required Capabilities? caps,
    required bool billingEnabled,
    required BillingUserSummary? billingSummary,
  }) {
    final maxCount = caps?.maxAttachmentsPerTask ?? 20;
    final serverMaxBytes = caps?.maxAttachmentBytes ?? 20971520;
    final planMaxBytes = billingEnabled
        ? billingSummary?.entitlement.maxAttachmentBytes
        : null;
    final effectiveMaxBytes =
        planMaxBytes != null && planMaxBytes < serverMaxBytes
        ? planMaxBytes
        : serverMaxBytes;
    final planMaxStorage = billingEnabled
        ? billingSummary?.entitlement.maxStorageBytes
        : null;
    final usedStorage = billingEnabled
        ? (billingSummary?.entitlement.usedStorageBytes ?? 0)
        : 0;
    return (
      maxCount: maxCount,
      serverMaxBytes: serverMaxBytes,
      planMaxBytes: planMaxBytes,
      effectiveMaxBytes: effectiveMaxBytes,
      planMaxStorage: planMaxStorage,
      usedStorage: usedStorage,
    );
  }

  Future<void> _uploadAttachment() async {
    final api = ref.read(apiClientProvider);
    if (api == null) return;
    final caps = ref.read(authControllerProvider).capabilities;
    final billingEnabled = ref.read(isBillingEnabledProvider);
    final attachments = ref
        .read(taskAttachmentsProvider(widget.revision))
        .asData
        ?.value;
    final effectiveScopeId = widget.scopeId ?? attachments?.firstOrNull?.scopeId;
    final taskScope = effectiveScopeId == null
        ? null
        : ref.read(scopesByIdProvider)[effectiveScopeId];
    final isOrgScope =
        taskScope?.organizationId != null &&
        taskScope!.organizationId!.isNotEmpty;
    final billingSummary = (billingEnabled && !isOrgScope)
        ? ref.read(billingSummaryProvider).valueOrNull
        : null;
    final limits = _resolveAttachmentLimits(
      caps: caps,
      billingEnabled: billingEnabled && !isOrgScope,
      billingSummary: billingSummary,
    );

    if (attachments == null) return;
    if (attachments.length >= limits.maxCount) {
      showOnCueSnackBar(
        context,
        context.l10n.taskAttMaxCountToast(limits.maxCount),
      );
      return;
    }

    final taskId = widget.revision.taskId;
    final user = ref.read(authControllerProvider).user?.userId;
    bool active() =>
        mounted &&
        !widget.isReadOnly &&
        widget.revision.taskId == taskId &&
        ref.read(apiClientProvider) == api &&
        ref.read(authControllerProvider).user?.userId == user &&
        !ref.read(authControllerProvider).isOfflineSession;
    if (!active()) return;
    var used = limits.usedStorage;
    final uploaded = <String>[];
    setState(() => _uploadingAttachment = true);
    try {
      final files = await FilePicker.pickFiles();
      if (!mounted || !active() || files.isEmpty) return;
      final l10n = context.l10n;
      if (files.length + attachments.length > limits.maxCount) {
        showOnCueSnackBar(context, l10n.taskAttMaxCountToast(limits.maxCount));
        return;
      }
      for (final picked in files) {
        final length = await picked.length();
        if (!mounted || !active()) return;
        if (length != null && length > limits.serverMaxBytes) {
          showOnCueSnackBar(
            context,
            l10n.errAttachmentTooLargeBytes(formatBytes(limits.serverMaxBytes)),
          );
          return;
        }
        final bytes = await picked.readAsBytes();
        if (!mounted || !active()) return;
        if (bytes.isEmpty) {
          showOnCueSnackBar(context, l10n.taskAttEmptyFileToast);
          return;
        }
        final planMaxBytes = limits.planMaxBytes;
        if (planMaxBytes != null &&
            bytes.length > planMaxBytes &&
            bytes.length <= limits.serverMaxBytes) {
          await showApiErrorOrQuotaDialog(
            context: context,
            ref: ref,
            error: ApiProblemException(
              status: 413,
              code: 'PLAN_LIMIT_EXCEEDED',
              title: 'Subscription plan limit exceeded',
              detail: l10n.taskAttPlanFileLimitDetail(
                formatBytes(planMaxBytes),
              ),
              meta: <String, dynamic>{
                'limit_kind': 'max_attachment_bytes',
                'limit': planMaxBytes,
                'actual_bytes': bytes.length,
              },
            ),
          );
          return;
        }
        if (bytes.length > limits.serverMaxBytes) {
          await showApiErrorOrQuotaDialog(
            context: context,
            ref: ref,
            error: ApiProblemException(
              status: 413,
              code: 'ATTACHMENT_TOO_LARGE',
              title: 'Attachment exceeds maximum allowed size',
              detail: l10n.errAttachmentTooLargeBytes(
                formatBytes(limits.serverMaxBytes),
              ),
              meta: <String, dynamic>{
                'max_file_bytes': limits.serverMaxBytes,
                'actual_bytes': bytes.length,
              },
            ),
          );
          return;
        }
        final planMaxStorage = limits.planMaxStorage;
        if (planMaxStorage != null && used + bytes.length > planMaxStorage) {
          await showApiErrorOrQuotaDialog(
            context: context,
            ref: ref,
            error: ApiProblemException(
              status: 403,
              code: 'PLAN_LIMIT_EXCEEDED',
              title: 'Subscription plan limit exceeded',
              detail: l10n.taskAttPlanStorageLimitDetail(
                formatBytes(planMaxStorage),
              ),
              meta: <String, dynamic>{
                'limit_kind': 'max_storage_bytes',
                'used_bytes': used,
                'incoming_bytes': bytes.length,
                'limit': planMaxStorage,
              },
            ),
          );
          return;
        }

        await api.uploadTaskAttachment(
          taskId,
          filename: picked.name,
          bytes: bytes,
        );
        used += bytes.length;
        uploaded.add(picked.name);
        if (!mounted || !active()) return;
      }
      showOnCueSnackBar(
        context,
        l10n.taskAttUploadedToast(
          uploaded.length == 1
              ? uploaded.first
              : l10n.commonCountItems(uploaded.length),
        ),
      );
    } on ApiProblemException catch (e) {
      if (mounted && active()) {
        await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
      }
    } on Exception {
      if (mounted && active()) {
        showOnCueSnackBar(context, context.l10n.taskAttReadError);
      }
    } finally {
      if (uploaded.isNotEmpty && active()) _refreshAfterChange();
      if (mounted) setState(() => _uploadingAttachment = false);
    }
  }

  bool _isSafePreviewRaster(TaskAttachmentItem att) {
    final ct = att.contentType.toLowerCase();
    return ct == 'image/png' ||
        ct == 'image/jpeg' ||
        ct == 'image/webp' ||
        ct == 'image/gif';
  }

  Future<void> _previewOrDownload(
    TaskAttachmentItem att, {
    required bool previewIfImage,
  }) async {
    final api = ref.read(apiClientProvider);
    if (api == null) return;
    try {
      final isRaster = previewIfImage && _isSafePreviewRaster(att);
      final downloaded = await api.downloadTaskAttachment(
        att,
        inline: isRaster,
      );
      if (!mounted) return;
      if (isRaster) {
        await showDialog<void>(
          context: context,
          builder: (ctx) => Dialog(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppBar(
                  title: Text(
                    att.filename,
                    style: const TextStyle(fontSize: 14),
                  ),
                  automaticallyImplyLeading: false,
                  actions: [
                    IconButton(
                      tooltip: ctx.l10n.taskAttSaveTooltip,
                      onPressed: () async {
                        final savedUri = await FilePicker.saveFile(
                          fileName: att.filename,
                          bytes: downloaded.bytes,
                          mimeType: att.contentType,
                        );
                        if (ctx.mounted && savedUri != null) {
                          showOnCueSnackBar(
                            ctx,
                            ctx.l10n.taskAttSavedToast(att.filename),
                          );
                        }
                      },
                      icon: const Icon(Icons.download_outlined),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                Flexible(
                  child: InteractiveViewer(
                    child: Image.memory(downloaded.bytes, fit: BoxFit.contain),
                  ),
                ),
              ],
            ),
          ),
        );
        return;
      }

      final savedUri = await FilePicker.saveFile(
        fileName: att.filename,
        bytes: downloaded.bytes,
        mimeType: att.contentType,
      );
      if (mounted && savedUri != null) {
        showOnCueSnackBar(
          context,
          context.l10n.taskAttSavedToast(att.filename),
        );
      }
    } on ApiProblemException catch (e) {
      if (mounted) {
        await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
      }
    }
  }

  List<({String type, String id, String label})> _transferTargets(
    TaskAttachmentItem attachment, {
    required bool isScopeOrOrgAdmin,
  }) {
    final l10n = context.l10n;
    final scope = ref.read(scopesByIdProvider)[attachment.scopeId];
    final orgId = scope?.organizationId;
    final orgName = orgId == null
        ? null
        : ref
              .read(organizationsProvider)
              .valueOrNull
              ?.where((o) => o.orgId == orgId)
              .firstOrNull
              ?.name;
    final members =
        ref.read(membersByScopeProvider).valueOrNull?.data[attachment
            .scopeId] ??
        const <ScopeMember>[];
    final targets = <({String type, String id, String label})>[];
    if (orgId != null &&
        orgId.isNotEmpty &&
        !(attachment.resourceOwnerType == 'organization' &&
            attachment.resourceOwnerId == orgId)) {
      targets.add((
        type: 'organization',
        id: orgId,
        label: l10n.attTransferTargetOrg(orgName ?? orgId),
      ));
    }
    if (isScopeOrOrgAdmin) {
      for (final m in members) {
        if (m.status != MemberStatus.active) continue;
        if (attachment.resourceOwnerType == 'user' &&
            attachment.resourceOwnerId == m.userId) {
          continue;
        }
        targets.add((type: 'user', id: m.userId, label: m.displayName));
      }
    }
    return targets;
  }

  bool _canTransferAttachment(
    TaskAttachmentItem attachment, {
    required String? currentUserId,
    required ScopeMember? myMember,
  }) {
    if (widget.isReadOnly || attachment.scopeId.startsWith('personal/')) {
      return false;
    }
    final scope = ref.read(scopesByIdProvider)[attachment.scopeId];
    final org = scope?.organizationId == null
        ? null
        : ref
              .read(organizationsProvider)
              .valueOrNull
              ?.where((o) => o.orgId == scope!.organizationId)
              .firstOrNull;
    if (org?.status == 'archived') return false;
    final isOwner =
        currentUserId != null &&
        attachment.resourceOwnerType == 'user' &&
        attachment.resourceOwnerId == currentUserId;
    final isScopeAdmin =
        myMember?.role == ScopeRole.owner || myMember?.role == ScopeRole.admin;
    final isOrgAdmin = org?.myRole == 'OWNER' || org?.myRole == 'ADMIN';
    final isScopeOrOrgAdmin = isScopeAdmin || isOrgAdmin;
    if (!isOwner && !isScopeOrOrgAdmin) return false;
    return _transferTargets(
      attachment,
      isScopeOrOrgAdmin: isScopeOrOrgAdmin,
    ).isNotEmpty;
  }

  Future<void> _transferAttachment(
    TaskAttachmentItem attachment, {
    required bool isScopeOrOrgAdmin,
  }) async {
    final api = ref.read(apiClientProvider);
    if (api == null) return;
    final l10n = context.l10n;
    final targets = _transferTargets(
      attachment,
      isScopeOrOrgAdmin: isScopeOrOrgAdmin,
    );
    if (targets.isEmpty) return;
    var selectedKey = '${targets.first.type}:${targets.first.id}';
    final chosen = await showDialog<({String type, String id, String label})>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(l10n.attTransferTitle),
          content: DropdownButtonFormField<String>(
            key: const ValueKey('att-transfer-target-dropdown'),
            initialValue: selectedKey,
            decoration: InputDecoration(labelText: l10n.attTransferTargetLabel),
            items: [
              for (final target in targets)
                DropdownMenuItem(
                  value: '${target.type}:${target.id}',
                  child: Text(target.label, overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: (v) {
              if (v != null) setLocal(() => selectedKey = v);
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              onPressed: () {
                final match = targets.firstWhere(
                  (t) => '${t.type}:${t.id}' == selectedKey,
                  orElse: () => targets.first,
                );
                Navigator.pop(ctx, match);
              },
              child: Text(l10n.commonConfirm),
            ),
          ],
        ),
      ),
    );
    if (chosen == null || !mounted) return;
    try {
      await api.transferTaskAttachment(
        attachment.attachmentId,
        toOwnerType: chosen.type,
        toOwnerId: chosen.id,
      );
      if (mounted) {
        _refreshAfterChange();
        showOnCueSnackBar(context, l10n.attTransferDone);
      }
    } on ApiProblemException catch (e) {
      if (mounted) {
        await showApiErrorOrQuotaDialog(context: context, ref: ref, error: e);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = context.l10n;
    final c = context.oncueColors;
    final capabilities = ref.watch(
      authControllerProvider.select((s) => s.capabilities),
    );
    final result = ref.watch(taskAttachmentsProvider(widget.revision));
    final attachments = result.asData?.value ?? const <TaskAttachmentItem>[];
    final currentUserId = ref.watch(
      authControllerProvider.select((s) => s.user?.userId),
    );
    final membersMap =
        ref.watch(membersByScopeProvider).valueOrNull?.data ??
        const <String, List<ScopeMember>>{};
    final billingEnabled = ref.watch(isBillingEnabledProvider);
    final effectiveScopeId = widget.scopeId ?? attachments.firstOrNull?.scopeId;
    final taskScope = effectiveScopeId == null
        ? null
        : ref.watch(scopesByIdProvider)[effectiveScopeId];
    final isOrgScope =
        taskScope?.organizationId != null &&
        taskScope!.organizationId!.isNotEmpty;
    final billingSummary = (billingEnabled && !isOrgScope)
        ? ref.watch(billingSummaryProvider).valueOrNull
        : null;
    final attachmentLimits = _resolveAttachmentLimits(
      caps: capabilities,
      billingEnabled: billingEnabled && !isOrgScope,
      billingSummary: billingSummary,
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.taskAttSectionTitle(
                          attachments.length,
                          attachmentLimits.maxCount,
                        ),
                        style: OnCueTextStyles.sectionTitle(c),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        attachmentLimits.planMaxStorage != null
                            ? l10n.taskAttLimitHintWithStorage(
                                formatBytes(attachmentLimits.effectiveMaxBytes),
                                formatBytes(attachmentLimits.usedStorage),
                                formatBytes(attachmentLimits.planMaxStorage!),
                              )
                            : l10n.taskAttLimitHint(
                                formatBytes(attachmentLimits.effectiveMaxBytes),
                              ),
                        key: const ValueKey('task-attachment-limit-hint'),
                        style: OnCueTextStyles.monoNum(
                          TextStyle(fontSize: 11, color: c.inkMuted),
                        ),
                      ),
                    ],
                  ),
                ),
                if (!widget.isReadOnly)
                  OutlinedButton.icon(
                    key: const ValueKey('task-upload-attachment-btn'),
                    onPressed:
                        (_uploadingAttachment ||
                            result.isLoading ||
                            result.hasError ||
                            attachments.length >= attachmentLimits.maxCount)
                        ? null
                        : _uploadAttachment,
                    icon: _uploadingAttachment
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.upload_file, size: 15),
                    label: Text(
                      _uploadingAttachment
                          ? l10n.taskAttUploading
                          : (attachments.length >= attachmentLimits.maxCount
                                ? l10n.taskAttLimitReached
                                : l10n.taskAttUploadBtn),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (result.isLoading)
              const LinearProgressIndicator()
            else if (result.hasError)
              TextButton.icon(
                icon: const Icon(Icons.refresh, size: 16),
                label: Text(l10n.taskAttLoadFailed),
                onPressed: () =>
                    ref.invalidate(taskAttachmentsProvider(widget.revision)),
              )
            else if (attachments.isEmpty)
              Text(
                l10n.taskAttEmpty,
                style: TextStyle(fontSize: 12, color: c.inkMuted),
              )
            else
              ...attachments.map(
                (att) => ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: _isSafePreviewRaster(att)
                      ? _RasterAttachmentThumb(attachment: att)
                      : const Icon(Icons.attach_file, size: 18),
                  title: Text(
                    att.filename,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    '${formatBytes(att.sizeBytes)} · ${att.resourceOwnerType == 'organization' ? l10n.attOwnerOrg : l10n.attOwnerUser}',
                    style: OnCueTextStyles.monoNum(
                      TextStyle(fontSize: 11, color: c.inkMuted),
                    ),
                  ),
                  onTap: _isSafePreviewRaster(att)
                      ? () => _previewOrDownload(att, previewIfImage: true)
                      : null,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_canTransferAttachment(
                        att,
                        currentUserId: currentUserId,
                        myMember: currentUserId == null
                            ? null
                            : (membersMap[att.scopeId] ?? const <ScopeMember>[])
                                  .where((m) => m.userId == currentUserId)
                                  .firstOrNull,
                      ))
                        IconButton(
                          tooltip: l10n.attTransferBtn,
                          onPressed: () {
                            final myMember = currentUserId == null
                                ? null
                                : (membersMap[att.scopeId] ??
                                          const <ScopeMember>[])
                                      .where((m) => m.userId == currentUserId)
                                      .firstOrNull;
                            final scope = ref.read(
                              scopesByIdProvider,
                            )[att.scopeId];
                            final org = scope?.organizationId == null
                                ? null
                                : ref
                                      .read(organizationsProvider)
                                      .valueOrNull
                                      ?.where(
                                        (o) => o.orgId == scope!.organizationId,
                                      )
                                      .firstOrNull;
                            final isScopeOrOrgAdmin =
                                myMember?.role == ScopeRole.owner ||
                                myMember?.role == ScopeRole.admin ||
                                org?.myRole == 'OWNER' ||
                                org?.myRole == 'ADMIN';
                            _transferAttachment(
                              att,
                              isScopeOrOrgAdmin: isScopeOrOrgAdmin,
                            );
                          },
                          icon: const Icon(Icons.swap_horiz, size: 17),
                        ),
                      if (_isSafePreviewRaster(att))
                        IconButton(
                          tooltip: l10n.taskAttPreviewTooltip,
                          onPressed: () =>
                              _previewOrDownload(att, previewIfImage: true),
                          icon: const Icon(Icons.visibility_outlined, size: 17),
                        ),
                      IconButton(
                        tooltip: l10n.commonDownload,
                        onPressed: () =>
                            _previewOrDownload(att, previewIfImage: false),
                        icon: const Icon(Icons.download_outlined, size: 17),
                      ),
                      if (!widget.isReadOnly)
                        IconButton(
                          tooltip: l10n.commonDelete,
                          onPressed: () => _deleteAttachment(att),
                          icon: Icon(
                            Icons.delete_outline,
                            size: 17,
                            color: c.danger,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _RasterAttachmentThumb extends ConsumerWidget {
  const _RasterAttachmentThumb({required this.attachment});

  final TaskAttachmentItem attachment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.oncueColors;
    final bytes = ref
        .watch(taskAttachmentThumbnailProvider(attachment))
        .asData
        ?.value;
    if (bytes != null && bytes.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Image.memory(
          bytes,
          width: 36,
          height: 36,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => Container(
            width: 36,
            height: 36,
            color: c.surfaceSubtle,
            child: Icon(Icons.image_outlined, size: 18, color: c.inkMuted),
          ),
        ),
      );
    }
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: c.surfaceSubtle,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Icon(Icons.image_outlined, size: 18, color: c.inkMuted),
    );
  }
}
