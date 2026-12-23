import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/utils/embeds/media_viewer_utils.dart';
import 'package:fluxer_app/features/chat/utils/embeds/youtube_utils.dart';

const int kMaxEmbedGalleryMedia = 10;

String? normalizeEmbedUrl(String? url) {
  if (url == null || url.isEmpty) {
    return null;
  }
  try {
    final Uri parsed = Uri.parse(url);
    if (!parsed.hasScheme || parsed.host.isEmpty) {
      return null;
    }
    var normalized = parsed.toString();
    if (normalized.endsWith('/')) {
      normalized = normalized.substring(0, normalized.length - 1);
    }
    return normalized;
  } on Object catch (_) {
    return null;
  }
}

EmbedMedia? galleryMediaForEmbed(Embed embed) {
  if (isValidEmbedMedia(embed.image)) {
    return embed.image;
  }
  if (isValidEmbedMedia(embed.thumbnail)) {
    return embed.thumbnail;
  }
  return null;
}

class EmbedGalleryDisplay {
  const EmbedGalleryDisplay({
    required this.galleryImages,
    required this.showGallery,
  });

  final List<EmbedMedia> galleryImages;
  final bool showGallery;
}

class _EmbedListRenderMetadata {
  const _EmbedListRenderMetadata({
    required this.primaryIndexByEmbedIndex,
    required this.galleryImagesByPrimaryIndex,
  });

  final List<int> primaryIndexByEmbedIndex;
  final Map<int, List<EmbedMedia>> galleryImagesByPrimaryIndex;
}

String? _embedDedupeKey(Embed embed) {
  for (final String? url in <String?>[embed.url, embed.video?.url]) {
    final String? videoId = youtubeVideoIdFromUrl(url);
    if (videoId != null) {
      return 'youtube:$videoId';
    }
  }
  final String? normalized = normalizeEmbedUrl(embed.url);
  if (normalized != null) {
    return normalized;
  }
  return normalizeEmbedUrl(embed.video?.url);
}

int _embedRenderPriority(Embed embed) {
  if (canRenderYouTubeEmbed(embed)) {
    return 2;
  }
  if (isValidEmbedMedia(embed.video)) {
    return 1;
  }
  return 0;
}

_EmbedListRenderMetadata _buildEmbedListRenderMetadata(List<Embed> embedList) {
  final int embedCount = embedList.length;
  final List<String?> keys = List<String?>.filled(embedCount, null);
  final Map<String, int> preferredIndexByKey = <String, int>{};
  for (int index = 0; index < embedCount; index++) {
    final Embed embed = embedList[index];
    final String? key = _embedDedupeKey(embed);
    keys[index] = key;
    if (key == null) {
      continue;
    }
    final int? existing = preferredIndexByKey[key];
    if (existing == null ||
        _embedRenderPriority(embed) >
            _embedRenderPriority(embedList[existing])) {
      preferredIndexByKey[key] = index;
    }
  }
  final List<int> primaryIndexByEmbedIndex = List<int>.generate(
    embedCount,
    (int index) {
      final String? key = keys[index];
      if (key == null) {
        return index;
      }
      return preferredIndexByKey[key] ?? index;
    },
    growable: false,
  );
  final Map<int, List<EmbedMedia>> galleryImagesByPrimaryIndex =
      <int, List<EmbedMedia>>{};
  final Map<int, Set<String>> seenMediaKeysByPrimaryIndex = <int, Set<String>>{};
  void tryAddGalleryMedia(int primaryIndex, EmbedMedia? media) {
    if (!isValidEmbedMedia(media)) {
      return;
    }
    final List<EmbedMedia> images = galleryImagesByPrimaryIndex.putIfAbsent(
      primaryIndex,
      () => <EmbedMedia>[],
    );
    if (images.length >= kMaxEmbedGalleryMedia) {
      return;
    }
    final Set<String> seenMediaKeys = seenMediaKeysByPrimaryIndex.putIfAbsent(
      primaryIndex,
      () => <String>{},
    );
    final String mediaKey = embedMediaEffectiveUrl(media!);
    if (seenMediaKeys.contains(mediaKey)) {
      return;
    }
    seenMediaKeys.add(mediaKey);
    images.add(media);
  }

  for (int index = 0; index < embedCount; index++) {
    if (keys[index] == null) {
      continue;
    }
    tryAddGalleryMedia(
      primaryIndexByEmbedIndex[index],
      galleryMediaForEmbed(embedList[index]),
    );
  }
  return _EmbedListRenderMetadata(
    primaryIndexByEmbedIndex: primaryIndexByEmbedIndex,
    galleryImagesByPrimaryIndex: galleryImagesByPrimaryIndex,
  );
}

