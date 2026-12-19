// ignore_for_file: do_not_use_environment

abstract final class MeshConfig {
  static const String _relayUrlValue = String.fromEnvironment(
    'MESH_RELAY_URL',
  );
  static const String _registrationSecretValue = String.fromEnvironment(
    'MESH_REGISTRATION_SECRET',
  );

  static String get relayUrl => _relayUrlValue.trim();

  static String get registrationSecret => _registrationSecretValue.trim();

  static bool get isConfigured => relayUrl.isNotEmpty;
}
