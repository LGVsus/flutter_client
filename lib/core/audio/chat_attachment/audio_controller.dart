import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:fluxer_app/core/api/attachment_request_auth.dart';
import 'package:fluxer_app/core/audio/chat_attachment/audio_binding.dart';
import 'package:fluxer_app/core/audio/chat_attachment/audio_playback.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';

class ChatAttachmentAudioController extends ChangeNotifier {
  factory ChatAttachmentAudioController({
    required String sourceUrl,
    String? sourceKey,
    required Attachment attachment,
    required String Function() title,
    Future<String?> Function()? localSourceResolver,
  }) {
    final String key = sourceKey ?? sourceUrl;
    final ChatAttachmentAudioController? existing = _controllers[key];
    if (existing != null && !existing._disposed) {
      existing
        .._attachment = attachment
        .._title = title
        .._localSourceResolver = localSourceResolver;
      return existing;
    }
    final ChatAttachmentAudioController controller =
        ChatAttachmentAudioController._(
          sourceUrl: sourceUrl,
          sourceKey: key,
          attachment: attachment,
          title: title,
          localSourceResolver: localSourceResolver,
        );
    _controllers[key] = controller;
    return controller;
  }

  ChatAttachmentAudioController._({
    required this.sourceUrl,
    required this.sourceKey,
    required Attachment attachment,
    required String Function() title,
    Future<String?> Function()? localSourceResolver,
  }) : _attachment = attachment,
       _title = title,
       _localSourceResolver = localSourceResolver {
    _binding = ChatAttachmentAudioBinding(
      hostId: sourceKey,
      pausePlayback: pause,
      resumePlayback: resume,
      seekPlayback: _seekFromMediaSession,
      stopPlayback: stop,
    );
    _sessionReporter = ChatAttachmentAudioSessionReporter(
      binding: _binding,
      attachment: () => _attachment,
      title: () => _title(),
      totalDuration: () => _mediaSessionTotalDuration,
      playbackRate: () => _playbackRate,
      position: position,
    );
  }

  static const Duration _kSeekTimeout = Duration(seconds: 8);
  static const Duration _kOrphanReleaseDelay = Duration(minutes: 5);
  static const List<double> _kPlaybackRates = <double>[1, 1.25, 1.5, 2];

  static final Map<String, ChatAttachmentAudioController> _controllers =
      <String, ChatAttachmentAudioController>{};

  @visibleForTesting
  static bool debugContainsSource(String sourceUrl) =>
      _controllers.containsKey(sourceUrl);

  @visibleForTesting
  static void resetForTest() {
    final List<ChatAttachmentAudioController> controllers = _controllers.values
        .toList(growable: false);
    _controllers.clear();
    for (final ChatAttachmentAudioController controller in controllers) {
      controller._discard();
    }
  }

  final String sourceUrl;
  final String sourceKey;
  Attachment _attachment;
  String Function() _title;
  Future<String?> Function()? _localSourceResolver;

  late final ChatAttachmentAudioBinding _binding;
  late final ChatAttachmentAudioSessionReporter _sessionReporter;
  final ChatAttachmentAudioPosition position = ChatAttachmentAudioPosition();

  AudioPlayer? _player;
  StreamSubscription<PlayerState>? _playerStateSubscription;
  StreamSubscription<void>? _playerCompleteSubscription;
  StreamSubscription<Duration>? _positionSubscription;
  StreamSubscription<Duration>? _durationSubscription;
  StreamSubscription<AudioEvent>? _playerErrorSubscription;
  AttachmentFileTokenUrl? _preparedSource;

  bool _isPlaying = false;
  bool _isLoading = false;
  bool _hasPreparedSource = false;
  bool _hasLocalSource = false;
  bool _hasStarted = false;
  bool _playbackFinished = false;
  bool _disposed = false;
  Timer? _orphanReleaseTimer;
  Duration _duration = Duration.zero;
  double _volume = 1;
  bool _isMuted = false;
  double _playbackRate = 1;

  bool get isPlaying => _isPlaying;
  bool get isLoading => _isLoading;
  bool get hasStarted => _hasStarted;
  Duration get duration => _duration;
  double get volume => _volume;
  bool get isMuted => _isMuted;
  double get playbackRate => _playbackRate;

  Duration get _mediaSessionTotalDuration {
    if (_duration > Duration.zero) {
      return _duration;
    }
    final int? attachmentDuration = _attachment.duration;
    if (attachmentDuration != null && attachmentDuration > 0) {
      return Duration(milliseconds: attachmentDuration);
    }
    return Duration.zero;
  }

  bool get _isAtEndOfTrack =>
      _duration > Duration.zero && position.value >= _duration;

