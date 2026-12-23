import 'package:fluxer_app/core/instance/instance_endpoints.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';

const String kYouTubeProviderHostname = 'www.youtube.com';
const String _kYouTubeNoCookieHost = 'www.youtube-nocookie.com';

String? getUrlHostname(String? url) {
  if (url == null || url.trim().isEmpty) {
    return null;
  }
  final String? host = Uri.tryParse(url)?.host;
  if (host == null || host.isEmpty) {
    return null;
  }
  return host;
}

const Set<String> _youTubeEmbedHosts = <String>{
  'youtube.com',
  'www.youtube.com',
  'youtube-nocookie.com',
  'www.youtube-nocookie.com',
};

bool isYouTubeEmbedNavigation(Uri uri) {
  if (uri.scheme == 'about') {
    return true;
  }
  return uri.scheme == 'https' &&
      _youTubeEmbedHosts.contains(uri.host.toLowerCase()) &&
      uri.path.startsWith('/embed/');
}

bool isYouTubeEmbed(Embed embed) {
  return getUrlHostname(embed.providerUrl) == kYouTubeProviderHostname;
}

String? youtubeVideoIdFromUrl(String? url) {
  if (url == null || url.trim().isEmpty) {
    return null;
  }
  final Uri? uri = Uri.tryParse(url.trim());
  if (uri == null || uri.host.isEmpty) {
    return null;
  }
  final String host = uri.host.toLowerCase();
  final List<String> segments = uri.pathSegments
      .where((String segment) => segment.isNotEmpty)
      .toList(growable: false);
  String? candidate;
  if (host == 'youtu.be' || host == 'www.youtu.be') {
    if (segments.isNotEmpty) {
      candidate = segments.first;
    }
  } else if (_youTubeEmbedHosts.contains(host) ||
      host == 'm.youtube.com' ||
      host == 'music.youtube.com') {
    if (segments.isNotEmpty &&
        (segments.first == 'embed' ||
            segments.first == 'shorts' ||
            segments.first == 'live' ||
            segments.first == 'v')) {
      if (segments.length >= 2) {
        candidate = segments[1];
      }
    } else {
      candidate = uri.queryParameters['v'];
    }
  }
  final String? videoId = candidate?.trim();
  if (videoId == null ||
      videoId.isEmpty ||
      !RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(videoId)) {
    return null;
  }
  return videoId;
}

bool isYouTubeEmbedContent(Embed embed) {
  if (isYouTubeEmbed(embed)) {
    return true;
  }
  final String? providerHost = getUrlHostname(
    embed.providerUrl,
  )?.toLowerCase();
  if (providerHost != null && providerHost.isNotEmpty) {
    final bool youtubeProviderHost =
        _youTubeEmbedHosts.contains(providerHost) ||
        providerHost == 'youtu.be' ||
        providerHost == 'www.youtu.be' ||
        providerHost == 'm.youtube.com' ||
        providerHost == 'music.youtube.com';
    if (!youtubeProviderHost) {
      return false;
    }
  }
  return youtubeVideoIdFromUrl(embed.url) != null ||
      youtubeVideoIdFromUrl(embed.video?.url) != null;
}

bool isValidEmbedMedia(EmbedMedia? media) {
  if (media == null) {
    return false;
  }
  final int? width = media.width;
  final int? height = media.height;
  return media.proxyUrl != null &&
      media.proxyUrl!.isNotEmpty &&
      media.url.isNotEmpty &&
      width != null &&
      height != null &&
      width > 0 &&
      height > 0;
}

bool canRenderYouTubeEmbed(Embed embed) {
  if (!isYouTubeEmbedContent(embed)) {
    return false;
  }
  final String? thumbnailProxyUrl = embed.thumbnail?.proxyUrl;
  if (thumbnailProxyUrl == null || thumbnailProxyUrl.isEmpty) {
    return false;
  }
  if (youtubeVideoIdFromUrl(embed.video?.url) != null ||
      youtubeVideoIdFromUrl(embed.url) != null) {
    return true;
  }
  return isValidEmbedMedia(embed.video);
}

String youtubeEmbedPageOrigin() => InstanceEndpoints.webApp;

String buildYouTubeAutoplayEmbedUrl(String videoUrl, {String? pageOrigin}) {
  final String origin = pageOrigin ?? youtubeEmbedPageOrigin();
  final Uri uri = Uri.parse(videoUrl.trim());
  final String? videoId = youtubeVideoIdFromUrl(videoUrl);
  if (videoId != null) {
    final Map<String, String> query = <String, String>{
      ...uri.queryParameters,
    }..remove('v');
    query.addAll(<String, String>{
      'autoplay': '1',
      'auto_play': '1',
      'origin': origin,
    });
    return Uri(
      scheme: 'https',
      host: _kYouTubeNoCookieHost,
      pathSegments: <String>['embed', videoId],
      queryParameters: query,
    ).toString();
  }
  final String host = uri.host.toLowerCase();
  return uri
      .replace(
        host: host == 'youtube.com' || host == kYouTubeProviderHostname
            ? _kYouTubeNoCookieHost
            : uri.host,
        queryParameters: <String, String>{
          ...uri.queryParameters,
          'autoplay': '1',
          'auto_play': '1',
          'origin': origin,
        },
      )
      .toString();
}

String? resolveYouTubeEmbedVideoUrl(Embed embed, {String? pageOrigin}) {
  String? videoUrl;
  for (final String? candidate in <String?>[
    embed.video?.url,
    embed.url,
    embed.video?.proxyUrl,
  ]) {
    final String? nonEmpty = _nonEmpty(candidate);
    if (nonEmpty != null && youtubeVideoIdFromUrl(nonEmpty) != null) {
      videoUrl = nonEmpty;
      break;
    }
  }
  videoUrl ??= _nonEmpty(embed.video?.url) ?? _nonEmpty(embed.url);
  if (videoUrl == null) {
    return null;
  }
  return buildYouTubeAutoplayEmbedUrl(videoUrl, pageOrigin: pageOrigin);
}

String? _nonEmpty(String? value) {
  if (value == null) {
    return null;
  }
  final String trimmed = value.trim();
  if (trimmed.isEmpty) {
    return null;
  }
  return trimmed;
}
