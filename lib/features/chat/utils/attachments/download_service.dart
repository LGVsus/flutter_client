import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:cross_file/cross_file.dart';
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/api/attachment_request_auth.dart';
import 'package:fluxer_app/core/talker.dart';
import 'package:fluxer_app/core/desktop/downloads/downloads_provider.dart';
import 'package:fluxer_app/core/desktop/window/window.dart';
import 'package:fluxer_app/core/mesh/mesh_runtime.dart';
import 'package:fluxer_app/core/platform/fluxer_platform.dart';
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/core/providers/instance/runtime_config_provider.dart';
import 'package:fluxer_app/core/storage/attachment_gallery.dart';
import 'package:fluxer_app/core/system_permissions/system_permission_kind.dart';
import 'package:fluxer_app/core/system_permissions/system_permission_settings.dart';
import 'package:fluxer_app/features/chat/utils/attachments/attachment_display_utils.dart';
import 'package:fluxer_app/features/chat/utils/attachments/mesh_download_warning.dart';
import 'package:fluxer_app/features/ui/toast/fluxer_toast.dart';
import 'package:fluxer_app/features/ui/toast/toast_provider.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_app/shared/external_links/external_link_handler.dart';
import 'package:gal/gal.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

const Duration _kDesktopDownloadStallTimeout = Duration(seconds: 60);

class MeshChatDownloadLocator {
  const MeshChatDownloadLocator({
    required this.channelId,
    required this.messageId,
    required this.attachmentId,
    this.authorId,
  });

  final String channelId;
  final String messageId;
  final String attachmentId;
  final String? authorId;
}

final Dio _attachmentDownloadDio = Dio(
  BaseOptions(
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(minutes: 2),
    followRedirects: true,
  ),
)..interceptors.add(AttachmentAuthInterceptor());

Future<void> downloadChatAttachmentMedia({
  required BuildContext context,
  required WidgetRef ref,
  required String url,
  String? filename,
  String? contentType,
  MeshChatDownloadLocator? mesh,
}) async {
  final String trimmedUrl = url.trim();
  if (!context.mounted || (trimmedUrl.isEmpty && mesh == null)) {
    return;
  }
  if (mesh != null && !await confirmMeshDownloadWarning(context)) {
    return;
  }
  if (!context.mounted) {
    return;
  }
  if (isFluxerNativeMobileOs) {
    await _downloadToMobileStorage(
      context: context,
      url: trimmedUrl,
      filename: filename,
      contentType: contentType,
      mesh: mesh,
    );
    return;
  }
  if (isFluxerDesktopOs) {
    await _downloadToFilePicker(
      context: context,
      url: trimmedUrl,
      filename: filename,
      mesh: mesh,
    );
    return;
  }
  if (trimmedUrl.isNotEmpty) {
    await handleExternalLinkTap(context, trimmedUrl);
  }
}

Future<void> downloadChatAttachmentFile({
  required BuildContext context,
  required String url,
  String? filename,
  String? contentType,
  MeshChatDownloadLocator? mesh,
}) async {
  if (mesh != null && !await confirmMeshDownloadWarning(context)) {
    return;
  }
  if (!context.mounted) {
    return;
  }
  if (isFluxerDesktopOs) {
    await _downloadToFilePicker(
      context: context,
      url: url,
      filename: filename,
      mesh: mesh,
    );
    return;
  }
  if (Platform.isAndroid) {
    await _downloadToMobileStorage(
      context: context,
      url: url,
      filename: filename,
      contentType: contentType,
      mesh: mesh,
    );
    return;
  }
  if (mesh != null && isFluxerNativeMobileOs) {
    final Uint8List? bytes = await _downloadMeshAttachmentBytes(
      context,
      mesh,
      url: url,
      filename: filename,
    );
    if (bytes != null) {
      final Directory tempDir = await getTemporaryDirectory();
      final String filePath = p.join(
        tempDir.path,
        resolveAttachmentDownloadFilename(url: url, filename: filename),
      );
      await File(filePath).writeAsBytes(bytes, flush: true);
      await handleExternalLinkTap(context, Uri.file(filePath).toString());
      return;
    }
    if (await meshAttachmentHttpFallbackBlocked(context, mesh)) {
      final ProviderContainer container = ProviderScope.containerOf(
        context,
        listen: false,
      );
      final Toast toast = container.read(toastProvider.notifier);
      final FluxerLocalizations l10n = FluxerLocalizations.of(context);
      _showFailureToast(toast, l10n.chatAttachmentDownloadFailedToast);
      return;
    }
  }
  await handleExternalLinkTap(context, url);
}

