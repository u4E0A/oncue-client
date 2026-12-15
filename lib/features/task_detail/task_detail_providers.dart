import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/models.dart';
import '../../core/providers/core_providers.dart';

typedef TaskRevision = ({String taskId, int version});

final taskAttachmentsProvider = FutureProvider.autoDispose
    .family<List<TaskAttachmentItem>, TaskRevision>((ref, revision) async {
      final api = ref.watch(apiClientProvider);
      if (api == null) return const [];
      return api.listTaskAttachments(revision.taskId);
    });

final taskHistoryProvider = FutureProvider.autoDispose
    .family<List<TaskAuditItem>, TaskRevision>((ref, revision) async {
      final api = ref.watch(apiClientProvider);
      if (api == null) return const [];
      return api.taskHistory(revision.taskId);
    });

final taskNegotiationsProvider = FutureProvider.autoDispose
    .family<List<TaskNegotiationItem>, TaskRevision>((ref, revision) async {
      final api = ref.watch(apiClientProvider);
      if (api == null) return const [];
      try {
        return await api.listTaskNegotiations(revision.taskId);
      } catch (_) {
        return const [];
      }
    });

final taskAttachmentThumbnailProvider = FutureProvider.autoDispose
    .family<Uint8List?, TaskAttachmentItem>((ref, attachment) async {
      final ct = attachment.contentType.toLowerCase();
      final isSafeRaster =
          ct == 'image/png' ||
          ct == 'image/jpeg' ||
          ct == 'image/webp' ||
          ct == 'image/gif';
      if (!isSafeRaster || attachment.sizeBytes > 4 * 1024 * 1024) {
        return null;
      }
      final api = ref.watch(apiClientProvider);
      if (api == null) return null;
      try {
        final downloaded = await api.downloadTaskAttachment(
          attachment,
          inline: true,
        );
        return downloaded.bytes;
      } catch (_) {
        return null;
      }
    });

final handoffRadarProvider = FutureProvider.autoDispose
    .family<RadarSnapshot?, ({String scopeId, String userId})>((
      ref,
      target,
    ) async {
      final api = ref.watch(apiClientProvider);
      if (api == null) return null;
      return api.radar(target.scopeId, target.userId);
    });

typedef ScheduleProposal = ({
  String taskId,
  DateTime dueAt,
  int durationMinutes,
});

final taskPreviewProvider = FutureProvider.autoDispose
    .family<RippleImpact?, ScheduleProposal>((ref, proposal) async {
      final api = ref.watch(apiClientProvider);
      if (api == null) return null;
      // Only send the last edit in a burst. A late result belongs to its own proposal.
      var listening = true;
      ref.onCancel(() => listening = false);
      ref.onResume(() => listening = true);
      ref.onDispose(() => listening = false);
      await Future<void>.delayed(const Duration(milliseconds: 220));
      if (!listening) return null;
      return api.ripplePreview(
        proposal.taskId,
        proposedDueAt: proposal.dueAt,
        proposedDurationMinutes: proposal.durationMinutes,
      );
    });
