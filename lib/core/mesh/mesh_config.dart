// ignore_for_file: do_not_use_environment

abstract final class MeshConfig {
  static const String _relayUrlValue = String.fromEnvironment('MESH_RELAY_URL');
  static const String _registrationSecretValue = String.fromEnvironment(
    'MESH_REGISTRATION_SECRET',
  );
  static const String _stunUrlsValue = String.fromEnvironment(
    'MESH_STUN_URLS',
    defaultValue: 'stun:stun.l.google.com:19302',
  );

  static String get relayUrl => _relayUrlValue.trim();

  static String get registrationSecret => _registrationSecretValue.trim();

  static bool get isConfigured => relayUrl.isNotEmpty;

  /// ICE servers for the content plane's WebRTC data channels.
  static List<Map<String, Object?>> get iceServers {
    final List<String> urls = <String>[
      for (final String url in _stunUrlsValue.split(','))
        if (url.trim().isNotEmpty) url.trim(),
    ];
    if (urls.isEmpty) {
      return const <Map<String, Object?>>[];
    }
    return <Map<String, Object?>>[
      <String, Object?>{'urls': urls.length == 1 ? urls.single : urls},
    ];
  }
}