Future<void> saveLocalAttachmentToDeviceGallery(XFile file) async {
  if (!isFluxerNativeMobileOs) {
    return;
  }
  final String filePath = file.path.trim();
  if (filePath.isEmpty) {
    return;
  }
  try {
    if (!await _ensureGalleryAccess()) {
      return;
    }
    if (Platform.isAndroid) {
      await saveAttachmentToUserStorage(
        sourcePath: filePath,
        filename: file.name.trim(),
        contentType: file.mimeType,
      );
    } else {
      await _putLocalFileInGallery(
        filePath: filePath,
        filename: file.name.trim(),
      );
    }
  } on GalException {
    // Optional save; ignore gallery failures.
  } on Object {
    // Optional save; ignore gallery failures.
  }
}

Future<bool> _ensureGalleryAccess() async {
  if (await Gal.hasAccess()) {
    return true;
  }
  await Gal.requestAccess();
  return await Gal.hasAccess();
}

Future<void> _putLocalFileInGallery({
  required String filePath,
  required String filename,
}) async {
  if (isVideoAttachment(filename: filename)) {
    await Gal.putVideo(filePath);
  } else {
    await Gal.putImage(filePath);
  }
}

Future<bool> meshAttachmentHttpFallbackBlocked(
  BuildContext context,
  MeshChatDownloadLocator? mesh,
) async {
  if (mesh == null) {
    return false;
  }
  try {
    final ProviderContainer container = ProviderScope.containerOf(
      context,
      listen: false,
    );
    final MeshRuntime runtime = container.read(meshRuntimeProvider);
    if (!runtime.meshContentActive) {
      return false;
    }
    final bool allowed = await runtime.canUseChatHttpFallback(
      channelId: mesh.channelId,
      messageId: mesh.messageId,
      attachmentId: mesh.attachmentId,
    );
    return !allowed;
  } on Object {
    return false;
  }
}

Future<bool> _saveDownloadedAttachmentCopy({
  required String filePath,
  required String filename,
  String? contentType,
}) async {
  if (Platform.isAndroid) {
    final SavedAttachmentMedia? saved = await saveAttachmentToUserStorage(
      sourcePath: filePath,
      filename: filename,
      contentType: contentType,
    );
    return saved != null;
  }
  await _putLocalFileInGallery(filePath: filePath, filename: filename);
  return true;
}