class EmbedGalleryIndex {
  EmbedGalleryIndex(List<Embed> embedList)
    : _metadata = _buildEmbedListRenderMetadata(embedList);

  final _EmbedListRenderMetadata _metadata;

  bool isDuplicateAt(int embedIndex) {
    if (embedIndex < 0 ||
        embedIndex >= _metadata.primaryIndexByEmbedIndex.length) {
      return false;
    }
    return _metadata.primaryIndexByEmbedIndex[embedIndex] < embedIndex;
  }

  List<EmbedMedia> galleryImagesAt(int embedIndex) {
    if (embedIndex < 0 ||
        embedIndex >= _metadata.primaryIndexByEmbedIndex.length) {
      return const <EmbedMedia>[];
    }
    return List<EmbedMedia>.unmodifiable(
      _metadata.galleryImagesByPrimaryIndex[embedIndex] ??
          const <EmbedMedia>[],
    );
  }

  EmbedGalleryDisplay resolveDisplay({
    required int embedIndex,
    required bool hasAnyMedia,
  }) {
    final List<EmbedMedia> galleryImages = galleryImagesAt(embedIndex);
    return EmbedGalleryDisplay(
      galleryImages: galleryImages,
      showGallery: shouldShowEmbedGallery(
        galleryImages: galleryImages,
        hasAnyMedia: hasAnyMedia,
      ),
    );
  }
}

bool shouldShowEmbedGallery({
  required List<EmbedMedia> galleryImages,
  required bool hasAnyMedia,
}) {
  return galleryImages.length > 1 || (!hasAnyMedia && galleryImages.isNotEmpty);
}

String deriveFilenameFromUrl(String url) {
  try {
    final Uri parsed = Uri.parse(url);
    final String filename = parsed.pathSegments.isNotEmpty
        ? parsed.pathSegments.last
        : '';
    if (filename.isNotEmpty) {
      return filename;
    }
  } on Object catch (_) {}
  return 'embed-media';
}

String embedAudioAttachmentFilename({
  required Embed embed,
  required EmbedMedia audio,
}) {
  final String urlFilename = deriveFilenameFromUrl(
    embedMediaEffectiveUrl(audio),
  );
  final String? title = embed.title?.trim();
  if (title != null && title.isNotEmpty) {
    final int dotIndex = urlFilename.lastIndexOf('.');
    if (dotIndex > 0 && !title.contains('.')) {
      return '$title${urlFilename.substring(dotIndex)}';
    }
    return title;
  }
  return urlFilename;
}

Attachment attachmentFromEmbedAudio({
  required Embed embed,
  required EmbedMedia audio,
  int? embedIndex,
}) {
  final String playbackUrl = embedMediaEffectiveUrl(audio);
  final String idPrefix = embedIndex?.toString() ?? 'embed';
  return Attachment(
    id: '$idPrefix-audio',
    filename: embedAudioAttachmentFilename(embed: embed, audio: audio),
    title: embed.title,
    url: playbackUrl,
    proxyUrl: audio.proxyUrl ?? audio.url,
    contentType: audio.contentType,
    duration: audio.duration,
    flags: audio.flags,
    contentHash: audio.contentHash,
    nsfw: embed.nsfw,
  );
}

List<Attachment> buildGalleryAttachments({
  required List<EmbedMedia> images,
  required Embed embed,
  int? embedIndex,
}) {
  final String idPrefix = embedIndex?.toString() ?? 'embed';
  return images
      .asMap()
      .entries
      .map(
        (MapEntry<int, EmbedMedia> entry) => Attachment(
          id: '$idPrefix-gallery-${entry.key}',
          filename: deriveFilenameFromUrl(embedMediaEffectiveUrl(entry.value)),
          title: embed.title,
          url: embedMediaEffectiveUrl(entry.value),
          proxyUrl: entry.value.proxyUrl ?? entry.value.url,
          width: entry.value.width,
          height: entry.value.height,
          contentType: entry.value.contentType,
          flags: entry.value.flags,
          nsfw: embed.nsfw,
        ),
      )
      .toList();
}
