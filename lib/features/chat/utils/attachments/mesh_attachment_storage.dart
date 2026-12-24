import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/mesh/mesh_config.dart';
import 'package:fluxer_app/core/mesh/mesh_runtime.dart';
import 'package:fluxer_app/features/ui/bottom_sheet/fluxer_confirm_sheet.dart';
import 'package:fluxer_app/features/ui/toast/fluxer_toast.dart';
import 'package:fluxer_app/features/ui/toast/toast_provider.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_mesh/fluxer_mesh.dart';
import 'package:riverpod/misc.dart';

class MeshAttachmentStorageTarget {
  const MeshAttachmentStorageTarget({
    required this.channelId,
    required this.messageId,
    required this.attachmentId,
  });

  final String channelId;
  final String messageId;
  final String attachmentId;

  @override
  bool operator ==(Object other) =>
      other is MeshAttachmentStorageTarget &&
      other.channelId == channelId &&
      other.messageId == messageId &&
      other.attachmentId == attachmentId;

  @override
  int get hashCode => Object.hash(channelId, messageId, attachmentId);
}

bool get isMeshAttachmentStorageActionEnabled =>
    isFluxerMeshSupported && MeshConfig.isConfigured;

final FutureProviderFamily<MeshChatAttachmentState, MeshAttachmentStorageTarget>
meshAttachmentStorageStateProvider = FutureProvider.autoDispose
    .family<MeshChatAttachmentState, MeshAttachmentStorageTarget>((ref, target) {
      final MeshRuntime runtime = ref.watch(meshRuntimeProvider);
      return runtime.chatAttachmentState(
        channelId: target.channelId,
        messageId: target.messageId,
        attachmentId: target.attachmentId,
        includeRemoteSeeders: false,
      );
    });

Future<void> moveMeshAttachmentStorage({
  required BuildContext context,
  required WidgetRef ref,
  required MeshAttachmentStorageTarget target,
  required bool toPrivate,
}) async {
  final FluxerLocalizations l10n = FluxerLocalizations.of(context);
  if (toPrivate) {
    final bool? confirmed = await FluxerConfirmSheet.show(
      context,
      title: l10n.meshAttachmentMoveToPrivateStorageTitle,
      description: l10n.meshAttachmentMoveToPrivateStorageDescription,
      confirmLabel: l10n.meshAttachmentMoveToPrivateStorage,
      cancelLabel: l10n.cancel,
      isDanger: true,
    );
    if (confirmed != true) {
      return;
    }
  }
  final Toast toast = ref.read(toastProvider.notifier);
  final MeshRuntime runtime = ref.read(meshRuntimeProvider);
  bool moved = false;
  try {
    moved = toPrivate
        ? await runtime.moveChatAttachmentToPrivateStorage(
            channelId: target.channelId,
            messageId: target.messageId,
            attachmentId: target.attachmentId,
          )
        : await runtime.moveChatAttachmentToUserStorage(
            channelId: target.channelId,
            messageId: target.messageId,
            attachmentId: target.attachmentId,
          );
  } on Object {
    moved = false;
  }
  ref.invalidate(meshAttachmentStorageStateProvider(target));
  if (!moved) {
    toast.show(
      FluxerToast(
        message: l10n.meshAttachmentMoveStorageFailed,
        variant: FluxerToastVariant.danger,
      ),
    );
  }
}