Future<void> _downloadToMobileStorage({
  required BuildContext context,
  required String url,
  String? filename,
  String? contentType,
  MeshChatDownloadLocator? mesh,
}) async {
  final ProviderContainer container = ProviderScope.containerOf(
    context,
    listen: false,
  );
  final FluxerLocalizations l10n = FluxerLocalizations.of(context);
  final Toast toast = container.read(toastProvider.notifier);
  final String productName = container
      .read(instanceRuntimeConfigProvider)
      .productName;
  try {
    final String resolvedFilename = resolveAttachmentDownloadFilename(
      url: url,
      filename: filename,
    );
    final bool needsGalleryAccess =
        isImageAttachment(
          filename: resolvedFilename,
          contentType: contentType,
        ) ||
        isVideoAttachment(filename: resolvedFilename, contentType: contentType);
    if (needsGalleryAccess && !await _ensureGalleryAccess()) {
      _showGalleryAccessToast(toast, l10n, productName);
      return;
    }
    final Directory tempDir = await getTemporaryDirectory();
    final String filePath = p.join(tempDir.path, resolvedFilename);
    Uint8List? meshBytes;
    if (mesh != null) {
      meshBytes = await _downloadMeshAttachmentBytes(
        context,
        mesh,
        url: url,
        filename: filename,
      );
    }
    if (meshBytes != null) {
      await File(filePath).writeAsBytes(meshBytes, flush: true);
    } else if (mesh != null &&
        await meshAttachmentHttpFallbackBlocked(context, mesh)) {
      _showFailureToast(toast, l10n.chatAttachmentDownloadFailedToast);
      return;
    } else {
      await _attachmentDownloadDio.download(url, filePath);
      await _recordDirectAttachmentDownload(
        container,
        mesh,
        filePath: filePath,
      );
    }
    final bool saved = await _saveDownloadedAttachmentCopy(
      filePath: filePath,
      filename: resolvedFilename,
      contentType: contentType,
    );
    if (!saved) {
      _showFailureToast(toast, l10n.chatAttachmentDownloadFailedToast);
      return;
    }
    _showSuccessToast(toast, l10n.chatAttachmentDownloadedToast);
  } on GalException {
    _showFailureToast(toast, l10n.chatAttachmentDownloadFailedToast);
  } on Object {
    _showFailureToast(toast, l10n.chatAttachmentDownloadFailedToast);
  }
}

Future<void> _downloadToFilePicker({
  required BuildContext context,
  required String url,
  String? filename,
  MeshChatDownloadLocator? mesh,
}) async {
  final FluxerLocalizations l10n = FluxerLocalizations.of(context);
  final ProviderContainer container = ProviderScope.containerOf(
    context,
    listen: false,
  );
  final Toast toast = container.read(toastProvider.notifier);
  final DesktopDownloads downloads = container.read(
    desktopDownloadsProvider.notifier,
  );
  final Uri? uri;
  try {
    uri = await FilePicker.saveFile(
      dialogTitle: l10n.chatAttachmentDownload,
      fileName: resolveAttachmentDownloadFilename(url: url, filename: filename),
      bytes: Uint8List(0),
    );
  } on Object {
    _showFailureToast(toast, l10n.chatAttachmentDownloadFailedToast);
    return;
  }
  if (uri == null) {
    return;
  }
  final String filePath = uri.toFilePath();
  if (mesh != null) {
    final Uint8List? bytes = await _downloadMeshAttachmentBytes(
      context,
      mesh,
      url: url,
      filename: filename,
    );
    if (bytes != null) {
      try {
        await File(filePath).writeAsBytes(bytes, flush: true);
      } on Object {
        _showFailureToast(toast, l10n.chatAttachmentDownloadFailedToast);
        return;
      }
      if (desktopUsesNativeTitleBar) {
        _showSuccessToast(toast, l10n.desktopDownloadCompleteToast);
      }
      return;
    }
  }
  if (mesh != null && await meshAttachmentHttpFallbackBlocked(context, mesh)) {
    _showFailureToast(toast, l10n.chatAttachmentDownloadFailedToast);
    return;
  }
  final DesktopDownloadOutcome outcome = await downloads.start(
    filePath: filePath,
    transfer: (CancelToken cancelToken, ProgressCallback onReceiveProgress) =>
        _attachmentDownloadDio.download(
          url,
          filePath,
          cancelToken: cancelToken,
          onReceiveProgress: onReceiveProgress,
          options: Options(receiveTimeout: _kDesktopDownloadStallTimeout),
        ),
  );
  switch (outcome) {
    case DesktopDownloadOutcome.completed:
      await _recordDirectAttachmentDownload(
        container,
        mesh,
        filePath: filePath,
      );
      if (desktopUsesNativeTitleBar) {
        _showSuccessToast(toast, l10n.desktopDownloadCompleteToast);
      }
    case DesktopDownloadOutcome.failed:
      _showFailureToast(toast, l10n.chatAttachmentDownloadFailedToast);
    case DesktopDownloadOutcome.canceled:
      break;
  }
}