  void detach() {
    if (_disposed) {
      return;
    }
    if (hasListeners || _isPlaying || _isLoading) {
      return;
    }
    _removeFromRegistry();
    _discard();
  }

  bool get _hasPlayableSource =>
      sourceUrl.isNotEmpty || _localSourceResolver != null;

  Future<bool> togglePlayback() async {
    if (_disposed || _isLoading || !_hasPlayableSource) {
      return true;
    }
    if (_isPlaying) {
      await pause();
      return true;
    }
    _orphanReleaseTimer?.cancel();
    _hasStarted = true;
    _isLoading = true;
    _notify();
    try {
      final AudioPlayer player = _ensurePlayer();
      if (_playbackFinished || _isAtEndOfTrack) {
        await _replayFromStart(player);
        _sessionReporter.sync(playing: true);
        return true;
      }
      if (!_hasPreparedSource) {
        _sessionReporter.sync(playing: false, loading: true);
        await _setSource(player);
      } else {
        await _renewExpiredSource(player);
      }
      await player.resume();
      _sessionReporter.sync(playing: true);
      return true;
    } on Object {
      scheduleMicrotask(_releaseIfOrphaned);
      return _hasPreparedSource;
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  Future<void> pause() async {
    if (_disposed) {
      return;
    }
    _isPlaying = false;
    _sessionReporter.sync(playing: false);
    _notify();
    await _player?.pause();
    if (!hasListeners && !_disposed) {
      _orphanReleaseTimer?.cancel();
      _orphanReleaseTimer = Timer(_kOrphanReleaseDelay, _releaseIfOrphaned);
    }
  }

  Future<void> resume() async {
    if (_disposed || _isLoading || !_hasPlayableSource) {
      return;
    }
    _orphanReleaseTimer?.cancel();
    final AudioPlayer player = _ensurePlayer();
    if (_playbackFinished || _isAtEndOfTrack) {
      await _replayFromStart(player);
      return;
    }
    if (!_hasPreparedSource) {
      await _setSource(player);
    } else {
      await _renewExpiredSource(player);
    }
    await player.resume();
  }

  Future<void> stop() async {
    await _player?.stop();
    if (_disposed) {
      return;
    }
    _isPlaying = false;
    _playbackFinished = false;
    _hasPreparedSource = false;
    _hasLocalSource = false;
    _preparedSource = null;
    _hasStarted = false;
    position.value = Duration.zero;
    _notify();
    if (!hasListeners) {
      _removeFromRegistry();
      _discard();
    }
  }

  Future<void> seekToRelativePosition(double relative) async {
    if (_duration <= Duration.zero) {
      return;
    }
    final double normalized = relative.clamp(0, 1);
    final int targetMilliseconds = (_duration.inMilliseconds * normalized)
        .round();
    final Duration target = Duration(milliseconds: targetMilliseconds);
    final AudioPlayer player = _ensurePlayer();
    if (_playbackFinished) {
      await _prepareFromStart(player);
    }
    if (!_hasPreparedSource) {
      return;
    }
    if (_hasExpiredSource) {
      await _setSource(player);
    }
    final bool seeked = await _safeSeek(player, target);
    if (!seeked) {
      await _setSource(player);
      await _safeSeek(player, target);
    }
    if (_disposed) {
      return;
    }
    position.value = target;
    _playbackFinished = false;
    _sessionReporter.sync(playing: _isPlaying);
    _notify();
  }

  Future<void> setVolume(double value) async {
    final double clamped = value.clamp(0, 1);
    _volume = clamped;
    if (clamped > 0) {
      _isMuted = false;
    }
    _notify();
    await _player?.setVolume(_isMuted ? 0 : clamped);
  }

  Future<void> cyclePlaybackRate() async {
    final int index = _kPlaybackRates.indexOf(_playbackRate);
    final int nextIndex = index < 0 || index == _kPlaybackRates.length - 1
        ? 0
        : index + 1;
    final double nextRate = _kPlaybackRates[nextIndex];
    _playbackRate = nextRate;
    _notify();
    await _player?.setPlaybackRate(nextRate);
    if (_binding.isActive) {
      _sessionReporter.sync(playing: _isPlaying);
    }
  }

  Future<void> _seekFromMediaSession(Duration target) async {
    if (_duration <= Duration.zero) {
      return;
    }
    final double relative = target.inMilliseconds / _duration.inMilliseconds;
    await seekToRelativePosition(relative);
  }

  Future<void> _prepareFromStart(AudioPlayer player) async {
    _playbackFinished = false;
    if (!_hasPreparedSource || _hasExpiredSource) {
      await _setSource(player);
    } else {
      final bool seeked = await _safeSeek(player, Duration.zero);
      if (!seeked) {
        await _setSource(player);
      }
    }
    if (!_disposed) {
      position.value = Duration.zero;
    }
  }

  bool get _hasExpiredSource =>
      !_hasLocalSource && !(_preparedSource?.isFresh ?? true);

  Future<void> _setSource(AudioPlayer player) async {
    final String? localPath = await _localSourceResolver?.call();
    if (localPath != null && localPath.isNotEmpty) {
      await player.setSource(DeviceFileSource(localPath));
      _preparedSource = null;
      _hasLocalSource = true;
      _hasPreparedSource = true;
      return;
    }
    if (sourceUrl.isEmpty) {
      throw StateError('Attachment audio has no playable source');
    }
    final AttachmentFileTokenUrl source =
        await AttachmentRequestAuth.fileTokenSource(sourceUrl);
    await player.setSourceUrl(source.url);
    _preparedSource = source;
    _hasLocalSource = false;
    _hasPreparedSource = true;
  }

  Future<void> _renewExpiredSource(AudioPlayer player) async {
    if (!_hasPreparedSource || !_hasExpiredSource) {
      return;
    }
    final Duration resumeAt = position.value;
    await _setSource(player);
    if (resumeAt > Duration.zero) {
      await _safeSeek(player, resumeAt);
    }
  }

  Future<void> _recoverFromPlayerError(AudioPlayer player) async {
    if (_disposed || !_hasExpiredSource) {
      return;
    }
    final bool wasPlaying = _isPlaying;
    await _renewExpiredSource(player);
    if (wasPlaying && !_disposed) {
      await player.resume();
    }
  }

  Future<void> _replayFromStart(AudioPlayer player) async {
    await _prepareFromStart(player);
    await player.resume();
  }

  Future<bool> _safeSeek(AudioPlayer player, Duration target) async {
    try {
      await player.seek(target).timeout(_kSeekTimeout);
      return true;
    } on Object {
      return false;
    }
  }

  AudioPlayer _ensurePlayer() {
    final AudioPlayer? existingPlayer = _player;
    if (existingPlayer != null) {
      return existingPlayer;
    }
    final AudioPlayer player = AudioPlayer();
    _player = player;
    unawaited(player.setReleaseMode(ReleaseMode.stop));
    unawaited(player.setVolume(_isMuted ? 0 : _volume));
    unawaited(player.setPlaybackRate(_playbackRate));
    _playerStateSubscription = player.onPlayerStateChanged.listen((
      PlayerState playerState,
    ) {
      if (_disposed) {
        return;
      }
      _isPlaying = playerState == PlayerState.playing;
      _notify();
      _sessionReporter.sync(playing: _isPlaying);
    });
    _playerCompleteSubscription = player.onPlayerComplete.listen((_) {
      if (_disposed) {
        return;
      }
      final Duration endPosition = _duration > Duration.zero
          ? _duration
          : Duration.zero;
      _isPlaying = false;
      _playbackFinished = true;
      if (endPosition > Duration.zero) {
        position.value = endPosition;
      }
      _sessionReporter.sync(playing: false, completed: true);
      _notify();
      if (!hasListeners) {
        _removeFromRegistry();
        _discard();
      }
    });
    _positionSubscription = player.onPositionChanged.listen((
      Duration nextPosition,
    ) {
      if (_disposed) {
        return;
      }
      position.value = nextPosition;
      if (_isPlaying) {
        _sessionReporter.syncPositionIfDue(playing: true);
      }
    });
    _durationSubscription = player.onDurationChanged.listen((
      Duration duration,
    ) {
      if (_disposed) {
        return;
      }
      _duration = duration;
      _notify();
      if (_binding.isActive) {
        _sessionReporter.sync(playing: _isPlaying);
      }
    });
    _playerErrorSubscription = player.eventStream.listen(
      null,
      onError: (Object _) => unawaited(_recoverFromPlayerError(player)),
    );
    return player;
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  void _releaseIfOrphaned() {
    if (_disposed || hasListeners || _isPlaying || _isLoading) {
      return;
    }
    _removeFromRegistry();
    _discard();
  }

  void _removeFromRegistry() {
    if (_controllers[sourceKey] == this) {
      _controllers.remove(sourceKey);
    }
  }

  void _discard() {
    if (_disposed) {
      return;
    }
    _disposed = true;
    _orphanReleaseTimer?.cancel();
    _binding.release();
    position.dispose();
    unawaited(_playerStateSubscription?.cancel());
    unawaited(_playerCompleteSubscription?.cancel());
    unawaited(_positionSubscription?.cancel());
    unawaited(_durationSubscription?.cancel());
    unawaited(_playerErrorSubscription?.cancel());
    unawaited(_player?.dispose());
    super.dispose();
  }

  @visibleForTesting
  void debugSetPlaying() {
    _isPlaying = true;
    _hasStarted = true;
  }
}
