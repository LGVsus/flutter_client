import 'package:fluxer_app/features/chat/utils/attachments/attachment_display_utils.dart';
import 'package:fluxer_app/features/chat/utils/media/media_proxy_url.dart';
import 'package:fluxer_app/features/settings/providers/preferences/appearance_preferences_provider.dart';

const Set<String> kNativeHdrImageContentTypes = {
  'image/avif',
  'image/heic',
  'image/heif',
};

enum HdrImageProxyFormatAction { setWebp, stripFormat, unchanged }

String? _normalizedImageContentType(String? contentType) {
  if (contentType == null || contentType.isEmpty) {
    return null;
  }
  return contentType.toLowerCase().split(';').first.trim();
}

bool isNativeHdrCapableImageContentType(String? contentType) {
  final String? normalized = _normalizedImageContentType(contentType);
  return normalized != null && kNativeHdrImageContentTypes.contains(normalized);
}

bool _isJpegXlImage({String? contentType, String? url}) {
  if (_normalizedImageContentType(contentType) == 'image/jxl') {
    return true;
  }
  return Uri.tryParse(url ?? '')?.path.toLowerCase().endsWith('.jxl') ?? false;
}

HdrImageProxyFormatAction hdrImageProxyFormatAction({
  required HdrDisplayMode mode,
  String? contentType,
  String? url,
}) {
  if (isSvgImageMedia(url: url ?? '', contentType: contentType)) {
    return HdrImageProxyFormatAction.unchanged;
  }
  if (mode == HdrDisplayMode.standard ||
      _isJpegXlImage(contentType: contentType, url: url)) {
    return HdrImageProxyFormatAction.setWebp;
  }
  if (isNativeHdrCapableImageContentType(contentType)) {
    return HdrImageProxyFormatAction.stripFormat;
  }
  return HdrImageProxyFormatAction.unchanged;
}

String buildHdrAwareImageUrl({
  required String url,
  required HdrDisplayMode mode,
  String? contentType,
  bool animated = false,
  int? width,
  int? height,
}) {
  if (url.isEmpty) {
    return url;
  }
  final HdrImageProxyFormatAction action = hdrImageProxyFormatAction(
    mode: mode,
    contentType: contentType,
    url: url,
  );
  final bool canResize =
      !isSvgImageMedia(url: url, contentType: contentType) &&
      (width != null || height != null);
  return switch (action) {
    HdrImageProxyFormatAction.setWebp => buildMediaProxyUrl(
      url,
      format: 'webp',
      width: canResize ? width : null,
      height: canResize ? height : null,
      animated: animated ? true : null,
    ),
    HdrImageProxyFormatAction.stripFormat =>
      canResize
          ? buildMediaProxyUrl(
              stripMediaProxyFormat(url),
              width: width,
              height: height,
            )
          : stripMediaProxyFormat(url),
    HdrImageProxyFormatAction.unchanged =>
      canResize ? buildMediaProxyUrl(url, width: width, height: height) : url,
  };
}

bool mediaProxyUrlIsAnimated(String url) {
  return Uri.tryParse(url)?.queryParameters['animated'] == 'true';
}

String buildHdrAwareDisplayImageUrl({
  required String url,
  required HdrDisplayMode mode,
  String? proxyUrl,
  String? contentType,
  bool animated = false,
  int? width,
  int? height,
}) {
  final String trimmedUrl = url.trim();
  final String trimmedProxy = proxyUrl?.trim() ?? '';
  final String source =
      mediaProxyUrlIsAnimated(trimmedUrl) || trimmedProxy.isEmpty
      ? trimmedUrl
      : trimmedProxy;
  return buildHdrAwareImageUrl(
    url: source,
    mode: mode,
    contentType: contentType,
    animated: animated,
    width: width,
    height: height,
  );
}