Future<String?> downloadMeshAttachmentFile({
  required BuildContext context,
  required MeshChatDownloadLocator locator,
  required String filename,
  String? url,
}) async {
  try {
    final ProviderContainer container = ProviderScope.containerOf(
      context,
      listen: false,
    );
    final MeshRuntime runtime = container.read(meshRuntimeProvider);
    if (runtime.contentPlaneReady) {
      final MeshChatAttachmentState state = await runtime.chatAttachmentState(
        channelId: locator.channelId,
        messageId: locator.messageId,
        attachmentId: locator.attachmentId,
        includeRemoteSeeders: false,
      );
      final String localPath = state.localPath?.trim() ?? '';
      if (localPath.isNotEmpty && await File(localPath).exists()) {
        return localPath;
      }
    }
  } on Object catch (error) {
    talker.warning('[FluxerMesh] Chat local path lookup failed: $error');
  }
  final Uint8List? bytes = await _downloadMeshAttachmentBytes(
    context,
    locator,
    url: url ?? '',
    filename: filename,
  );
  if (bytes == null) {
    return null;
  }
  try {
    final Directory tempDir = await getTemporaryDirectory();
    final Directory mediaDir = Directory(
      p.join(tempDir.path, 'mesh_media', locator.attachmentId),
    );
    if (!await mediaDir.exists()) {
      await mediaDir.create(recursive: true);
    }
    final String resolvedFilename = resolveAttachmentDownloadFilename(
      url: url ?? '',
      filename: filename,
    );
    final File file = File(p.join(mediaDir.path, resolvedFilename));
    if (!await file.exists() || await file.length() != bytes.length) {
      await file.writeAsBytes(bytes, flush: true);
    }
    return file.path;
  } on Object catch (error) {
    talker.warning('[FluxerMesh] Chat media cache failed: $error');
    return null;
  }
}

Future<String?> _guildIdForMeshDownload(
  ProviderContainer container,
  String channelId,
) async {
  final String? guildId =
      (await container
              .read(fluxerDatabaseProvider)
              .channelDao
              .getChannelById(channelId))
          ?.guildId;
  return guildId == null || guildId.isEmpty ? null : guildId;
}

Future<void> _recordDirectAttachmentDownload(
  ProviderContainer container,
  MeshChatDownloadLocator? mesh, {
  required String filePath,
}) async {
  try {
    final int bytes = await File(filePath).length();
    if (bytes <= 0) {
      return;
    }
    String? guildId;
    if (mesh != null) {
      guildId = await _guildIdForMeshDownload(container, mesh.channelId);
    }
    container
        .read(meshRuntimeProvider)
        .recordAttachmentDownloaded(
          bytes,
          authorUserId: mesh?.authorId,
          guildId: guildId,
        );
  } on Object catch (error) {
    talker.warning(
      '[FluxerMesh] Direct download traffic record failed: $error',
    );
  }
}

Future<Uint8List?> downloadAttachmentBytesForMesh(String url) async {
  final String trimmedUrl = url.trim();
  if (trimmedUrl.isEmpty) {
    return null;
  }
  try {
    final Response<dynamic> response = await _attachmentDownloadDio
        .get<dynamic>(
          trimmedUrl,
          options: Options(responseType: ResponseType.bytes),
        );
    final Object? data = response.data;
    if (data is Uint8List) {
      return data;
    }
    if (data is List<int>) {
      return Uint8List.fromList(data);
    }
    return null;
  } on Object catch (error) {
    talker.warning('[FluxerMesh] Attachment HTTP fallback failed: $error');
    return null;
  }
}

Future<Uint8List?> downloadAttachmentRangeBytesForMesh(
  String url,
  int offset,
  int length,
) async {
  final String trimmedUrl = url.trim();
  if (trimmedUrl.isEmpty || offset < 0 || length <= 0) {
    return null;
  }
  try {
    final int end = offset + length - 1;
    final Response<dynamic> response = await _attachmentDownloadDio
        .get<dynamic>(
          trimmedUrl,
          options: Options(
            responseType: ResponseType.bytes,
            headers: <String, dynamic>{'Range': 'bytes=$offset-$end'},
          ),
        );
    final Object? raw = response.data;
    final Uint8List? bytes;
    if (raw is Uint8List) {
      bytes = raw;
    } else if (raw is List<int>) {
      bytes = Uint8List.fromList(raw);
    } else {
      bytes = null;
    }
    if (bytes == null) {
      return null;
    }
    final int status = response.statusCode ?? 0;
    if (status == 206) {
      return bytes.length == length ? bytes : null;
    }
    if (status == 200 && offset + length <= bytes.length) {
      return Uint8List.fromList(bytes.sublist(offset, offset + length));
    }
    return null;
  } on Object catch (error) {
    talker.warning(
      '[FluxerMesh] Attachment HTTP range fallback failed: $error',
    );
    return null;
  }
}

Future<Uint8List?> fetchMeshAttachmentBytes({
  required BuildContext context,
  required MeshChatDownloadLocator locator,
  String? url,
  String? filename,
}) {
  return _downloadMeshAttachmentBytes(
    context,
    locator,
    url: url ?? '',
    filename: filename,
  );
}

Future<Uint8List?> _downloadMeshAttachmentBytes(
  BuildContext context,
  MeshChatDownloadLocator locator, {
  required String url,
  String? filename,
}) async {
  try {
    final ProviderContainer container = ProviderScope.containerOf(
      context,
      listen: false,
    );
    final MeshRuntime runtime = container.read(meshRuntimeProvider);
    if (!runtime.contentPlaneReady) {
      talker.info(
        '[FluxerMesh] Chat download skipped: content plane not ready',
      );
      return null;
    }
    final String? guildId = await _guildIdForMeshDownload(
      container,
      locator.channelId,
    );
    final String trimmedFallbackUrl = url.trim();
    final MeshChatDownloadResult result = await runtime.downloadChatAttachment(
      channelId: locator.channelId,
      messageId: locator.messageId,
      attachmentId: locator.attachmentId,
      authorUserId: locator.authorId,
      guildId: guildId,
      fallbackDownload: trimmedFallbackUrl.isEmpty
          ? null
          : () => downloadAttachmentBytesForMesh(trimmedFallbackUrl),
      fallbackRangeDownload: trimmedFallbackUrl.isEmpty
          ? null
          : (int offset, int length) => downloadAttachmentRangeBytesForMesh(
              trimmedFallbackUrl,
              offset,
              length,
            ),
      fallbackFilename: filename,
    );
    talker.info(
      '[FluxerMesh] Chat download result=${result.outcome.name} '
      'bytes=${result.bytes?.length ?? 0} attachment=${locator.attachmentId}',
    );
    return result.bytes;
  } on Object catch (error) {
    talker.warning('[FluxerMesh] Chat download error: $error');
    return null;
  }
}

String resolveAttachmentDownloadFilename({
  required String url,
  String? filename,
}) {
  final String trimmedFilename = filename?.trim() ?? '';
  if (trimmedFilename.isNotEmpty) {
    return trimmedFilename;
  }
  final Uri? uri = Uri.tryParse(url);
  if (uri != null) {
    final String fromPath = uri.pathSegments.isNotEmpty
        ? uri.pathSegments.last
        : '';
    if (fromPath.isNotEmpty && fromPath.contains('.')) {
      return fromPath;
    }
  }
  return 'attachment';
}

void _showSuccessToast(Toast toast, String message) => toast.show(
  FluxerToast(message: message, variant: FluxerToastVariant.success),
);

void _showGalleryAccessToast(
  Toast toast,
  FluxerLocalizations l10n,
  String productName,
) => toast.show(
  FluxerToast(
    message: l10n.chatAttachmentDownloadPhotosAccessToast(productName),
    variant: FluxerToastVariant.danger,
    duration: const Duration(seconds: 6),
    action: FluxerToastAction(
      label: l10n.systemPermissionSettingsOpenSettings,
      onPressed: () =>
          unawaited(openSystemPermissionSettings(SystemPermissionKind.photos)),
    ),
  ),
);

void _showFailureToast(Toast toast, String message) => toast.show(
  FluxerToast(message: message, variant: FluxerToastVariant.danger),
);
