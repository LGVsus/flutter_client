// ignore_for_file: unused_import

library livekit_ffi;

import "dart:async";
import "dart:convert";
import "dart:ffi";
import "dart:io" show Platform, File, Directory;
import "dart:isolate";
import "dart:typed_data";

import "package:ffi/ffi.dart";

import "uniffi_runtime.dart";
export "uniffi_runtime.dart";
import "livekit_common.dart";
import "livekit_datatrack.dart";
import "livekit_telemetry.dart";

class ApiCredentials {
  final String key;
  final String secret;
  ApiCredentials({required this.key, required this.secret});
}

class FfiConverterApiCredentials {
  static ApiCredentials lift(RustBuffer buf) {
    return FfiConverterApiCredentials.read(buf.asUint8List()).value;
  }

  static LiftRetVal<ApiCredentials> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final key_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final key = key_lifted.value;
    new_offset += key_lifted.bytesRead;
    final secret_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final secret = secret_lifted.value;
    new_offset += secret_lifted.bytesRead;
    return LiftRetVal(
      ApiCredentials(key: key, secret: secret),
      new_offset - buf.offsetInBytes,
    );
  }

  static RustBuffer lower(ApiCredentials value) {
    final total_length =
        FfiConverterString.allocationSize(value.key) +
        FfiConverterString.allocationSize(value.secret) +
        0;
    final buf = Uint8List(total_length);
    write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(ApiCredentials value, Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    new_offset += FfiConverterString.write(
      value.key,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterString.write(
      value.secret,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset - buf.offsetInBytes;
  }

  static int allocationSize(ApiCredentials value) {
    return FfiConverterString.allocationSize(value.key) +
        FfiConverterString.allocationSize(value.secret) +
        0;
  }
}

class Claims {
  final int exp;
  final String iss;
  final int nbf;
  final String sub;
  final String name;
  final String kind;
  final VideoGrants video;
  final SipGrants sip;
  final InferenceGrants inference;
  final ObservabilityGrants observability;
  final String sha256;
  final String metadata;
  final Map<String, String> attributes;
  final RoomConfiguration? roomConfiguration;
  Claims({
    required this.exp,
    required this.iss,
    required this.nbf,
    required this.sub,
    required this.name,
    required this.kind,
    required this.video,
    required this.sip,
    required this.inference,
    required this.observability,
    required this.sha256,
    required this.metadata,
    required this.attributes,
    this.roomConfiguration,
  });
}

class FfiConverterClaims {
  static Claims lift(RustBuffer buf) {
    return FfiConverterClaims.read(buf.asUint8List()).value;
  }

  static LiftRetVal<Claims> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final exp_lifted = FfiConverterUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final exp = exp_lifted.value;
    new_offset += exp_lifted.bytesRead;
    final iss_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final iss = iss_lifted.value;
    new_offset += iss_lifted.bytesRead;
    final nbf_lifted = FfiConverterUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final nbf = nbf_lifted.value;
    new_offset += nbf_lifted.bytesRead;
    final sub_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final sub = sub_lifted.value;
    new_offset += sub_lifted.bytesRead;
    final name_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final name = name_lifted.value;
    new_offset += name_lifted.bytesRead;
    final kind_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final kind = kind_lifted.value;
    new_offset += kind_lifted.bytesRead;
    final video_lifted = FfiConverterVideoGrants.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final video = video_lifted.value;
    new_offset += video_lifted.bytesRead;
    final sip_lifted = FfiConverterSIPGrants.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final sip = sip_lifted.value;
    new_offset += sip_lifted.bytesRead;
    final inference_lifted = FfiConverterInferenceGrants.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final inference = inference_lifted.value;
    new_offset += inference_lifted.bytesRead;
    final observability_lifted = FfiConverterObservabilityGrants.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final observability = observability_lifted.value;
    new_offset += observability_lifted.bytesRead;
    final sha256_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final sha256 = sha256_lifted.value;
    new_offset += sha256_lifted.bytesRead;
    final metadata_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final metadata = metadata_lifted.value;
    new_offset += metadata_lifted.bytesRead;
    final attributes_lifted = FfiConverterMapStringToString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final attributes = attributes_lifted.value;
    new_offset += attributes_lifted.bytesRead;
    final roomConfiguration_lifted = FfiConverterOptionalRoomConfiguration.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final roomConfiguration = roomConfiguration_lifted.value;
    new_offset += roomConfiguration_lifted.bytesRead;
    return LiftRetVal(
      Claims(
        exp: exp,
        iss: iss,
        nbf: nbf,
        sub: sub,
        name: name,
        kind: kind,
        video: video,
        sip: sip,
        inference: inference,
        observability: observability,
        sha256: sha256,
        metadata: metadata,
        attributes: attributes,
        roomConfiguration: roomConfiguration,
      ),
      new_offset - buf.offsetInBytes,
    );
  }

  static RustBuffer lower(Claims value) {
    final total_length =
        FfiConverterUInt64.allocationSize(value.exp) +
        FfiConverterString.allocationSize(value.iss) +
        FfiConverterUInt64.allocationSize(value.nbf) +
        FfiConverterString.allocationSize(value.sub) +
        FfiConverterString.allocationSize(value.name) +
        FfiConverterString.allocationSize(value.kind) +
        FfiConverterVideoGrants.allocationSize(value.video) +
        FfiConverterSIPGrants.allocationSize(value.sip) +
        FfiConverterInferenceGrants.allocationSize(value.inference) +
        FfiConverterObservabilityGrants.allocationSize(value.observability) +
        FfiConverterString.allocationSize(value.sha256) +
        FfiConverterString.allocationSize(value.metadata) +
        FfiConverterMapStringToString.allocationSize(value.attributes) +
        FfiConverterOptionalRoomConfiguration.allocationSize(
          value.roomConfiguration,
        ) +
        0;
    final buf = Uint8List(total_length);
    write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(Claims value, Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    new_offset += FfiConverterUInt64.write(
      value.exp,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterString.write(
      value.iss,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterUInt64.write(
      value.nbf,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterString.write(
      value.sub,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterString.write(
      value.name,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterString.write(
      value.kind,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterVideoGrants.write(
      value.video,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterSIPGrants.write(
      value.sip,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterInferenceGrants.write(
      value.inference,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterObservabilityGrants.write(
      value.observability,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterString.write(
      value.sha256,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterString.write(
      value.metadata,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterMapStringToString.write(
      value.attributes,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalRoomConfiguration.write(
      value.roomConfiguration,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset - buf.offsetInBytes;
  }

  static int allocationSize(Claims value) {
    return FfiConverterUInt64.allocationSize(value.exp) +
        FfiConverterString.allocationSize(value.iss) +
        FfiConverterUInt64.allocationSize(value.nbf) +
        FfiConverterString.allocationSize(value.sub) +
        FfiConverterString.allocationSize(value.name) +
        FfiConverterString.allocationSize(value.kind) +
        FfiConverterVideoGrants.allocationSize(value.video) +
        FfiConverterSIPGrants.allocationSize(value.sip) +
        FfiConverterInferenceGrants.allocationSize(value.inference) +
        FfiConverterObservabilityGrants.allocationSize(value.observability) +
        FfiConverterString.allocationSize(value.sha256) +
        FfiConverterString.allocationSize(value.metadata) +
        FfiConverterMapStringToString.allocationSize(value.attributes) +
        FfiConverterOptionalRoomConfiguration.allocationSize(
          value.roomConfiguration,
        ) +
        0;
  }
}

class InferenceGrants {
  final bool perform;
  InferenceGrants({required this.perform});
}

class FfiConverterInferenceGrants {
  static InferenceGrants lift(RustBuffer buf) {
    return FfiConverterInferenceGrants.read(buf.asUint8List()).value;
  }

  static LiftRetVal<InferenceGrants> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final perform_lifted = FfiConverterBool.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final perform = perform_lifted.value;
    new_offset += perform_lifted.bytesRead;
    return LiftRetVal(
      InferenceGrants(perform: perform),
      new_offset - buf.offsetInBytes,
    );
  }

  static RustBuffer lower(InferenceGrants value) {
    final total_length = FfiConverterBool.allocationSize(value.perform) + 0;
    final buf = Uint8List(total_length);
    write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(InferenceGrants value, Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    new_offset += FfiConverterBool.write(
      value.perform,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset - buf.offsetInBytes;
  }

  static int allocationSize(InferenceGrants value) {
    return FfiConverterBool.allocationSize(value.perform) + 0;
  }
}

class ObservabilityGrants {
  final bool write;
  ObservabilityGrants({required this.write});
}

class FfiConverterObservabilityGrants {
  static ObservabilityGrants lift(RustBuffer buf) {
    return FfiConverterObservabilityGrants.read(buf.asUint8List()).value;
  }

  static LiftRetVal<ObservabilityGrants> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final write_lifted = FfiConverterBool.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final write = write_lifted.value;
    new_offset += write_lifted.bytesRead;
    return LiftRetVal(
      ObservabilityGrants(write: write),
      new_offset - buf.offsetInBytes,
    );
  }

  static RustBuffer lower(ObservabilityGrants value) {
    final total_length = FfiConverterBool.allocationSize(value.write) + 0;
    final buf = Uint8List(total_length);
    write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(ObservabilityGrants value, Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    new_offset += FfiConverterBool.write(
      value.write,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset - buf.offsetInBytes;
  }

  static int allocationSize(ObservabilityGrants value) {
    return FfiConverterBool.allocationSize(value.write) + 0;
  }
}

class RoomAgentDispatch {
  final String agentName;
  final String metadata;
  final int restartPolicy;
  final String deployment;
  final Map<String, String> attributes;
  final String threadId;
  RoomAgentDispatch({
    required this.agentName,
    required this.metadata,
    required this.restartPolicy,
    required this.deployment,
    required this.attributes,
    required this.threadId,
  });
}

class FfiConverterRoomAgentDispatch {
  static RoomAgentDispatch lift(RustBuffer buf) {
    return FfiConverterRoomAgentDispatch.read(buf.asUint8List()).value;
  }

  static LiftRetVal<RoomAgentDispatch> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final agentName_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final agentName = agentName_lifted.value;
    new_offset += agentName_lifted.bytesRead;
    final metadata_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final metadata = metadata_lifted.value;
    new_offset += metadata_lifted.bytesRead;
    final restartPolicy_lifted = FfiConverterInt32.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final restartPolicy = restartPolicy_lifted.value;
    new_offset += restartPolicy_lifted.bytesRead;
    final deployment_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final deployment = deployment_lifted.value;
    new_offset += deployment_lifted.bytesRead;
    final attributes_lifted = FfiConverterMapStringToString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final attributes = attributes_lifted.value;
    new_offset += attributes_lifted.bytesRead;
    final threadId_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final threadId = threadId_lifted.value;
    new_offset += threadId_lifted.bytesRead;
    return LiftRetVal(
      RoomAgentDispatch(
        agentName: agentName,
        metadata: metadata,
        restartPolicy: restartPolicy,
        deployment: deployment,
        attributes: attributes,
        threadId: threadId,
      ),
      new_offset - buf.offsetInBytes,
    );
  }

  static RustBuffer lower(RoomAgentDispatch value) {
    final total_length =
        FfiConverterString.allocationSize(value.agentName) +
        FfiConverterString.allocationSize(value.metadata) +
        FfiConverterInt32.allocationSize(value.restartPolicy) +
        FfiConverterString.allocationSize(value.deployment) +
        FfiConverterMapStringToString.allocationSize(value.attributes) +
        FfiConverterString.allocationSize(value.threadId) +
        0;
    final buf = Uint8List(total_length);
    write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(RoomAgentDispatch value, Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    new_offset += FfiConverterString.write(
      value.agentName,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterString.write(
      value.metadata,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterInt32.write(
      value.restartPolicy,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterString.write(
      value.deployment,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterMapStringToString.write(
      value.attributes,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterString.write(
      value.threadId,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset - buf.offsetInBytes;
  }

  static int allocationSize(RoomAgentDispatch value) {
    return FfiConverterString.allocationSize(value.agentName) +
        FfiConverterString.allocationSize(value.metadata) +
        FfiConverterInt32.allocationSize(value.restartPolicy) +
        FfiConverterString.allocationSize(value.deployment) +
        FfiConverterMapStringToString.allocationSize(value.attributes) +
        FfiConverterString.allocationSize(value.threadId) +
        0;
  }
}

class RoomConfiguration {
  final String name;
  final int emptyTimeout;
  final int departureTimeout;
  final int maxParticipants;
  final String metadata;
  final int minPlayoutDelay;
  final int maxPlayoutDelay;
  final bool syncStreams;
  final List<RoomAgentDispatch> agents;
  RoomConfiguration({
    required this.name,
    required this.emptyTimeout,
    required this.departureTimeout,
    required this.maxParticipants,
    required this.metadata,
    required this.minPlayoutDelay,
    required this.maxPlayoutDelay,
    required this.syncStreams,
    required this.agents,
  });
}

class FfiConverterRoomConfiguration {
  static RoomConfiguration lift(RustBuffer buf) {
    return FfiConverterRoomConfiguration.read(buf.asUint8List()).value;
  }

  static LiftRetVal<RoomConfiguration> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final name_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final name = name_lifted.value;
    new_offset += name_lifted.bytesRead;
    final emptyTimeout_lifted = FfiConverterUInt32.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final emptyTimeout = emptyTimeout_lifted.value;
    new_offset += emptyTimeout_lifted.bytesRead;
    final departureTimeout_lifted = FfiConverterUInt32.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final departureTimeout = departureTimeout_lifted.value;
    new_offset += departureTimeout_lifted.bytesRead;
    final maxParticipants_lifted = FfiConverterUInt32.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final maxParticipants = maxParticipants_lifted.value;
    new_offset += maxParticipants_lifted.bytesRead;
    final metadata_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final metadata = metadata_lifted.value;
    new_offset += metadata_lifted.bytesRead;
    final minPlayoutDelay_lifted = FfiConverterUInt32.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final minPlayoutDelay = minPlayoutDelay_lifted.value;
    new_offset += minPlayoutDelay_lifted.bytesRead;
    final maxPlayoutDelay_lifted = FfiConverterUInt32.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final maxPlayoutDelay = maxPlayoutDelay_lifted.value;
    new_offset += maxPlayoutDelay_lifted.bytesRead;
    final syncStreams_lifted = FfiConverterBool.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final syncStreams = syncStreams_lifted.value;
    new_offset += syncStreams_lifted.bytesRead;
    final agents_lifted = FfiConverterSequenceRoomAgentDispatch.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final agents = agents_lifted.value;
    new_offset += agents_lifted.bytesRead;
    return LiftRetVal(
      RoomConfiguration(
        name: name,
        emptyTimeout: emptyTimeout,
        departureTimeout: departureTimeout,
        maxParticipants: maxParticipants,
        metadata: metadata,
        minPlayoutDelay: minPlayoutDelay,
        maxPlayoutDelay: maxPlayoutDelay,
        syncStreams: syncStreams,
        agents: agents,
      ),
      new_offset - buf.offsetInBytes,
    );
  }

  static RustBuffer lower(RoomConfiguration value) {
    final total_length =
        FfiConverterString.allocationSize(value.name) +
        FfiConverterUInt32.allocationSize(value.emptyTimeout) +
        FfiConverterUInt32.allocationSize(value.departureTimeout) +
        FfiConverterUInt32.allocationSize(value.maxParticipants) +
        FfiConverterString.allocationSize(value.metadata) +
        FfiConverterUInt32.allocationSize(value.minPlayoutDelay) +
        FfiConverterUInt32.allocationSize(value.maxPlayoutDelay) +
        FfiConverterBool.allocationSize(value.syncStreams) +
        FfiConverterSequenceRoomAgentDispatch.allocationSize(value.agents) +
        0;
    final buf = Uint8List(total_length);
    write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(RoomConfiguration value, Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    new_offset += FfiConverterString.write(
      value.name,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterUInt32.write(
      value.emptyTimeout,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterUInt32.write(
      value.departureTimeout,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterUInt32.write(
      value.maxParticipants,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterString.write(
      value.metadata,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterUInt32.write(
      value.minPlayoutDelay,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterUInt32.write(
      value.maxPlayoutDelay,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterBool.write(
      value.syncStreams,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterSequenceRoomAgentDispatch.write(
      value.agents,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset - buf.offsetInBytes;
  }

  static int allocationSize(RoomConfiguration value) {
    return FfiConverterString.allocationSize(value.name) +
        FfiConverterUInt32.allocationSize(value.emptyTimeout) +
        FfiConverterUInt32.allocationSize(value.departureTimeout) +
        FfiConverterUInt32.allocationSize(value.maxParticipants) +
        FfiConverterString.allocationSize(value.metadata) +
        FfiConverterUInt32.allocationSize(value.minPlayoutDelay) +
        FfiConverterUInt32.allocationSize(value.maxPlayoutDelay) +
        FfiConverterBool.allocationSize(value.syncStreams) +
        FfiConverterSequenceRoomAgentDispatch.allocationSize(value.agents) +
        0;
  }
}

class SipGrants {
  final bool admin;
  final bool call;
  SipGrants({required this.admin, required this.call});
}

class FfiConverterSIPGrants {
  static SipGrants lift(RustBuffer buf) {
    return FfiConverterSIPGrants.read(buf.asUint8List()).value;
  }

  static LiftRetVal<SipGrants> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final admin_lifted = FfiConverterBool.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final admin = admin_lifted.value;
    new_offset += admin_lifted.bytesRead;
    final call_lifted = FfiConverterBool.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final call = call_lifted.value;
    new_offset += call_lifted.bytesRead;
    return LiftRetVal(
      SipGrants(admin: admin, call: call),
      new_offset - buf.offsetInBytes,
    );
  }

  static RustBuffer lower(SipGrants value) {
    final total_length =
        FfiConverterBool.allocationSize(value.admin) +
        FfiConverterBool.allocationSize(value.call) +
        0;
    final buf = Uint8List(total_length);
    write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(SipGrants value, Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    new_offset += FfiConverterBool.write(
      value.admin,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterBool.write(
      value.call,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset - buf.offsetInBytes;
  }

  static int allocationSize(SipGrants value) {
    return FfiConverterBool.allocationSize(value.admin) +
        FfiConverterBool.allocationSize(value.call) +
        0;
  }
}

class TokenOptions {
  final Duration? ttl;
  final VideoGrants? videoGrants;
  final SipGrants? sipGrants;
  final InferenceGrants? inferenceGrants;
  final ObservabilityGrants? observabilityGrants;
  final String? identity;
  final String? name;
  final String? kind;
  final String? metadata;
  final Map<String, String>? attributes;
  final String? sha256;
  final RoomConfiguration? roomConfiguration;
  TokenOptions({
    this.ttl = null,
    this.videoGrants = null,
    this.sipGrants = null,
    this.inferenceGrants = null,
    this.observabilityGrants = null,
    this.identity = null,
    this.name = null,
    this.kind = null,
    this.metadata = null,
    this.attributes = null,
    this.sha256 = null,
    this.roomConfiguration = null,
  });
}

class FfiConverterTokenOptions {
  static TokenOptions lift(RustBuffer buf) {
    return FfiConverterTokenOptions.read(buf.asUint8List()).value;
  }

  static LiftRetVal<TokenOptions> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final ttl_lifted = FfiConverterOptionalDuration.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final ttl = ttl_lifted.value;
    new_offset += ttl_lifted.bytesRead;
    final videoGrants_lifted = FfiConverterOptionalVideoGrants.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final videoGrants = videoGrants_lifted.value;
    new_offset += videoGrants_lifted.bytesRead;
    final sipGrants_lifted = FfiConverterOptionalSIPGrants.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final sipGrants = sipGrants_lifted.value;
    new_offset += sipGrants_lifted.bytesRead;
    final inferenceGrants_lifted = FfiConverterOptionalInferenceGrants.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final inferenceGrants = inferenceGrants_lifted.value;
    new_offset += inferenceGrants_lifted.bytesRead;
    final observabilityGrants_lifted =
        FfiConverterOptionalObservabilityGrants.read(
          Uint8List.view(buf.buffer, new_offset),
        );
    final observabilityGrants = observabilityGrants_lifted.value;
    new_offset += observabilityGrants_lifted.bytesRead;
    final identity_lifted = FfiConverterOptionalString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final identity = identity_lifted.value;
    new_offset += identity_lifted.bytesRead;
    final name_lifted = FfiConverterOptionalString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final name = name_lifted.value;
    new_offset += name_lifted.bytesRead;
    final kind_lifted = FfiConverterOptionalString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final kind = kind_lifted.value;
    new_offset += kind_lifted.bytesRead;
    final metadata_lifted = FfiConverterOptionalString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final metadata = metadata_lifted.value;
    new_offset += metadata_lifted.bytesRead;
    final attributes_lifted = FfiConverterOptionalMapStringToString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final attributes = attributes_lifted.value;
    new_offset += attributes_lifted.bytesRead;
    final sha256_lifted = FfiConverterOptionalString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final sha256 = sha256_lifted.value;
    new_offset += sha256_lifted.bytesRead;
    final roomConfiguration_lifted = FfiConverterOptionalRoomConfiguration.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final roomConfiguration = roomConfiguration_lifted.value;
    new_offset += roomConfiguration_lifted.bytesRead;
    return LiftRetVal(
      TokenOptions(
        ttl: ttl,
        videoGrants: videoGrants,
        sipGrants: sipGrants,
        inferenceGrants: inferenceGrants,
        observabilityGrants: observabilityGrants,
        identity: identity,
        name: name,
        kind: kind,
        metadata: metadata,
        attributes: attributes,
        sha256: sha256,
        roomConfiguration: roomConfiguration,
      ),
      new_offset - buf.offsetInBytes,
    );
  }

  static RustBuffer lower(TokenOptions value) {
    final total_length =
        FfiConverterOptionalDuration.allocationSize(value.ttl) +
        FfiConverterOptionalVideoGrants.allocationSize(value.videoGrants) +
        FfiConverterOptionalSIPGrants.allocationSize(value.sipGrants) +
        FfiConverterOptionalInferenceGrants.allocationSize(
          value.inferenceGrants,
        ) +
        FfiConverterOptionalObservabilityGrants.allocationSize(
          value.observabilityGrants,
        ) +
        FfiConverterOptionalString.allocationSize(value.identity) +
        FfiConverterOptionalString.allocationSize(value.name) +
        FfiConverterOptionalString.allocationSize(value.kind) +
        FfiConverterOptionalString.allocationSize(value.metadata) +
        FfiConverterOptionalMapStringToString.allocationSize(value.attributes) +
        FfiConverterOptionalString.allocationSize(value.sha256) +
        FfiConverterOptionalRoomConfiguration.allocationSize(
          value.roomConfiguration,
        ) +
        0;
    final buf = Uint8List(total_length);
    write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(TokenOptions value, Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    new_offset += FfiConverterOptionalDuration.write(
      value.ttl,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalVideoGrants.write(
      value.videoGrants,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalSIPGrants.write(
      value.sipGrants,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalInferenceGrants.write(
      value.inferenceGrants,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalObservabilityGrants.write(
      value.observabilityGrants,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalString.write(
      value.identity,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalString.write(
      value.name,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalString.write(
      value.kind,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalString.write(
      value.metadata,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalMapStringToString.write(
      value.attributes,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalString.write(
      value.sha256,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalRoomConfiguration.write(
      value.roomConfiguration,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset - buf.offsetInBytes;
  }

  static int allocationSize(TokenOptions value) {
    return FfiConverterOptionalDuration.allocationSize(value.ttl) +
        FfiConverterOptionalVideoGrants.allocationSize(value.videoGrants) +
        FfiConverterOptionalSIPGrants.allocationSize(value.sipGrants) +
        FfiConverterOptionalInferenceGrants.allocationSize(
          value.inferenceGrants,
        ) +
        FfiConverterOptionalObservabilityGrants.allocationSize(
          value.observabilityGrants,
        ) +
        FfiConverterOptionalString.allocationSize(value.identity) +
        FfiConverterOptionalString.allocationSize(value.name) +
        FfiConverterOptionalString.allocationSize(value.kind) +
        FfiConverterOptionalString.allocationSize(value.metadata) +
        FfiConverterOptionalMapStringToString.allocationSize(value.attributes) +
        FfiConverterOptionalString.allocationSize(value.sha256) +
        FfiConverterOptionalRoomConfiguration.allocationSize(
          value.roomConfiguration,
        ) +
        0;
  }
}

class VideoGrants {
  final bool roomCreate;
  final bool roomList;
  final bool roomRecord;
  final bool roomAdmin;
  final bool roomJoin;
  final String room;
  final String destinationRoom;
  final bool? canPublish;
  final bool? canSubscribe;
  final bool? canPublishData;
  final List<String> canPublishSources;
  final bool? canUpdateOwnMetadata;
  final bool ingressAdmin;
  final bool hidden;
  final bool recorder;
  final bool agent;
  VideoGrants({
    required this.roomCreate,
    required this.roomList,
    required this.roomRecord,
    required this.roomAdmin,
    required this.roomJoin,
    required this.room,
    required this.destinationRoom,
    this.canPublish,
    this.canSubscribe,
    this.canPublishData,
    required this.canPublishSources,
    this.canUpdateOwnMetadata,
    required this.ingressAdmin,
    required this.hidden,
    required this.recorder,
    required this.agent,
  });
}

class FfiConverterVideoGrants {
  static VideoGrants lift(RustBuffer buf) {
    return FfiConverterVideoGrants.read(buf.asUint8List()).value;
  }

  static LiftRetVal<VideoGrants> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final roomCreate_lifted = FfiConverterBool.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final roomCreate = roomCreate_lifted.value;
    new_offset += roomCreate_lifted.bytesRead;
    final roomList_lifted = FfiConverterBool.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final roomList = roomList_lifted.value;
    new_offset += roomList_lifted.bytesRead;
    final roomRecord_lifted = FfiConverterBool.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final roomRecord = roomRecord_lifted.value;
    new_offset += roomRecord_lifted.bytesRead;
    final roomAdmin_lifted = FfiConverterBool.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final roomAdmin = roomAdmin_lifted.value;
    new_offset += roomAdmin_lifted.bytesRead;
    final roomJoin_lifted = FfiConverterBool.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final roomJoin = roomJoin_lifted.value;
    new_offset += roomJoin_lifted.bytesRead;
    final room_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final room = room_lifted.value;
    new_offset += room_lifted.bytesRead;
    final destinationRoom_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final destinationRoom = destinationRoom_lifted.value;
    new_offset += destinationRoom_lifted.bytesRead;
    final canPublish_lifted = FfiConverterOptionalBool.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final canPublish = canPublish_lifted.value;
    new_offset += canPublish_lifted.bytesRead;
    final canSubscribe_lifted = FfiConverterOptionalBool.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final canSubscribe = canSubscribe_lifted.value;
    new_offset += canSubscribe_lifted.bytesRead;
    final canPublishData_lifted = FfiConverterOptionalBool.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final canPublishData = canPublishData_lifted.value;
    new_offset += canPublishData_lifted.bytesRead;
    final canPublishSources_lifted = FfiConverterSequenceString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final canPublishSources = canPublishSources_lifted.value;
    new_offset += canPublishSources_lifted.bytesRead;
    final canUpdateOwnMetadata_lifted = FfiConverterOptionalBool.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final canUpdateOwnMetadata = canUpdateOwnMetadata_lifted.value;
    new_offset += canUpdateOwnMetadata_lifted.bytesRead;
    final ingressAdmin_lifted = FfiConverterBool.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final ingressAdmin = ingressAdmin_lifted.value;
    new_offset += ingressAdmin_lifted.bytesRead;
    final hidden_lifted = FfiConverterBool.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final hidden = hidden_lifted.value;
    new_offset += hidden_lifted.bytesRead;
    final recorder_lifted = FfiConverterBool.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final recorder = recorder_lifted.value;
    new_offset += recorder_lifted.bytesRead;
    final agent_lifted = FfiConverterBool.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final agent = agent_lifted.value;
    new_offset += agent_lifted.bytesRead;
    return LiftRetVal(
      VideoGrants(
        roomCreate: roomCreate,
        roomList: roomList,
        roomRecord: roomRecord,
        roomAdmin: roomAdmin,
        roomJoin: roomJoin,
        room: room,
        destinationRoom: destinationRoom,
        canPublish: canPublish,
        canSubscribe: canSubscribe,
        canPublishData: canPublishData,
        canPublishSources: canPublishSources,
        canUpdateOwnMetadata: canUpdateOwnMetadata,
        ingressAdmin: ingressAdmin,
        hidden: hidden,
        recorder: recorder,
        agent: agent,
      ),
      new_offset - buf.offsetInBytes,
    );
  }

  static RustBuffer lower(VideoGrants value) {
    final total_length =
        FfiConverterBool.allocationSize(value.roomCreate) +
        FfiConverterBool.allocationSize(value.roomList) +
        FfiConverterBool.allocationSize(value.roomRecord) +
        FfiConverterBool.allocationSize(value.roomAdmin) +
        FfiConverterBool.allocationSize(value.roomJoin) +
        FfiConverterString.allocationSize(value.room) +
        FfiConverterString.allocationSize(value.destinationRoom) +
        FfiConverterOptionalBool.allocationSize(value.canPublish) +
        FfiConverterOptionalBool.allocationSize(value.canSubscribe) +
        FfiConverterOptionalBool.allocationSize(value.canPublishData) +
        FfiConverterSequenceString.allocationSize(value.canPublishSources) +
        FfiConverterOptionalBool.allocationSize(value.canUpdateOwnMetadata) +
        FfiConverterBool.allocationSize(value.ingressAdmin) +
        FfiConverterBool.allocationSize(value.hidden) +
        FfiConverterBool.allocationSize(value.recorder) +
        FfiConverterBool.allocationSize(value.agent) +
        0;
    final buf = Uint8List(total_length);
    write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(VideoGrants value, Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    new_offset += FfiConverterBool.write(
      value.roomCreate,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterBool.write(
      value.roomList,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterBool.write(
      value.roomRecord,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterBool.write(
      value.roomAdmin,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterBool.write(
      value.roomJoin,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterString.write(
      value.room,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterString.write(
      value.destinationRoom,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalBool.write(
      value.canPublish,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalBool.write(
      value.canSubscribe,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalBool.write(
      value.canPublishData,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterSequenceString.write(
      value.canPublishSources,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalBool.write(
      value.canUpdateOwnMetadata,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterBool.write(
      value.ingressAdmin,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterBool.write(
      value.hidden,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterBool.write(
      value.recorder,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterBool.write(
      value.agent,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset - buf.offsetInBytes;
  }

  static int allocationSize(VideoGrants value) {
    return FfiConverterBool.allocationSize(value.roomCreate) +
        FfiConverterBool.allocationSize(value.roomList) +
        FfiConverterBool.allocationSize(value.roomRecord) +
        FfiConverterBool.allocationSize(value.roomAdmin) +
        FfiConverterBool.allocationSize(value.roomJoin) +
        FfiConverterString.allocationSize(value.room) +
        FfiConverterString.allocationSize(value.destinationRoom) +
        FfiConverterOptionalBool.allocationSize(value.canPublish) +
        FfiConverterOptionalBool.allocationSize(value.canSubscribe) +
        FfiConverterOptionalBool.allocationSize(value.canPublishData) +
        FfiConverterSequenceString.allocationSize(value.canPublishSources) +
        FfiConverterOptionalBool.allocationSize(value.canUpdateOwnMetadata) +
        FfiConverterBool.allocationSize(value.ingressAdmin) +
        FfiConverterBool.allocationSize(value.hidden) +
        FfiConverterBool.allocationSize(value.recorder) +
        FfiConverterBool.allocationSize(value.agent) +
        0;
  }
}

class ByteStreamInfo {
  final String id;
  final String topic;
  final int timestampMs;
  final int? totalLength;
  final Map<String, String> attributes;
  final String mimeType;
  final String name;
  final EncryptionType encryptionType;
  ByteStreamInfo({
    required this.id,
    required this.topic,
    required this.timestampMs,
    this.totalLength,
    required this.attributes,
    required this.mimeType,
    required this.name,
    required this.encryptionType,
  });
}

class FfiConverterByteStreamInfo {
  static ByteStreamInfo lift(RustBuffer buf) {
    return FfiConverterByteStreamInfo.read(buf.asUint8List()).value;
  }

  static LiftRetVal<ByteStreamInfo> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final id_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final id = id_lifted.value;
    new_offset += id_lifted.bytesRead;
    final topic_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final topic = topic_lifted.value;
    new_offset += topic_lifted.bytesRead;
    final timestampMs_lifted = FfiConverterInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final timestampMs = timestampMs_lifted.value;
    new_offset += timestampMs_lifted.bytesRead;
    final totalLength_lifted = FfiConverterOptionalUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final totalLength = totalLength_lifted.value;
    new_offset += totalLength_lifted.bytesRead;
    final attributes_lifted = FfiConverterMapStringToString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final attributes = attributes_lifted.value;
    new_offset += attributes_lifted.bytesRead;
    final mimeType_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final mimeType = mimeType_lifted.value;
    new_offset += mimeType_lifted.bytesRead;
    final name_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final name = name_lifted.value;
    new_offset += name_lifted.bytesRead;
    final encryptionType_lifted = FfiConverterEncryptionType.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final encryptionType = encryptionType_lifted.value;
    new_offset += encryptionType_lifted.bytesRead;
    return LiftRetVal(
      ByteStreamInfo(
        id: id,
        topic: topic,
        timestampMs: timestampMs,
        totalLength: totalLength,
        attributes: attributes,
        mimeType: mimeType,
        name: name,
        encryptionType: encryptionType,
      ),
      new_offset - buf.offsetInBytes,
    );
  }

  static RustBuffer lower(ByteStreamInfo value) {
    final total_length =
        FfiConverterString.allocationSize(value.id) +
        FfiConverterString.allocationSize(value.topic) +
        FfiConverterInt64.allocationSize(value.timestampMs) +
        FfiConverterOptionalUInt64.allocationSize(value.totalLength) +
        FfiConverterMapStringToString.allocationSize(value.attributes) +
        FfiConverterString.allocationSize(value.mimeType) +
        FfiConverterString.allocationSize(value.name) +
        FfiConverterEncryptionType.allocationSize(value.encryptionType) +
        0;
    final buf = Uint8List(total_length);
    write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(ByteStreamInfo value, Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    new_offset += FfiConverterString.write(
      value.id,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterString.write(
      value.topic,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterInt64.write(
      value.timestampMs,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalUInt64.write(
      value.totalLength,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterMapStringToString.write(
      value.attributes,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterString.write(
      value.mimeType,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterString.write(
      value.name,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterEncryptionType.write(
      value.encryptionType,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset - buf.offsetInBytes;
  }

  static int allocationSize(ByteStreamInfo value) {
    return FfiConverterString.allocationSize(value.id) +
        FfiConverterString.allocationSize(value.topic) +
        FfiConverterInt64.allocationSize(value.timestampMs) +
        FfiConverterOptionalUInt64.allocationSize(value.totalLength) +
        FfiConverterMapStringToString.allocationSize(value.attributes) +
        FfiConverterString.allocationSize(value.mimeType) +
        FfiConverterString.allocationSize(value.name) +
        FfiConverterEncryptionType.allocationSize(value.encryptionType) +
        0;
  }
}

class StreamByteOptions {
  final String topic;
  final Map<String, String> attributes;
  final List<String> destinationIdentities;
  final String? id;
  final String? mimeType;
  final String? name;
  final int? totalLength;
  final bool? compress;
  final String? senderIdentity;
  final StreamProgressDelegate? progress;
  StreamByteOptions({
    required this.topic,
    required this.attributes,
    this.destinationIdentities = const [],
    this.id = null,
    this.mimeType = null,
    this.name = null,
    this.totalLength = null,
    this.compress = null,
    this.senderIdentity = null,
    this.progress = null,
  });
}

class FfiConverterStreamByteOptions {
  static StreamByteOptions lift(RustBuffer buf) {
    return FfiConverterStreamByteOptions.read(buf.asUint8List()).value;
  }

  static LiftRetVal<StreamByteOptions> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final topic_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final topic = topic_lifted.value;
    new_offset += topic_lifted.bytesRead;
    final attributes_lifted = FfiConverterMapStringToString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final attributes = attributes_lifted.value;
    new_offset += attributes_lifted.bytesRead;
    final destinationIdentities_lifted = FfiConverterSequenceString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final destinationIdentities = destinationIdentities_lifted.value;
    new_offset += destinationIdentities_lifted.bytesRead;
    final id_lifted = FfiConverterOptionalString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final id = id_lifted.value;
    new_offset += id_lifted.bytesRead;
    final mimeType_lifted = FfiConverterOptionalString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final mimeType = mimeType_lifted.value;
    new_offset += mimeType_lifted.bytesRead;
    final name_lifted = FfiConverterOptionalString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final name = name_lifted.value;
    new_offset += name_lifted.bytesRead;
    final totalLength_lifted = FfiConverterOptionalUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final totalLength = totalLength_lifted.value;
    new_offset += totalLength_lifted.bytesRead;
    final compress_lifted = FfiConverterOptionalBool.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final compress = compress_lifted.value;
    new_offset += compress_lifted.bytesRead;
    final senderIdentity_lifted = FfiConverterOptionalString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final senderIdentity = senderIdentity_lifted.value;
    new_offset += senderIdentity_lifted.bytesRead;
    final progress_lifted = FfiConverterOptionalStreamProgressDelegate.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final progress = progress_lifted.value;
    new_offset += progress_lifted.bytesRead;
    return LiftRetVal(
      StreamByteOptions(
        topic: topic,
        attributes: attributes,
        destinationIdentities: destinationIdentities,
        id: id,
        mimeType: mimeType,
        name: name,
        totalLength: totalLength,
        compress: compress,
        senderIdentity: senderIdentity,
        progress: progress,
      ),
      new_offset - buf.offsetInBytes,
    );
  }

  static RustBuffer lower(StreamByteOptions value) {
    final total_length =
        FfiConverterString.allocationSize(value.topic) +
        FfiConverterMapStringToString.allocationSize(value.attributes) +
        FfiConverterSequenceString.allocationSize(value.destinationIdentities) +
        FfiConverterOptionalString.allocationSize(value.id) +
        FfiConverterOptionalString.allocationSize(value.mimeType) +
        FfiConverterOptionalString.allocationSize(value.name) +
        FfiConverterOptionalUInt64.allocationSize(value.totalLength) +
        FfiConverterOptionalBool.allocationSize(value.compress) +
        FfiConverterOptionalString.allocationSize(value.senderIdentity) +
        FfiConverterOptionalStreamProgressDelegate.allocationSize(
          value.progress,
        ) +
        0;
    final buf = Uint8List(total_length);
    write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(StreamByteOptions value, Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    new_offset += FfiConverterString.write(
      value.topic,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterMapStringToString.write(
      value.attributes,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterSequenceString.write(
      value.destinationIdentities,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalString.write(
      value.id,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalString.write(
      value.mimeType,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalString.write(
      value.name,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalUInt64.write(
      value.totalLength,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalBool.write(
      value.compress,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalString.write(
      value.senderIdentity,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalStreamProgressDelegate.write(
      value.progress,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset - buf.offsetInBytes;
  }

  static int allocationSize(StreamByteOptions value) {
    return FfiConverterString.allocationSize(value.topic) +
        FfiConverterMapStringToString.allocationSize(value.attributes) +
        FfiConverterSequenceString.allocationSize(value.destinationIdentities) +
        FfiConverterOptionalString.allocationSize(value.id) +
        FfiConverterOptionalString.allocationSize(value.mimeType) +
        FfiConverterOptionalString.allocationSize(value.name) +
        FfiConverterOptionalUInt64.allocationSize(value.totalLength) +
        FfiConverterOptionalBool.allocationSize(value.compress) +
        FfiConverterOptionalString.allocationSize(value.senderIdentity) +
        FfiConverterOptionalStreamProgressDelegate.allocationSize(
          value.progress,
        ) +
        0;
  }
}

class StreamProgress {
  final int bytesProcessed;
  final int? bytesTotal;
  StreamProgress({required this.bytesProcessed, this.bytesTotal});
}

class FfiConverterStreamProgress {
  static StreamProgress lift(RustBuffer buf) {
    return FfiConverterStreamProgress.read(buf.asUint8List()).value;
  }

  static LiftRetVal<StreamProgress> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final bytesProcessed_lifted = FfiConverterUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final bytesProcessed = bytesProcessed_lifted.value;
    new_offset += bytesProcessed_lifted.bytesRead;
    final bytesTotal_lifted = FfiConverterOptionalUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final bytesTotal = bytesTotal_lifted.value;
    new_offset += bytesTotal_lifted.bytesRead;
    return LiftRetVal(
      StreamProgress(bytesProcessed: bytesProcessed, bytesTotal: bytesTotal),
      new_offset - buf.offsetInBytes,
    );
  }

  static RustBuffer lower(StreamProgress value) {
    final total_length =
        FfiConverterUInt64.allocationSize(value.bytesProcessed) +
        FfiConverterOptionalUInt64.allocationSize(value.bytesTotal) +
        0;
    final buf = Uint8List(total_length);
    write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(StreamProgress value, Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    new_offset += FfiConverterUInt64.write(
      value.bytesProcessed,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalUInt64.write(
      value.bytesTotal,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset - buf.offsetInBytes;
  }

  static int allocationSize(StreamProgress value) {
    return FfiConverterUInt64.allocationSize(value.bytesProcessed) +
        FfiConverterOptionalUInt64.allocationSize(value.bytesTotal) +
        0;
  }
}

class StreamTextOptions {
  final String topic;
  final Map<String, String> attributes;
  final List<String> destinationIdentities;
  final String? id;
  final OperationType? operationType;
  final int? version;
  final String? replyToStreamId;
  final List<String> attachedStreamIds;
  final bool? generated;
  final bool? compress;
  final String? senderIdentity;
  final int? totalLength;
  final StreamProgressDelegate? progress;
  StreamTextOptions({
    required this.topic,
    required this.attributes,
    this.destinationIdentities = const [],
    this.id = null,
    this.operationType = null,
    this.version = null,
    this.replyToStreamId = null,
    this.attachedStreamIds = const [],
    this.generated = null,
    this.compress = null,
    this.senderIdentity = null,
    this.totalLength = null,
    this.progress = null,
  });
}

class FfiConverterStreamTextOptions {
  static StreamTextOptions lift(RustBuffer buf) {
    return FfiConverterStreamTextOptions.read(buf.asUint8List()).value;
  }

  static LiftRetVal<StreamTextOptions> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final topic_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final topic = topic_lifted.value;
    new_offset += topic_lifted.bytesRead;
    final attributes_lifted = FfiConverterMapStringToString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final attributes = attributes_lifted.value;
    new_offset += attributes_lifted.bytesRead;
    final destinationIdentities_lifted = FfiConverterSequenceString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final destinationIdentities = destinationIdentities_lifted.value;
    new_offset += destinationIdentities_lifted.bytesRead;
    final id_lifted = FfiConverterOptionalString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final id = id_lifted.value;
    new_offset += id_lifted.bytesRead;
    final operationType_lifted = FfiConverterOptionalOperationType.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final operationType = operationType_lifted.value;
    new_offset += operationType_lifted.bytesRead;
    final version_lifted = FfiConverterOptionalInt32.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final version = version_lifted.value;
    new_offset += version_lifted.bytesRead;
    final replyToStreamId_lifted = FfiConverterOptionalString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final replyToStreamId = replyToStreamId_lifted.value;
    new_offset += replyToStreamId_lifted.bytesRead;
    final attachedStreamIds_lifted = FfiConverterSequenceString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final attachedStreamIds = attachedStreamIds_lifted.value;
    new_offset += attachedStreamIds_lifted.bytesRead;
    final generated_lifted = FfiConverterOptionalBool.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final generated = generated_lifted.value;
    new_offset += generated_lifted.bytesRead;
    final compress_lifted = FfiConverterOptionalBool.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final compress = compress_lifted.value;
    new_offset += compress_lifted.bytesRead;
    final senderIdentity_lifted = FfiConverterOptionalString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final senderIdentity = senderIdentity_lifted.value;
    new_offset += senderIdentity_lifted.bytesRead;
    final totalLength_lifted = FfiConverterOptionalUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final totalLength = totalLength_lifted.value;
    new_offset += totalLength_lifted.bytesRead;
    final progress_lifted = FfiConverterOptionalStreamProgressDelegate.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final progress = progress_lifted.value;
    new_offset += progress_lifted.bytesRead;
    return LiftRetVal(
      StreamTextOptions(
        topic: topic,
        attributes: attributes,
        destinationIdentities: destinationIdentities,
        id: id,
        operationType: operationType,
        version: version,
        replyToStreamId: replyToStreamId,
        attachedStreamIds: attachedStreamIds,
        generated: generated,
        compress: compress,
        senderIdentity: senderIdentity,
        totalLength: totalLength,
        progress: progress,
      ),
      new_offset - buf.offsetInBytes,
    );
  }

  static RustBuffer lower(StreamTextOptions value) {
    final total_length =
        FfiConverterString.allocationSize(value.topic) +
        FfiConverterMapStringToString.allocationSize(value.attributes) +
        FfiConverterSequenceString.allocationSize(value.destinationIdentities) +
        FfiConverterOptionalString.allocationSize(value.id) +
        FfiConverterOptionalOperationType.allocationSize(value.operationType) +
        FfiConverterOptionalInt32.allocationSize(value.version) +
        FfiConverterOptionalString.allocationSize(value.replyToStreamId) +
        FfiConverterSequenceString.allocationSize(value.attachedStreamIds) +
        FfiConverterOptionalBool.allocationSize(value.generated) +
        FfiConverterOptionalBool.allocationSize(value.compress) +
        FfiConverterOptionalString.allocationSize(value.senderIdentity) +
        FfiConverterOptionalUInt64.allocationSize(value.totalLength) +
        FfiConverterOptionalStreamProgressDelegate.allocationSize(
          value.progress,
        ) +
        0;
    final buf = Uint8List(total_length);
    write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(StreamTextOptions value, Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    new_offset += FfiConverterString.write(
      value.topic,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterMapStringToString.write(
      value.attributes,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterSequenceString.write(
      value.destinationIdentities,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalString.write(
      value.id,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalOperationType.write(
      value.operationType,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalInt32.write(
      value.version,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalString.write(
      value.replyToStreamId,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterSequenceString.write(
      value.attachedStreamIds,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalBool.write(
      value.generated,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalBool.write(
      value.compress,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalString.write(
      value.senderIdentity,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalUInt64.write(
      value.totalLength,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalStreamProgressDelegate.write(
      value.progress,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset - buf.offsetInBytes;
  }

  static int allocationSize(StreamTextOptions value) {
    return FfiConverterString.allocationSize(value.topic) +
        FfiConverterMapStringToString.allocationSize(value.attributes) +
        FfiConverterSequenceString.allocationSize(value.destinationIdentities) +
        FfiConverterOptionalString.allocationSize(value.id) +
        FfiConverterOptionalOperationType.allocationSize(value.operationType) +
        FfiConverterOptionalInt32.allocationSize(value.version) +
        FfiConverterOptionalString.allocationSize(value.replyToStreamId) +
        FfiConverterSequenceString.allocationSize(value.attachedStreamIds) +
        FfiConverterOptionalBool.allocationSize(value.generated) +
        FfiConverterOptionalBool.allocationSize(value.compress) +
        FfiConverterOptionalString.allocationSize(value.senderIdentity) +
        FfiConverterOptionalUInt64.allocationSize(value.totalLength) +
        FfiConverterOptionalStreamProgressDelegate.allocationSize(
          value.progress,
        ) +
        0;
  }
}

class TextStreamInfo {
  final String id;
  final String topic;
  final int timestampMs;
  final int? totalLength;
  final Map<String, String> attributes;
  final String mimeType;
  final OperationType operationType;
  final int version;
  final String? replyToStreamId;
  final List<String> attachedStreamIds;
  final bool generated;
  final EncryptionType encryptionType;
  TextStreamInfo({
    required this.id,
    required this.topic,
    required this.timestampMs,
    this.totalLength,
    required this.attributes,
    required this.mimeType,
    required this.operationType,
    required this.version,
    this.replyToStreamId,
    required this.attachedStreamIds,
    required this.generated,
    required this.encryptionType,
  });
}

class FfiConverterTextStreamInfo {
  static TextStreamInfo lift(RustBuffer buf) {
    return FfiConverterTextStreamInfo.read(buf.asUint8List()).value;
  }

  static LiftRetVal<TextStreamInfo> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final id_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final id = id_lifted.value;
    new_offset += id_lifted.bytesRead;
    final topic_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final topic = topic_lifted.value;
    new_offset += topic_lifted.bytesRead;
    final timestampMs_lifted = FfiConverterInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final timestampMs = timestampMs_lifted.value;
    new_offset += timestampMs_lifted.bytesRead;
    final totalLength_lifted = FfiConverterOptionalUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final totalLength = totalLength_lifted.value;
    new_offset += totalLength_lifted.bytesRead;
    final attributes_lifted = FfiConverterMapStringToString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final attributes = attributes_lifted.value;
    new_offset += attributes_lifted.bytesRead;
    final mimeType_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final mimeType = mimeType_lifted.value;
    new_offset += mimeType_lifted.bytesRead;
    final operationType_lifted = FfiConverterOperationType.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final operationType = operationType_lifted.value;
    new_offset += operationType_lifted.bytesRead;
    final version_lifted = FfiConverterInt32.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final version = version_lifted.value;
    new_offset += version_lifted.bytesRead;
    final replyToStreamId_lifted = FfiConverterOptionalString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final replyToStreamId = replyToStreamId_lifted.value;
    new_offset += replyToStreamId_lifted.bytesRead;
    final attachedStreamIds_lifted = FfiConverterSequenceString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final attachedStreamIds = attachedStreamIds_lifted.value;
    new_offset += attachedStreamIds_lifted.bytesRead;
    final generated_lifted = FfiConverterBool.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final generated = generated_lifted.value;
    new_offset += generated_lifted.bytesRead;
    final encryptionType_lifted = FfiConverterEncryptionType.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final encryptionType = encryptionType_lifted.value;
    new_offset += encryptionType_lifted.bytesRead;
    return LiftRetVal(
      TextStreamInfo(
        id: id,
        topic: topic,
        timestampMs: timestampMs,
        totalLength: totalLength,
        attributes: attributes,
        mimeType: mimeType,
        operationType: operationType,
        version: version,
        replyToStreamId: replyToStreamId,
        attachedStreamIds: attachedStreamIds,
        generated: generated,
        encryptionType: encryptionType,
      ),
      new_offset - buf.offsetInBytes,
    );
  }

  static RustBuffer lower(TextStreamInfo value) {
    final total_length =
        FfiConverterString.allocationSize(value.id) +
        FfiConverterString.allocationSize(value.topic) +
        FfiConverterInt64.allocationSize(value.timestampMs) +
        FfiConverterOptionalUInt64.allocationSize(value.totalLength) +
        FfiConverterMapStringToString.allocationSize(value.attributes) +
        FfiConverterString.allocationSize(value.mimeType) +
        FfiConverterOperationType.allocationSize(value.operationType) +
        FfiConverterInt32.allocationSize(value.version) +
        FfiConverterOptionalString.allocationSize(value.replyToStreamId) +
        FfiConverterSequenceString.allocationSize(value.attachedStreamIds) +
        FfiConverterBool.allocationSize(value.generated) +
        FfiConverterEncryptionType.allocationSize(value.encryptionType) +
        0;
    final buf = Uint8List(total_length);
    write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(TextStreamInfo value, Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    new_offset += FfiConverterString.write(
      value.id,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterString.write(
      value.topic,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterInt64.write(
      value.timestampMs,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalUInt64.write(
      value.totalLength,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterMapStringToString.write(
      value.attributes,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterString.write(
      value.mimeType,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOperationType.write(
      value.operationType,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterInt32.write(
      value.version,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalString.write(
      value.replyToStreamId,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterSequenceString.write(
      value.attachedStreamIds,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterBool.write(
      value.generated,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterEncryptionType.write(
      value.encryptionType,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset - buf.offsetInBytes;
  }

  static int allocationSize(TextStreamInfo value) {
    return FfiConverterString.allocationSize(value.id) +
        FfiConverterString.allocationSize(value.topic) +
        FfiConverterInt64.allocationSize(value.timestampMs) +
        FfiConverterOptionalUInt64.allocationSize(value.totalLength) +
        FfiConverterMapStringToString.allocationSize(value.attributes) +
        FfiConverterString.allocationSize(value.mimeType) +
        FfiConverterOperationType.allocationSize(value.operationType) +
        FfiConverterInt32.allocationSize(value.version) +
        FfiConverterOptionalString.allocationSize(value.replyToStreamId) +
        FfiConverterSequenceString.allocationSize(value.attachedStreamIds) +
        FfiConverterBool.allocationSize(value.generated) +
        FfiConverterEncryptionType.allocationSize(value.encryptionType) +
        0;
  }
}

class ClosedStream {
  final String streamId;
  final String identity;
  ClosedStream({required this.streamId, required this.identity});
}

class FfiConverterClosedStream {
  static ClosedStream lift(RustBuffer buf) {
    return FfiConverterClosedStream.read(buf.asUint8List()).value;
  }

  static LiftRetVal<ClosedStream> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final streamId_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final streamId = streamId_lifted.value;
    new_offset += streamId_lifted.bytesRead;
    final identity_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final identity = identity_lifted.value;
    new_offset += identity_lifted.bytesRead;
    return LiftRetVal(
      ClosedStream(streamId: streamId, identity: identity),
      new_offset - buf.offsetInBytes,
    );
  }

  static RustBuffer lower(ClosedStream value) {
    final total_length =
        FfiConverterString.allocationSize(value.streamId) +
        FfiConverterString.allocationSize(value.identity) +
        0;
    final buf = Uint8List(total_length);
    write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(ClosedStream value, Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    new_offset += FfiConverterString.write(
      value.streamId,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterString.write(
      value.identity,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset - buf.offsetInBytes;
  }

  static int allocationSize(ClosedStream value) {
    return FfiConverterString.allocationSize(value.streamId) +
        FfiConverterString.allocationSize(value.identity) +
        0;
  }
}

class OpenedStream {
  final String identity;
  final ByteStreamReader? byteReader;
  final TextStreamReader? textReader;
  OpenedStream({required this.identity, this.byteReader, this.textReader});
}

class FfiConverterOpenedStream {
  static OpenedStream lift(RustBuffer buf) {
    return FfiConverterOpenedStream.read(buf.asUint8List()).value;
  }

  static LiftRetVal<OpenedStream> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final identity_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final identity = identity_lifted.value;
    new_offset += identity_lifted.bytesRead;
    final byteReader_lifted = FfiConverterOptionalByteStreamReader.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final byteReader = byteReader_lifted.value;
    new_offset += byteReader_lifted.bytesRead;
    final textReader_lifted = FfiConverterOptionalTextStreamReader.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final textReader = textReader_lifted.value;
    new_offset += textReader_lifted.bytesRead;
    return LiftRetVal(
      OpenedStream(
        identity: identity,
        byteReader: byteReader,
        textReader: textReader,
      ),
      new_offset - buf.offsetInBytes,
    );
  }

  static RustBuffer lower(OpenedStream value) {
    final total_length =
        FfiConverterString.allocationSize(value.identity) +
        FfiConverterOptionalByteStreamReader.allocationSize(value.byteReader) +
        FfiConverterOptionalTextStreamReader.allocationSize(value.textReader) +
        0;
    final buf = Uint8List(total_length);
    write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(OpenedStream value, Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    new_offset += FfiConverterString.write(
      value.identity,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalByteStreamReader.write(
      value.byteReader,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalTextStreamReader.write(
      value.textReader,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset - buf.offsetInBytes;
  }

  static int allocationSize(OpenedStream value) {
    return FfiConverterString.allocationSize(value.identity) +
        FfiConverterOptionalByteStreamReader.allocationSize(value.byteReader) +
        FfiConverterOptionalTextStreamReader.allocationSize(value.textReader) +
        0;
  }
}

class OutgoingPacketBatch {
  final List<Bytes> packets;
  final OutgoingBatchAck ack;
  OutgoingPacketBatch({required this.packets, required this.ack});
}

class FfiConverterOutgoingPacketBatch {
  static OutgoingPacketBatch lift(RustBuffer buf) {
    return FfiConverterOutgoingPacketBatch.read(buf.asUint8List()).value;
  }

  static LiftRetVal<OutgoingPacketBatch> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final packets_lifted = FfiConverterSequenceBytes.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final packets = packets_lifted.value;
    new_offset += packets_lifted.bytesRead;
    final ack_lifted = FfiConverterOutgoingBatchAck.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final ack = ack_lifted.value;
    new_offset += ack_lifted.bytesRead;
    return LiftRetVal(
      OutgoingPacketBatch(packets: packets, ack: ack),
      new_offset - buf.offsetInBytes,
    );
  }

  static RustBuffer lower(OutgoingPacketBatch value) {
    final total_length =
        FfiConverterSequenceBytes.allocationSize(value.packets) +
        FfiConverterOutgoingBatchAck.allocationSize(value.ack) +
        0;
    final buf = Uint8List(total_length);
    write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(OutgoingPacketBatch value, Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    new_offset += FfiConverterSequenceBytes.write(
      value.packets,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOutgoingBatchAck.write(
      value.ack,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset - buf.offsetInBytes;
  }

  static int allocationSize(OutgoingPacketBatch value) {
    return FfiConverterSequenceBytes.allocationSize(value.packets) +
        FfiConverterOutgoingBatchAck.allocationSize(value.ack) +
        0;
  }
}

class PolledIncomingDataStreamManager {
  final IncomingDataStreamManager manager;
  final IncomingStreamQueue streams;
  PolledIncomingDataStreamManager({
    required this.manager,
    required this.streams,
  });
}

class FfiConverterPolledIncomingDataStreamManager {
  static PolledIncomingDataStreamManager lift(RustBuffer buf) {
    return FfiConverterPolledIncomingDataStreamManager.read(buf.asUint8List())
        .value;
  }

  static LiftRetVal<PolledIncomingDataStreamManager> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final manager_lifted = FfiConverterIncomingDataStreamManager.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final manager = manager_lifted.value;
    new_offset += manager_lifted.bytesRead;
    final streams_lifted = FfiConverterIncomingStreamQueue.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final streams = streams_lifted.value;
    new_offset += streams_lifted.bytesRead;
    return LiftRetVal(
      PolledIncomingDataStreamManager(manager: manager, streams: streams),
      new_offset - buf.offsetInBytes,
    );
  }

  static RustBuffer lower(PolledIncomingDataStreamManager value) {
    final total_length =
        FfiConverterIncomingDataStreamManager.allocationSize(value.manager) +
        FfiConverterIncomingStreamQueue.allocationSize(value.streams) +
        0;
    final buf = Uint8List(total_length);
    write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(PolledIncomingDataStreamManager value, Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    new_offset += FfiConverterIncomingDataStreamManager.write(
      value.manager,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterIncomingStreamQueue.write(
      value.streams,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset - buf.offsetInBytes;
  }

  static int allocationSize(PolledIncomingDataStreamManager value) {
    return FfiConverterIncomingDataStreamManager.allocationSize(value.manager) +
        FfiConverterIncomingStreamQueue.allocationSize(value.streams) +
        0;
  }
}

class PolledOutgoingDataStreamManager {
  final OutgoingDataStreamManager manager;
  final OutgoingPacketQueue packets;
  PolledOutgoingDataStreamManager({
    required this.manager,
    required this.packets,
  });
}

class FfiConverterPolledOutgoingDataStreamManager {
  static PolledOutgoingDataStreamManager lift(RustBuffer buf) {
    return FfiConverterPolledOutgoingDataStreamManager.read(buf.asUint8List())
        .value;
  }

  static LiftRetVal<PolledOutgoingDataStreamManager> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final manager_lifted = FfiConverterOutgoingDataStreamManager.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final manager = manager_lifted.value;
    new_offset += manager_lifted.bytesRead;
    final packets_lifted = FfiConverterOutgoingPacketQueue.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final packets = packets_lifted.value;
    new_offset += packets_lifted.bytesRead;
    return LiftRetVal(
      PolledOutgoingDataStreamManager(manager: manager, packets: packets),
      new_offset - buf.offsetInBytes,
    );
  }

  static RustBuffer lower(PolledOutgoingDataStreamManager value) {
    final total_length =
        FfiConverterOutgoingDataStreamManager.allocationSize(value.manager) +
        FfiConverterOutgoingPacketQueue.allocationSize(value.packets) +
        0;
    final buf = Uint8List(total_length);
    write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(PolledOutgoingDataStreamManager value, Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    new_offset += FfiConverterOutgoingDataStreamManager.write(
      value.manager,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOutgoingPacketQueue.write(
      value.packets,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset - buf.offsetInBytes;
  }

  static int allocationSize(PolledOutgoingDataStreamManager value) {
    return FfiConverterOutgoingDataStreamManager.allocationSize(value.manager) +
        FfiConverterOutgoingPacketQueue.allocationSize(value.packets) +
        0;
  }
}

class LogForwardEntry {
  final LogForwardLevel level;
  final String target;
  final String? file;
  final int? line;
  final String message;
  LogForwardEntry({
    required this.level,
    required this.target,
    this.file,
    this.line,
    required this.message,
  });
}

class FfiConverterLogForwardEntry {
  static LogForwardEntry lift(RustBuffer buf) {
    return FfiConverterLogForwardEntry.read(buf.asUint8List()).value;
  }

  static LiftRetVal<LogForwardEntry> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final level_lifted = FfiConverterLogForwardLevel.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final level = level_lifted.value;
    new_offset += level_lifted.bytesRead;
    final target_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final target = target_lifted.value;
    new_offset += target_lifted.bytesRead;
    final file_lifted = FfiConverterOptionalString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final file = file_lifted.value;
    new_offset += file_lifted.bytesRead;
    final line_lifted = FfiConverterOptionalUInt32.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final line = line_lifted.value;
    new_offset += line_lifted.bytesRead;
    final message_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final message = message_lifted.value;
    new_offset += message_lifted.bytesRead;
    return LiftRetVal(
      LogForwardEntry(
        level: level,
        target: target,
        file: file,
        line: line,
        message: message,
      ),
      new_offset - buf.offsetInBytes,
    );
  }

  static RustBuffer lower(LogForwardEntry value) {
    final total_length =
        FfiConverterLogForwardLevel.allocationSize(value.level) +
        FfiConverterString.allocationSize(value.target) +
        FfiConverterOptionalString.allocationSize(value.file) +
        FfiConverterOptionalUInt32.allocationSize(value.line) +
        FfiConverterString.allocationSize(value.message) +
        0;
    final buf = Uint8List(total_length);
    write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(LogForwardEntry value, Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    new_offset += FfiConverterLogForwardLevel.write(
      value.level,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterString.write(
      value.target,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalString.write(
      value.file,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalUInt32.write(
      value.line,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterString.write(
      value.message,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset - buf.offsetInBytes;
  }

  static int allocationSize(LogForwardEntry value) {
    return FfiConverterLogForwardLevel.allocationSize(value.level) +
        FfiConverterString.allocationSize(value.target) +
        FfiConverterOptionalString.allocationSize(value.file) +
        FfiConverterOptionalUInt32.allocationSize(value.line) +
        FfiConverterString.allocationSize(value.message) +
        0;
  }
}

class SignalOptions {
  final bool autoSubscribe;
  final bool adaptiveStream;
  final SignalSdkOptions sdkOptions;
  final bool singlePeerConnection;
  final Duration? connectTimeout;
  final bool regionFailover;
  final int? protocolVersion;
  final List<ClientCapability>? clientCapabilities;
  SignalOptions({
    this.autoSubscribe = true,
    this.adaptiveStream = false,
    required this.sdkOptions,
    this.singlePeerConnection = false,
    this.connectTimeout = null,
    this.regionFailover = true,
    this.protocolVersion = null,
    this.clientCapabilities = null,
  });
}

class FfiConverterSignalOptions {
  static SignalOptions lift(RustBuffer buf) {
    return FfiConverterSignalOptions.read(buf.asUint8List()).value;
  }

  static LiftRetVal<SignalOptions> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final autoSubscribe_lifted = FfiConverterBool.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final autoSubscribe = autoSubscribe_lifted.value;
    new_offset += autoSubscribe_lifted.bytesRead;
    final adaptiveStream_lifted = FfiConverterBool.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final adaptiveStream = adaptiveStream_lifted.value;
    new_offset += adaptiveStream_lifted.bytesRead;
    final sdkOptions_lifted = FfiConverterSignalSdkOptions.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final sdkOptions = sdkOptions_lifted.value;
    new_offset += sdkOptions_lifted.bytesRead;
    final singlePeerConnection_lifted = FfiConverterBool.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final singlePeerConnection = singlePeerConnection_lifted.value;
    new_offset += singlePeerConnection_lifted.bytesRead;
    final connectTimeout_lifted = FfiConverterOptionalDuration.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final connectTimeout = connectTimeout_lifted.value;
    new_offset += connectTimeout_lifted.bytesRead;
    final regionFailover_lifted = FfiConverterBool.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final regionFailover = regionFailover_lifted.value;
    new_offset += regionFailover_lifted.bytesRead;
    final protocolVersion_lifted = FfiConverterOptionalUInt32.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final protocolVersion = protocolVersion_lifted.value;
    new_offset += protocolVersion_lifted.bytesRead;
    final clientCapabilities_lifted =
        FfiConverterOptionalSequenceClientCapability.read(
          Uint8List.view(buf.buffer, new_offset),
        );
    final clientCapabilities = clientCapabilities_lifted.value;
    new_offset += clientCapabilities_lifted.bytesRead;
    return LiftRetVal(
      SignalOptions(
        autoSubscribe: autoSubscribe,
        adaptiveStream: adaptiveStream,
        sdkOptions: sdkOptions,
        singlePeerConnection: singlePeerConnection,
        connectTimeout: connectTimeout,
        regionFailover: regionFailover,
        protocolVersion: protocolVersion,
        clientCapabilities: clientCapabilities,
      ),
      new_offset - buf.offsetInBytes,
    );
  }

  static RustBuffer lower(SignalOptions value) {
    final total_length =
        FfiConverterBool.allocationSize(value.autoSubscribe) +
        FfiConverterBool.allocationSize(value.adaptiveStream) +
        FfiConverterSignalSdkOptions.allocationSize(value.sdkOptions) +
        FfiConverterBool.allocationSize(value.singlePeerConnection) +
        FfiConverterOptionalDuration.allocationSize(value.connectTimeout) +
        FfiConverterBool.allocationSize(value.regionFailover) +
        FfiConverterOptionalUInt32.allocationSize(value.protocolVersion) +
        FfiConverterOptionalSequenceClientCapability.allocationSize(
          value.clientCapabilities,
        ) +
        0;
    final buf = Uint8List(total_length);
    write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(SignalOptions value, Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    new_offset += FfiConverterBool.write(
      value.autoSubscribe,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterBool.write(
      value.adaptiveStream,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterSignalSdkOptions.write(
      value.sdkOptions,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterBool.write(
      value.singlePeerConnection,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalDuration.write(
      value.connectTimeout,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterBool.write(
      value.regionFailover,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalUInt32.write(
      value.protocolVersion,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalSequenceClientCapability.write(
      value.clientCapabilities,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset - buf.offsetInBytes;
  }

  static int allocationSize(SignalOptions value) {
    return FfiConverterBool.allocationSize(value.autoSubscribe) +
        FfiConverterBool.allocationSize(value.adaptiveStream) +
        FfiConverterSignalSdkOptions.allocationSize(value.sdkOptions) +
        FfiConverterBool.allocationSize(value.singlePeerConnection) +
        FfiConverterOptionalDuration.allocationSize(value.connectTimeout) +
        FfiConverterBool.allocationSize(value.regionFailover) +
        FfiConverterOptionalUInt32.allocationSize(value.protocolVersion) +
        FfiConverterOptionalSequenceClientCapability.allocationSize(
          value.clientCapabilities,
        ) +
        0;
  }
}

class SignalSdkOptions {
  final String sdk;
  final String? sdkVersion;
  final String? otherSdks;
  SignalSdkOptions({
    required this.sdk,
    this.sdkVersion = null,
    this.otherSdks = null,
  });
}

class FfiConverterSignalSdkOptions {
  static SignalSdkOptions lift(RustBuffer buf) {
    return FfiConverterSignalSdkOptions.read(buf.asUint8List()).value;
  }

  static LiftRetVal<SignalSdkOptions> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final sdk_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final sdk = sdk_lifted.value;
    new_offset += sdk_lifted.bytesRead;
    final sdkVersion_lifted = FfiConverterOptionalString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final sdkVersion = sdkVersion_lifted.value;
    new_offset += sdkVersion_lifted.bytesRead;
    final otherSdks_lifted = FfiConverterOptionalString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final otherSdks = otherSdks_lifted.value;
    new_offset += otherSdks_lifted.bytesRead;
    return LiftRetVal(
      SignalSdkOptions(sdk: sdk, sdkVersion: sdkVersion, otherSdks: otherSdks),
      new_offset - buf.offsetInBytes,
    );
  }

  static RustBuffer lower(SignalSdkOptions value) {
    final total_length =
        FfiConverterString.allocationSize(value.sdk) +
        FfiConverterOptionalString.allocationSize(value.sdkVersion) +
        FfiConverterOptionalString.allocationSize(value.otherSdks) +
        0;
    final buf = Uint8List(total_length);
    write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(SignalSdkOptions value, Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    new_offset += FfiConverterString.write(
      value.sdk,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalString.write(
      value.sdkVersion,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalString.write(
      value.otherSdks,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset - buf.offsetInBytes;
  }

  static int allocationSize(SignalSdkOptions value) {
    return FfiConverterString.allocationSize(value.sdk) +
        FfiConverterOptionalString.allocationSize(value.sdkVersion) +
        FfiConverterOptionalString.allocationSize(value.otherSdks) +
        0;
  }
}

class SignalSessionConnected {
  final SignalSession session;
  final Bytes joinResponse;
  final SignalEventQueue events;
  SignalSessionConnected({
    required this.session,
    required this.joinResponse,
    required this.events,
  });
}

class FfiConverterSignalSessionConnected {
  static SignalSessionConnected lift(RustBuffer buf) {
    return FfiConverterSignalSessionConnected.read(buf.asUint8List()).value;
  }

  static LiftRetVal<SignalSessionConnected> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final session_lifted = FfiConverterSignalSession.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final session = session_lifted.value;
    new_offset += session_lifted.bytesRead;
    final joinResponse_lifted = FfiConverterBytes.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final joinResponse = joinResponse_lifted.value;
    new_offset += joinResponse_lifted.bytesRead;
    final events_lifted = FfiConverterSignalEventQueue.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final events = events_lifted.value;
    new_offset += events_lifted.bytesRead;
    return LiftRetVal(
      SignalSessionConnected(
        session: session,
        joinResponse: joinResponse,
        events: events,
      ),
      new_offset - buf.offsetInBytes,
    );
  }

  static RustBuffer lower(SignalSessionConnected value) {
    final total_length =
        FfiConverterSignalSession.allocationSize(value.session) +
        FfiConverterBytes.allocationSize(value.joinResponse) +
        FfiConverterSignalEventQueue.allocationSize(value.events) +
        0;
    final buf = Uint8List(total_length);
    write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(SignalSessionConnected value, Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    new_offset += FfiConverterSignalSession.write(
      value.session,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterBytes.write(
      value.joinResponse,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterSignalEventQueue.write(
      value.events,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset - buf.offsetInBytes;
  }

  static int allocationSize(SignalSessionConnected value) {
    return FfiConverterSignalSession.allocationSize(value.session) +
        FfiConverterBytes.allocationSize(value.joinResponse) +
        FfiConverterSignalEventQueue.allocationSize(value.events) +
        0;
  }
}

class PendingExport {
  final int id;
  final ExportRequest request;
  PendingExport({required this.id, required this.request});
}

class FfiConverterPendingExport {
  static PendingExport lift(RustBuffer buf) {
    return FfiConverterPendingExport.read(buf.asUint8List()).value;
  }

  static LiftRetVal<PendingExport> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final id_lifted = FfiConverterUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final id = id_lifted.value;
    new_offset += id_lifted.bytesRead;
    final request_lifted = FfiConverterExportRequest.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final request = request_lifted.value;
    new_offset += request_lifted.bytesRead;
    return LiftRetVal(
      PendingExport(id: id, request: request),
      new_offset - buf.offsetInBytes,
    );
  }

  static RustBuffer lower(PendingExport value) {
    final total_length =
        FfiConverterUInt64.allocationSize(value.id) +
        FfiConverterExportRequest.allocationSize(value.request) +
        0;
    final buf = Uint8List(total_length);
    write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(PendingExport value, Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    new_offset += FfiConverterUInt64.write(
      value.id,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterExportRequest.write(
      value.request,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset - buf.offsetInBytes;
  }

  static int allocationSize(PendingExport value) {
    return FfiConverterUInt64.allocationSize(value.id) +
        FfiConverterExportRequest.allocationSize(value.request) +
        0;
  }
}

class DataTrackFrame {
  final Bytes payload;
  final int? userTimestamp;
  DataTrackFrame({required this.payload, this.userTimestamp});
}

class FfiConverterDataTrackFrame {
  static DataTrackFrame lift(RustBuffer buf) {
    return FfiConverterDataTrackFrame.read(buf.asUint8List()).value;
  }

  static LiftRetVal<DataTrackFrame> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final payload_lifted = FfiConverterBytes.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final payload = payload_lifted.value;
    new_offset += payload_lifted.bytesRead;
    final userTimestamp_lifted = FfiConverterOptionalUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final userTimestamp = userTimestamp_lifted.value;
    new_offset += userTimestamp_lifted.bytesRead;
    return LiftRetVal(
      DataTrackFrame(payload: payload, userTimestamp: userTimestamp),
      new_offset - buf.offsetInBytes,
    );
  }

  static RustBuffer lower(DataTrackFrame value) {
    final total_length =
        FfiConverterBytes.allocationSize(value.payload) +
        FfiConverterOptionalUInt64.allocationSize(value.userTimestamp) +
        0;
    final buf = Uint8List(total_length);
    write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(DataTrackFrame value, Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    new_offset += FfiConverterBytes.write(
      value.payload,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalUInt64.write(
      value.userTimestamp,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset - buf.offsetInBytes;
  }

  static int allocationSize(DataTrackFrame value) {
    return FfiConverterBytes.allocationSize(value.payload) +
        FfiConverterOptionalUInt64.allocationSize(value.userTimestamp) +
        0;
  }
}

class DataTrackInfo {
  final DataTrackSid sid;
  final String name;
  final bool usesE2ee;
  final DataTrackSchemaId? schema;
  final DataTrackFrameEncoding? frameEncoding;
  DataTrackInfo({
    required this.sid,
    required this.name,
    required this.usesE2ee,
    this.schema,
    this.frameEncoding,
  });
}

class FfiConverterDataTrackInfo {
  static DataTrackInfo lift(RustBuffer buf) {
    return FfiConverterDataTrackInfo.read(buf.asUint8List()).value;
  }

  static LiftRetVal<DataTrackInfo> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final sid_lifted = FfiConverterDataTrackSid.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final sid = sid_lifted.value;
    new_offset += sid_lifted.bytesRead;
    final name_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final name = name_lifted.value;
    new_offset += name_lifted.bytesRead;
    final usesE2ee_lifted = FfiConverterBool.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final usesE2ee = usesE2ee_lifted.value;
    new_offset += usesE2ee_lifted.bytesRead;
    final schema_lifted = FfiConverterOptionalDataTrackSchemaId.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final schema = schema_lifted.value;
    new_offset += schema_lifted.bytesRead;
    final frameEncoding_lifted =
        FfiConverterOptionalDataTrackFrameEncoding.read(
          Uint8List.view(buf.buffer, new_offset),
        );
    final frameEncoding = frameEncoding_lifted.value;
    new_offset += frameEncoding_lifted.bytesRead;
    return LiftRetVal(
      DataTrackInfo(
        sid: sid,
        name: name,
        usesE2ee: usesE2ee,
        schema: schema,
        frameEncoding: frameEncoding,
      ),
      new_offset - buf.offsetInBytes,
    );
  }

  static RustBuffer lower(DataTrackInfo value) {
    final total_length =
        FfiConverterDataTrackSid.allocationSize(value.sid) +
        FfiConverterString.allocationSize(value.name) +
        FfiConverterBool.allocationSize(value.usesE2ee) +
        FfiConverterOptionalDataTrackSchemaId.allocationSize(value.schema) +
        FfiConverterOptionalDataTrackFrameEncoding.allocationSize(
          value.frameEncoding,
        ) +
        0;
    final buf = Uint8List(total_length);
    write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(DataTrackInfo value, Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    new_offset += FfiConverterDataTrackSid.write(
      value.sid,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterString.write(
      value.name,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterBool.write(
      value.usesE2ee,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalDataTrackSchemaId.write(
      value.schema,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalDataTrackFrameEncoding.write(
      value.frameEncoding,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset - buf.offsetInBytes;
  }

  static int allocationSize(DataTrackInfo value) {
    return FfiConverterDataTrackSid.allocationSize(value.sid) +
        FfiConverterString.allocationSize(value.name) +
        FfiConverterBool.allocationSize(value.usesE2ee) +
        FfiConverterOptionalDataTrackSchemaId.allocationSize(value.schema) +
        FfiConverterOptionalDataTrackFrameEncoding.allocationSize(
          value.frameEncoding,
        ) +
        0;
  }
}

class DataTrackSchemaId {
  final String name;
  final DataTrackSchemaEncoding encoding;
  DataTrackSchemaId({required this.name, required this.encoding});
}

class FfiConverterDataTrackSchemaId {
  static DataTrackSchemaId lift(RustBuffer buf) {
    return FfiConverterDataTrackSchemaId.read(buf.asUint8List()).value;
  }

  static LiftRetVal<DataTrackSchemaId> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final name_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final name = name_lifted.value;
    new_offset += name_lifted.bytesRead;
    final encoding_lifted = FfiConverterDataTrackSchemaEncoding.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final encoding = encoding_lifted.value;
    new_offset += encoding_lifted.bytesRead;
    return LiftRetVal(
      DataTrackSchemaId(name: name, encoding: encoding),
      new_offset - buf.offsetInBytes,
    );
  }

  static RustBuffer lower(DataTrackSchemaId value) {
    final total_length =
        FfiConverterString.allocationSize(value.name) +
        FfiConverterDataTrackSchemaEncoding.allocationSize(value.encoding) +
        0;
    final buf = Uint8List(total_length);
    write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(DataTrackSchemaId value, Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    new_offset += FfiConverterString.write(
      value.name,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterDataTrackSchemaEncoding.write(
      value.encoding,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset - buf.offsetInBytes;
  }

  static int allocationSize(DataTrackSchemaId value) {
    return FfiConverterString.allocationSize(value.name) +
        FfiConverterDataTrackSchemaEncoding.allocationSize(value.encoding) +
        0;
  }
}

class DataTrackOptions {
  final String name;
  final DataTrackSchemaId? schema;
  final DataTrackFrameEncoding? frameEncoding;
  DataTrackOptions({
    required this.name,
    this.schema = null,
    this.frameEncoding = null,
  });
}

class FfiConverterDataTrackOptions {
  static DataTrackOptions lift(RustBuffer buf) {
    return FfiConverterDataTrackOptions.read(buf.asUint8List()).value;
  }

  static LiftRetVal<DataTrackOptions> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final name_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final name = name_lifted.value;
    new_offset += name_lifted.bytesRead;
    final schema_lifted = FfiConverterOptionalDataTrackSchemaId.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final schema = schema_lifted.value;
    new_offset += schema_lifted.bytesRead;
    final frameEncoding_lifted =
        FfiConverterOptionalDataTrackFrameEncoding.read(
          Uint8List.view(buf.buffer, new_offset),
        );
    final frameEncoding = frameEncoding_lifted.value;
    new_offset += frameEncoding_lifted.bytesRead;
    return LiftRetVal(
      DataTrackOptions(
        name: name,
        schema: schema,
        frameEncoding: frameEncoding,
      ),
      new_offset - buf.offsetInBytes,
    );
  }

  static RustBuffer lower(DataTrackOptions value) {
    final total_length =
        FfiConverterString.allocationSize(value.name) +
        FfiConverterOptionalDataTrackSchemaId.allocationSize(value.schema) +
        FfiConverterOptionalDataTrackFrameEncoding.allocationSize(
          value.frameEncoding,
        ) +
        0;
    final buf = Uint8List(total_length);
    write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(DataTrackOptions value, Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    new_offset += FfiConverterString.write(
      value.name,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalDataTrackSchemaId.write(
      value.schema,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalDataTrackFrameEncoding.write(
      value.frameEncoding,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset - buf.offsetInBytes;
  }

  static int allocationSize(DataTrackOptions value) {
    return FfiConverterString.allocationSize(value.name) +
        FfiConverterOptionalDataTrackSchemaId.allocationSize(value.schema) +
        FfiConverterOptionalDataTrackFrameEncoding.allocationSize(
          value.frameEncoding,
        ) +
        0;
  }
}

class DataTrackSubscribeOptions {
  final int bufferSize;
  DataTrackSubscribeOptions({this.bufferSize = 16});
}

class FfiConverterDataTrackSubscribeOptions {
  static DataTrackSubscribeOptions lift(RustBuffer buf) {
    return FfiConverterDataTrackSubscribeOptions.read(buf.asUint8List()).value;
  }

  static LiftRetVal<DataTrackSubscribeOptions> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final bufferSize_lifted = FfiConverterUInt32.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final bufferSize = bufferSize_lifted.value;
    new_offset += bufferSize_lifted.bytesRead;
    return LiftRetVal(
      DataTrackSubscribeOptions(bufferSize: bufferSize),
      new_offset - buf.offsetInBytes,
    );
  }

  static RustBuffer lower(DataTrackSubscribeOptions value) {
    final total_length =
        FfiConverterUInt32.allocationSize(value.bufferSize) + 0;
    final buf = Uint8List(total_length);
    write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(DataTrackSubscribeOptions value, Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    new_offset += FfiConverterUInt32.write(
      value.bufferSize,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset - buf.offsetInBytes;
  }

  static int allocationSize(DataTrackSubscribeOptions value) {
    return FfiConverterUInt32.allocationSize(value.bufferSize) + 0;
  }
}

class RemoteDataTrackPipelineOptions {
  final int? maxPartialFrames;
  RemoteDataTrackPipelineOptions({this.maxPartialFrames = null});
}

class FfiConverterRemoteDataTrackPipelineOptions {
  static RemoteDataTrackPipelineOptions lift(RustBuffer buf) {
    return FfiConverterRemoteDataTrackPipelineOptions.read(buf.asUint8List())
        .value;
  }

  static LiftRetVal<RemoteDataTrackPipelineOptions> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final maxPartialFrames_lifted = FfiConverterOptionalUInt32.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final maxPartialFrames = maxPartialFrames_lifted.value;
    new_offset += maxPartialFrames_lifted.bytesRead;
    return LiftRetVal(
      RemoteDataTrackPipelineOptions(maxPartialFrames: maxPartialFrames),
      new_offset - buf.offsetInBytes,
    );
  }

  static RustBuffer lower(RemoteDataTrackPipelineOptions value) {
    final total_length =
        FfiConverterOptionalUInt32.allocationSize(value.maxPartialFrames) + 0;
    final buf = Uint8List(total_length);
    write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(RemoteDataTrackPipelineOptions value, Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    new_offset += FfiConverterOptionalUInt32.write(
      value.maxPartialFrames,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset - buf.offsetInBytes;
  }

  static int allocationSize(RemoteDataTrackPipelineOptions value) {
    return FfiConverterOptionalUInt32.allocationSize(value.maxPartialFrames) +
        0;
  }
}

enum AccessTokenException implements Exception {
  invalidKeys,
  invalidEnv,
  invalidClaims,
  encoding,
}

class FfiConverterAccessTokenException {
  static LiftRetVal<AccessTokenException> read(Uint8List buf) {
    final index = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    switch (index) {
      case 1:
        return LiftRetVal(AccessTokenException.invalidKeys, 4);
      case 2:
        return LiftRetVal(AccessTokenException.invalidEnv, 4);
      case 3:
        return LiftRetVal(AccessTokenException.invalidClaims, 4);
      case 4:
        return LiftRetVal(AccessTokenException.encoding, 4);
      default:
        throw UniffiInternalError(
          UniffiInternalError.unexpectedEnumCase,
          "Unable to determine enum variant",
        );
    }
  }

  static AccessTokenException lift(RustBuffer buffer) {
    return FfiConverterAccessTokenException.read(buffer.asUint8List()).value;
  }

  static RustBuffer lower(AccessTokenException input) {
    return toRustBuffer(createUint8ListFromInt(input.index + 1));
  }

  static int allocationSize(AccessTokenException _value) {
    return 4;
  }

  static int write(AccessTokenException value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, value.index + 1);
    return 4;
  }
}

class AccessTokenExceptionErrorHandler
    extends UniffiRustCallStatusErrorHandler {
  @override
  Exception lift(RustBuffer errorBuf) {
    return FfiConverterAccessTokenException.lift(errorBuf);
  }
}

final AccessTokenExceptionErrorHandler accessTokenExceptionErrorHandler =
    AccessTokenExceptionErrorHandler();

enum ClientCapability { unused, packetTrailer, compressionDeflateRaw }

class FfiConverterClientCapability {
  static LiftRetVal<ClientCapability> read(Uint8List buf) {
    final index = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    switch (index) {
      case 1:
        return LiftRetVal(ClientCapability.unused, 4);
      case 2:
        return LiftRetVal(ClientCapability.packetTrailer, 4);
      case 3:
        return LiftRetVal(ClientCapability.compressionDeflateRaw, 4);
      default:
        throw UniffiInternalError(
          UniffiInternalError.unexpectedEnumCase,
          "Unable to determine enum variant",
        );
    }
  }

  static ClientCapability lift(RustBuffer buffer) {
    return FfiConverterClientCapability.read(buffer.asUint8List()).value;
  }

  static RustBuffer lower(ClientCapability input) {
    return toRustBuffer(createUint8ListFromInt(input.index + 1));
  }

  static int allocationSize(ClientCapability _value) {
    return 4;
  }

  static int write(ClientCapability value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, value.index + 1);
    return 4;
  }
}

abstract class DataStreamException implements Exception {
  RustBuffer lower();
  int allocationSize();
  int write(Uint8List buf);
}

class FfiConverterDataStreamException {
  static DataStreamException lift(RustBuffer buffer) {
    return FfiConverterDataStreamException.read(buffer.asUint8List()).value;
  }

  static LiftRetVal<DataStreamException> read(Uint8List buf) {
    final index = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    final subview = Uint8List.view(buf.buffer, buf.offsetInBytes + 4);
    switch (index) {
      case 1:
        final lifted = AlreadyClosedDataStreamException.read(subview);
        return LiftRetVal<DataStreamException>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 2:
        final lifted = AbnormalEndDataStreamException.read(subview);
        return LiftRetVal<DataStreamException>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 3:
        final lifted = Utf8DataStreamException.read(subview);
        return LiftRetVal<DataStreamException>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 4:
        final lifted = InvalidHeaderDataStreamException.read(subview);
        return LiftRetVal<DataStreamException>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 5:
        final lifted = MissedChunkDataStreamException.read(subview);
        return LiftRetVal<DataStreamException>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 6:
        final lifted = LengthExceededDataStreamException.read(subview);
        return LiftRetVal<DataStreamException>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 7:
        final lifted = IncompleteDataStreamException.read(subview);
        return LiftRetVal<DataStreamException>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 8:
        final lifted = SendFailedDataStreamException.read(subview);
        return LiftRetVal<DataStreamException>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 9:
        final lifted = IoDataStreamException.read(subview);
        return LiftRetVal<DataStreamException>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 10:
        final lifted = InternalDataStreamException.read(subview);
        return LiftRetVal<DataStreamException>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 11:
        final lifted = EncryptionTypeMismatchDataStreamException.read(subview);
        return LiftRetVal<DataStreamException>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 12:
        final lifted = HeaderTooLargeDataStreamException.read(subview);
        return LiftRetVal<DataStreamException>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 13:
        final lifted = PayloadTooLargeDataStreamException.read(subview);
        return LiftRetVal<DataStreamException>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 14:
        final lifted = DecompressionDataStreamException.read(subview);
        return LiftRetVal<DataStreamException>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 15:
        final lifted = InvalidFileNameDataStreamException.read(subview);
        return LiftRetVal<DataStreamException>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      default:
        throw UniffiInternalError(
          UniffiInternalError.unexpectedEnumCase,
          "Unable to determine enum variant",
        );
    }
  }

  static RustBuffer lower(DataStreamException value) {
    return value.lower();
  }

  static int allocationSize(DataStreamException value) {
    return value.allocationSize();
  }

  static int write(DataStreamException value, Uint8List buf) {
    return value.write(buf) - buf.offsetInBytes;
  }
}

class AlreadyClosedDataStreamException extends DataStreamException {
  AlreadyClosedDataStreamException();
  AlreadyClosedDataStreamException._();
  static LiftRetVal<AlreadyClosedDataStreamException> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    return LiftRetVal(AlreadyClosedDataStreamException._(), new_offset);
  }

  @override
  RustBuffer lower() {
    final buf = Uint8List(allocationSize());
    write(buf);
    return toRustBuffer(buf);
  }

  @override
  int allocationSize() {
    return 4;
  }

  @override
  int write(Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, 1);
    int new_offset = buf.offsetInBytes + 4;
    return new_offset;
  }

  @override
  String toString() {
    return "AlreadyClosedDataStreamException";
  }
}

class AbnormalEndDataStreamException extends DataStreamException {
  final String reason;
  AbnormalEndDataStreamException(String this.reason);
  AbnormalEndDataStreamException._(String this.reason);
  static LiftRetVal<AbnormalEndDataStreamException> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final reason_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final reason = reason_lifted.value;
    new_offset += reason_lifted.bytesRead;
    return LiftRetVal(AbnormalEndDataStreamException._(reason), new_offset);
  }

  @override
  RustBuffer lower() {
    final buf = Uint8List(allocationSize());
    write(buf);
    return toRustBuffer(buf);
  }

  @override
  int allocationSize() {
    return FfiConverterString.allocationSize(reason) + 4;
  }

  @override
  int write(Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, 2);
    int new_offset = buf.offsetInBytes + 4;
    new_offset += FfiConverterString.write(
      reason,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset;
  }

  @override
  String toString() {
    return "AbnormalEndDataStreamException($reason)";
  }
}

class Utf8DataStreamException extends DataStreamException {
  final String reason;
  Utf8DataStreamException(String this.reason);
  Utf8DataStreamException._(String this.reason);
  static LiftRetVal<Utf8DataStreamException> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final reason_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final reason = reason_lifted.value;
    new_offset += reason_lifted.bytesRead;
    return LiftRetVal(Utf8DataStreamException._(reason), new_offset);
  }

  @override
  RustBuffer lower() {
    final buf = Uint8List(allocationSize());
    write(buf);
    return toRustBuffer(buf);
  }

  @override
  int allocationSize() {
    return FfiConverterString.allocationSize(reason) + 4;
  }

  @override
  int write(Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, 3);
    int new_offset = buf.offsetInBytes + 4;
    new_offset += FfiConverterString.write(
      reason,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset;
  }

  @override
  String toString() {
    return "Utf8DataStreamException($reason)";
  }
}

class InvalidHeaderDataStreamException extends DataStreamException {
  InvalidHeaderDataStreamException();
  InvalidHeaderDataStreamException._();
  static LiftRetVal<InvalidHeaderDataStreamException> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    return LiftRetVal(InvalidHeaderDataStreamException._(), new_offset);
  }

  @override
  RustBuffer lower() {
    final buf = Uint8List(allocationSize());
    write(buf);
    return toRustBuffer(buf);
  }

  @override
  int allocationSize() {
    return 4;
  }

  @override
  int write(Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, 4);
    int new_offset = buf.offsetInBytes + 4;
    return new_offset;
  }

  @override
  String toString() {
    return "InvalidHeaderDataStreamException";
  }
}

class MissedChunkDataStreamException extends DataStreamException {
  MissedChunkDataStreamException();
  MissedChunkDataStreamException._();
  static LiftRetVal<MissedChunkDataStreamException> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    return LiftRetVal(MissedChunkDataStreamException._(), new_offset);
  }

  @override
  RustBuffer lower() {
    final buf = Uint8List(allocationSize());
    write(buf);
    return toRustBuffer(buf);
  }

  @override
  int allocationSize() {
    return 4;
  }

  @override
  int write(Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, 5);
    int new_offset = buf.offsetInBytes + 4;
    return new_offset;
  }

  @override
  String toString() {
    return "MissedChunkDataStreamException";
  }
}

class LengthExceededDataStreamException extends DataStreamException {
  LengthExceededDataStreamException();
  LengthExceededDataStreamException._();
  static LiftRetVal<LengthExceededDataStreamException> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    return LiftRetVal(LengthExceededDataStreamException._(), new_offset);
  }

  @override
  RustBuffer lower() {
    final buf = Uint8List(allocationSize());
    write(buf);
    return toRustBuffer(buf);
  }

  @override
  int allocationSize() {
    return 4;
  }

  @override
  int write(Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, 6);
    int new_offset = buf.offsetInBytes + 4;
    return new_offset;
  }

  @override
  String toString() {
    return "LengthExceededDataStreamException";
  }
}

class IncompleteDataStreamException extends DataStreamException {
  IncompleteDataStreamException();
  IncompleteDataStreamException._();
  static LiftRetVal<IncompleteDataStreamException> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    return LiftRetVal(IncompleteDataStreamException._(), new_offset);
  }

  @override
  RustBuffer lower() {
    final buf = Uint8List(allocationSize());
    write(buf);
    return toRustBuffer(buf);
  }

  @override
  int allocationSize() {
    return 4;
  }

  @override
  int write(Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, 7);
    int new_offset = buf.offsetInBytes + 4;
    return new_offset;
  }

  @override
  String toString() {
    return "IncompleteDataStreamException";
  }
}

class SendFailedDataStreamException extends DataStreamException {
  SendFailedDataStreamException();
  SendFailedDataStreamException._();
  static LiftRetVal<SendFailedDataStreamException> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    return LiftRetVal(SendFailedDataStreamException._(), new_offset);
  }

  @override
  RustBuffer lower() {
    final buf = Uint8List(allocationSize());
    write(buf);
    return toRustBuffer(buf);
  }

  @override
  int allocationSize() {
    return 4;
  }

  @override
  int write(Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, 8);
    int new_offset = buf.offsetInBytes + 4;
    return new_offset;
  }

  @override
  String toString() {
    return "SendFailedDataStreamException";
  }
}

class IoDataStreamException extends DataStreamException {
  final String reason;
  IoDataStreamException(String this.reason);
  IoDataStreamException._(String this.reason);
  static LiftRetVal<IoDataStreamException> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final reason_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final reason = reason_lifted.value;
    new_offset += reason_lifted.bytesRead;
    return LiftRetVal(IoDataStreamException._(reason), new_offset);
  }

  @override
  RustBuffer lower() {
    final buf = Uint8List(allocationSize());
    write(buf);
    return toRustBuffer(buf);
  }

  @override
  int allocationSize() {
    return FfiConverterString.allocationSize(reason) + 4;
  }

  @override
  int write(Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, 9);
    int new_offset = buf.offsetInBytes + 4;
    new_offset += FfiConverterString.write(
      reason,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset;
  }

  @override
  String toString() {
    return "IoDataStreamException($reason)";
  }
}

class InternalDataStreamException extends DataStreamException {
  InternalDataStreamException();
  InternalDataStreamException._();
  static LiftRetVal<InternalDataStreamException> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    return LiftRetVal(InternalDataStreamException._(), new_offset);
  }

  @override
  RustBuffer lower() {
    final buf = Uint8List(allocationSize());
    write(buf);
    return toRustBuffer(buf);
  }

  @override
  int allocationSize() {
    return 4;
  }

  @override
  int write(Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, 10);
    int new_offset = buf.offsetInBytes + 4;
    return new_offset;
  }

  @override
  String toString() {
    return "InternalDataStreamException";
  }
}

class EncryptionTypeMismatchDataStreamException extends DataStreamException {
  final EncryptionType expected;
  final EncryptionType received;
  EncryptionTypeMismatchDataStreamException({
    required EncryptionType this.expected,
    required EncryptionType this.received,
  });
  EncryptionTypeMismatchDataStreamException._(
    EncryptionType this.expected,
    EncryptionType this.received,
  );
  static LiftRetVal<EncryptionTypeMismatchDataStreamException> read(
    Uint8List buf,
  ) {
    int new_offset = buf.offsetInBytes;
    final expected_lifted = FfiConverterEncryptionType.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final expected = expected_lifted.value;
    new_offset += expected_lifted.bytesRead;
    final received_lifted = FfiConverterEncryptionType.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final received = received_lifted.value;
    new_offset += received_lifted.bytesRead;
    return LiftRetVal(
      EncryptionTypeMismatchDataStreamException._(expected, received),
      new_offset,
    );
  }

  @override
  RustBuffer lower() {
    final buf = Uint8List(allocationSize());
    write(buf);
    return toRustBuffer(buf);
  }

  @override
  int allocationSize() {
    return FfiConverterEncryptionType.allocationSize(expected) +
        FfiConverterEncryptionType.allocationSize(received) +
        4;
  }

  @override
  int write(Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, 11);
    int new_offset = buf.offsetInBytes + 4;
    new_offset += FfiConverterEncryptionType.write(
      expected,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterEncryptionType.write(
      received,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset;
  }

  @override
  String toString() {
    return "EncryptionTypeMismatchDataStreamException($expected, $received)";
  }
}

class HeaderTooLargeDataStreamException extends DataStreamException {
  HeaderTooLargeDataStreamException();
  HeaderTooLargeDataStreamException._();
  static LiftRetVal<HeaderTooLargeDataStreamException> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    return LiftRetVal(HeaderTooLargeDataStreamException._(), new_offset);
  }

  @override
  RustBuffer lower() {
    final buf = Uint8List(allocationSize());
    write(buf);
    return toRustBuffer(buf);
  }

  @override
  int allocationSize() {
    return 4;
  }

  @override
  int write(Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, 12);
    int new_offset = buf.offsetInBytes + 4;
    return new_offset;
  }

  @override
  String toString() {
    return "HeaderTooLargeDataStreamException";
  }
}

class PayloadTooLargeDataStreamException extends DataStreamException {
  PayloadTooLargeDataStreamException();
  PayloadTooLargeDataStreamException._();
  static LiftRetVal<PayloadTooLargeDataStreamException> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    return LiftRetVal(PayloadTooLargeDataStreamException._(), new_offset);
  }

  @override
  RustBuffer lower() {
    final buf = Uint8List(allocationSize());
    write(buf);
    return toRustBuffer(buf);
  }

  @override
  int allocationSize() {
    return 4;
  }

  @override
  int write(Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, 13);
    int new_offset = buf.offsetInBytes + 4;
    return new_offset;
  }

  @override
  String toString() {
    return "PayloadTooLargeDataStreamException";
  }
}

class DecompressionDataStreamException extends DataStreamException {
  DecompressionDataStreamException();
  DecompressionDataStreamException._();
  static LiftRetVal<DecompressionDataStreamException> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    return LiftRetVal(DecompressionDataStreamException._(), new_offset);
  }

  @override
  RustBuffer lower() {
    final buf = Uint8List(allocationSize());
    write(buf);
    return toRustBuffer(buf);
  }

  @override
  int allocationSize() {
    return 4;
  }

  @override
  int write(Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, 14);
    int new_offset = buf.offsetInBytes + 4;
    return new_offset;
  }

  @override
  String toString() {
    return "DecompressionDataStreamException";
  }
}

class InvalidFileNameDataStreamException extends DataStreamException {
  InvalidFileNameDataStreamException();
  InvalidFileNameDataStreamException._();
  static LiftRetVal<InvalidFileNameDataStreamException> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    return LiftRetVal(InvalidFileNameDataStreamException._(), new_offset);
  }

  @override
  RustBuffer lower() {
    final buf = Uint8List(allocationSize());
    write(buf);
    return toRustBuffer(buf);
  }

  @override
  int allocationSize() {
    return 4;
  }

  @override
  int write(Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, 15);
    int new_offset = buf.offsetInBytes + 4;
    return new_offset;
  }

  @override
  String toString() {
    return "InvalidFileNameDataStreamException";
  }
}

class DataStreamExceptionErrorHandler extends UniffiRustCallStatusErrorHandler {
  @override
  Exception lift(RustBuffer errorBuf) {
    return FfiConverterDataStreamException.lift(errorBuf);
  }
}

final DataStreamExceptionErrorHandler dataStreamExceptionErrorHandler =
    DataStreamExceptionErrorHandler();

enum EncryptionType { none, gcm, custom }

class FfiConverterEncryptionType {
  static LiftRetVal<EncryptionType> read(Uint8List buf) {
    final index = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    switch (index) {
      case 1:
        return LiftRetVal(EncryptionType.none, 4);
      case 2:
        return LiftRetVal(EncryptionType.gcm, 4);
      case 3:
        return LiftRetVal(EncryptionType.custom, 4);
      default:
        throw UniffiInternalError(
          UniffiInternalError.unexpectedEnumCase,
          "Unable to determine enum variant",
        );
    }
  }

  static EncryptionType lift(RustBuffer buffer) {
    return FfiConverterEncryptionType.read(buffer.asUint8List()).value;
  }

  static RustBuffer lower(EncryptionType input) {
    return toRustBuffer(createUint8ListFromInt(input.index + 1));
  }

  static int allocationSize(EncryptionType _value) {
    return 4;
  }

  static int write(EncryptionType value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, value.index + 1);
    return 4;
  }
}

enum OperationType { create, update, delete, reaction }

class FfiConverterOperationType {
  static LiftRetVal<OperationType> read(Uint8List buf) {
    final index = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    switch (index) {
      case 1:
        return LiftRetVal(OperationType.create, 4);
      case 2:
        return LiftRetVal(OperationType.update, 4);
      case 3:
        return LiftRetVal(OperationType.delete, 4);
      case 4:
        return LiftRetVal(OperationType.reaction, 4);
      default:
        throw UniffiInternalError(
          UniffiInternalError.unexpectedEnumCase,
          "Unable to determine enum variant",
        );
    }
  }

  static OperationType lift(RustBuffer buffer) {
    return FfiConverterOperationType.read(buffer.asUint8List()).value;
  }

  static RustBuffer lower(OperationType input) {
    return toRustBuffer(createUint8ListFromInt(input.index + 1));
  }

  static int allocationSize(OperationType _value) {
    return 4;
  }

  static int write(OperationType value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, value.index + 1);
    return 4;
  }
}

abstract class PacketDeliveryException implements Exception {
  RustBuffer lower();
  int allocationSize();
  int write(Uint8List buf);
}

class FfiConverterPacketDeliveryException {
  static PacketDeliveryException lift(RustBuffer buffer) {
    return FfiConverterPacketDeliveryException.read(buffer.asUint8List()).value;
  }

  static LiftRetVal<PacketDeliveryException> read(Uint8List buf) {
    final index = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    final subview = Uint8List.view(buf.buffer, buf.offsetInBytes + 4);
    switch (index) {
      case 1:
        final lifted = FailedPacketDeliveryException.read(subview);
        return LiftRetVal<PacketDeliveryException>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      default:
        throw UniffiInternalError(
          UniffiInternalError.unexpectedEnumCase,
          "Unable to determine enum variant",
        );
    }
  }

  static RustBuffer lower(PacketDeliveryException value) {
    return value.lower();
  }

  static int allocationSize(PacketDeliveryException value) {
    return value.allocationSize();
  }

  static int write(PacketDeliveryException value, Uint8List buf) {
    return value.write(buf) - buf.offsetInBytes;
  }
}

class FailedPacketDeliveryException extends PacketDeliveryException {
  final String reason;
  FailedPacketDeliveryException(String this.reason);
  FailedPacketDeliveryException._(String this.reason);
  static LiftRetVal<FailedPacketDeliveryException> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final reason_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final reason = reason_lifted.value;
    new_offset += reason_lifted.bytesRead;
    return LiftRetVal(FailedPacketDeliveryException._(reason), new_offset);
  }

  @override
  RustBuffer lower() {
    final buf = Uint8List(allocationSize());
    write(buf);
    return toRustBuffer(buf);
  }

  @override
  int allocationSize() {
    return FfiConverterString.allocationSize(reason) + 4;
  }

  @override
  int write(Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, 1);
    int new_offset = buf.offsetInBytes + 4;
    new_offset += FfiConverterString.write(
      reason,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset;
  }

  @override
  String toString() {
    return "FailedPacketDeliveryException($reason)";
  }
}

class PacketDeliveryExceptionErrorHandler
    extends UniffiRustCallStatusErrorHandler {
  @override
  Exception lift(RustBuffer errorBuf) {
    return FfiConverterPacketDeliveryException.lift(errorBuf);
  }
}

final PacketDeliveryExceptionErrorHandler packetDeliveryExceptionErrorHandler =
    PacketDeliveryExceptionErrorHandler();

enum HandleSignalResponseException implements Exception {
  decode,
  emptyMessage,
  unsupportedType,
  internal,
}

class FfiConverterHandleSignalResponseException {
  static LiftRetVal<HandleSignalResponseException> read(Uint8List buf) {
    final index = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    switch (index) {
      case 1:
        return LiftRetVal(HandleSignalResponseException.decode, 4);
      case 2:
        return LiftRetVal(HandleSignalResponseException.emptyMessage, 4);
      case 3:
        return LiftRetVal(HandleSignalResponseException.unsupportedType, 4);
      case 4:
        return LiftRetVal(HandleSignalResponseException.internal, 4);
      default:
        throw UniffiInternalError(
          UniffiInternalError.unexpectedEnumCase,
          "Unable to determine enum variant",
        );
    }
  }

  static HandleSignalResponseException lift(RustBuffer buffer) {
    return FfiConverterHandleSignalResponseException.read(buffer.asUint8List())
        .value;
  }

  static RustBuffer lower(HandleSignalResponseException input) {
    return toRustBuffer(createUint8ListFromInt(input.index + 1));
  }

  static int allocationSize(HandleSignalResponseException _value) {
    return 4;
  }

  static int write(HandleSignalResponseException value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, value.index + 1);
    return 4;
  }
}

class HandleSignalResponseExceptionErrorHandler
    extends UniffiRustCallStatusErrorHandler {
  @override
  Exception lift(RustBuffer errorBuf) {
    return FfiConverterHandleSignalResponseException.lift(errorBuf);
  }
}

final HandleSignalResponseExceptionErrorHandler
handleSignalResponseExceptionErrorHandler =
    HandleSignalResponseExceptionErrorHandler();

enum LogForwardFilter { off, error, warn, info, debug, trace }

class FfiConverterLogForwardFilter {
  static LiftRetVal<LogForwardFilter> read(Uint8List buf) {
    final index = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    switch (index) {
      case 1:
        return LiftRetVal(LogForwardFilter.off, 4);
      case 2:
        return LiftRetVal(LogForwardFilter.error, 4);
      case 3:
        return LiftRetVal(LogForwardFilter.warn, 4);
      case 4:
        return LiftRetVal(LogForwardFilter.info, 4);
      case 5:
        return LiftRetVal(LogForwardFilter.debug, 4);
      case 6:
        return LiftRetVal(LogForwardFilter.trace, 4);
      default:
        throw UniffiInternalError(
          UniffiInternalError.unexpectedEnumCase,
          "Unable to determine enum variant",
        );
    }
  }

  static LogForwardFilter lift(RustBuffer buffer) {
    return FfiConverterLogForwardFilter.read(buffer.asUint8List()).value;
  }

  static RustBuffer lower(LogForwardFilter input) {
    return toRustBuffer(createUint8ListFromInt(input.index + 1));
  }

  static int allocationSize(LogForwardFilter _value) {
    return 4;
  }

  static int write(LogForwardFilter value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, value.index + 1);
    return 4;
  }
}

enum LogForwardLevel { error, warn, info, debug, trace }

class FfiConverterLogForwardLevel {
  static LiftRetVal<LogForwardLevel> read(Uint8List buf) {
    final index = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    switch (index) {
      case 1:
        return LiftRetVal(LogForwardLevel.error, 4);
      case 2:
        return LiftRetVal(LogForwardLevel.warn, 4);
      case 3:
        return LiftRetVal(LogForwardLevel.info, 4);
      case 4:
        return LiftRetVal(LogForwardLevel.debug, 4);
      case 5:
        return LiftRetVal(LogForwardLevel.trace, 4);
      default:
        throw UniffiInternalError(
          UniffiInternalError.unexpectedEnumCase,
          "Unable to determine enum variant",
        );
    }
  }

  static LogForwardLevel lift(RustBuffer buffer) {
    return FfiConverterLogForwardLevel.read(buffer.asUint8List()).value;
  }

  static RustBuffer lower(LogForwardLevel input) {
    return toRustBuffer(createUint8ListFromInt(input.index + 1));
  }

  static int allocationSize(LogForwardLevel _value) {
    return 4;
  }

  static int write(LogForwardLevel value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, value.index + 1);
    return 4;
  }
}

enum ReconnectReason {
  unknown,
  signalDisconnected,
  publisherFailed,
  subscriberFailed,
  switchCandidate,
}

class FfiConverterReconnectReason {
  static LiftRetVal<ReconnectReason> read(Uint8List buf) {
    final index = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    switch (index) {
      case 1:
        return LiftRetVal(ReconnectReason.unknown, 4);
      case 2:
        return LiftRetVal(ReconnectReason.signalDisconnected, 4);
      case 3:
        return LiftRetVal(ReconnectReason.publisherFailed, 4);
      case 4:
        return LiftRetVal(ReconnectReason.subscriberFailed, 4);
      case 5:
        return LiftRetVal(ReconnectReason.switchCandidate, 4);
      default:
        throw UniffiInternalError(
          UniffiInternalError.unexpectedEnumCase,
          "Unable to determine enum variant",
        );
    }
  }

  static ReconnectReason lift(RustBuffer buffer) {
    return FfiConverterReconnectReason.read(buffer.asUint8List()).value;
  }

  static RustBuffer lower(ReconnectReason input) {
    return toRustBuffer(createUint8ListFromInt(input.index + 1));
  }

  static int allocationSize(ReconnectReason _value) {
    return 4;
  }

  static int write(ReconnectReason value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, value.index + 1);
    return 4;
  }
}

abstract class SignalException implements Exception {
  RustBuffer lower();
  int allocationSize();
  int write(Uint8List buf);
}

class FfiConverterSignalException {
  static SignalException lift(RustBuffer buffer) {
    return FfiConverterSignalException.read(buffer.asUint8List()).value;
  }

  static LiftRetVal<SignalException> read(Uint8List buf) {
    final index = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    final subview = Uint8List.view(buf.buffer, buf.offsetInBytes + 4);
    switch (index) {
      case 1:
        final lifted = ClientSignalException.read(subview);
        return LiftRetVal<SignalException>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 2:
        final lifted = ServerSignalException.read(subview);
        return LiftRetVal<SignalException>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 3:
        final lifted = HandshakeSignalException.read(subview);
        return LiftRetVal<SignalException>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 4:
        final lifted = TransportNotConfiguredSignalException.read(subview);
        return LiftRetVal<SignalException>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 5:
        final lifted = LeaveRequestSignalException.read(subview);
        return LiftRetVal<SignalException>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 6:
        final lifted = InvalidInputSignalException.read(subview);
        return LiftRetVal<SignalException>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 7:
        final lifted = OtherSignalException.read(subview);
        return LiftRetVal<SignalException>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      default:
        throw UniffiInternalError(
          UniffiInternalError.unexpectedEnumCase,
          "Unable to determine enum variant",
        );
    }
  }

  static RustBuffer lower(SignalException value) {
    return value.lower();
  }

  static int allocationSize(SignalException value) {
    return value.allocationSize();
  }

  static int write(SignalException value, Uint8List buf) {
    return value.write(buf) - buf.offsetInBytes;
  }
}

class ClientSignalException extends SignalException {
  final int status;
  final String body;
  ClientSignalException({required int this.status, required String this.body});
  ClientSignalException._(int this.status, String this.body);
  static LiftRetVal<ClientSignalException> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final status_lifted = FfiConverterUInt16.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final status = status_lifted.value;
    new_offset += status_lifted.bytesRead;
    final body_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final body = body_lifted.value;
    new_offset += body_lifted.bytesRead;
    return LiftRetVal(ClientSignalException._(status, body), new_offset);
  }

  @override
  RustBuffer lower() {
    final buf = Uint8List(allocationSize());
    write(buf);
    return toRustBuffer(buf);
  }

  @override
  int allocationSize() {
    return FfiConverterUInt16.allocationSize(status) +
        FfiConverterString.allocationSize(body) +
        4;
  }

  @override
  int write(Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, 1);
    int new_offset = buf.offsetInBytes + 4;
    new_offset += FfiConverterUInt16.write(
      status,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterString.write(
      body,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset;
  }

  @override
  String toString() {
    return "ClientSignalException($status, $body)";
  }
}

class ServerSignalException extends SignalException {
  final int status;
  final String body;
  ServerSignalException({required int this.status, required String this.body});
  ServerSignalException._(int this.status, String this.body);
  static LiftRetVal<ServerSignalException> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final status_lifted = FfiConverterUInt16.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final status = status_lifted.value;
    new_offset += status_lifted.bytesRead;
    final body_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final body = body_lifted.value;
    new_offset += body_lifted.bytesRead;
    return LiftRetVal(ServerSignalException._(status, body), new_offset);
  }

  @override
  RustBuffer lower() {
    final buf = Uint8List(allocationSize());
    write(buf);
    return toRustBuffer(buf);
  }

  @override
  int allocationSize() {
    return FfiConverterUInt16.allocationSize(status) +
        FfiConverterString.allocationSize(body) +
        4;
  }

  @override
  int write(Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, 2);
    int new_offset = buf.offsetInBytes + 4;
    new_offset += FfiConverterUInt16.write(
      status,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterString.write(
      body,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset;
  }

  @override
  String toString() {
    return "ServerSignalException($status, $body)";
  }
}

class HandshakeSignalException extends SignalException {
  final int status;
  HandshakeSignalException(int this.status);
  HandshakeSignalException._(int this.status);
  static LiftRetVal<HandshakeSignalException> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final status_lifted = FfiConverterUInt16.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final status = status_lifted.value;
    new_offset += status_lifted.bytesRead;
    return LiftRetVal(HandshakeSignalException._(status), new_offset);
  }

  @override
  RustBuffer lower() {
    final buf = Uint8List(allocationSize());
    write(buf);
    return toRustBuffer(buf);
  }

  @override
  int allocationSize() {
    return FfiConverterUInt16.allocationSize(status) + 4;
  }

  @override
  int write(Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, 3);
    int new_offset = buf.offsetInBytes + 4;
    new_offset += FfiConverterUInt16.write(
      status,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset;
  }

  @override
  String toString() {
    return "HandshakeSignalException($status)";
  }
}

class TransportNotConfiguredSignalException extends SignalException {
  TransportNotConfiguredSignalException();
  TransportNotConfiguredSignalException._();
  static LiftRetVal<TransportNotConfiguredSignalException> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    return LiftRetVal(TransportNotConfiguredSignalException._(), new_offset);
  }

  @override
  RustBuffer lower() {
    final buf = Uint8List(allocationSize());
    write(buf);
    return toRustBuffer(buf);
  }

  @override
  int allocationSize() {
    return 4;
  }

  @override
  int write(Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, 4);
    int new_offset = buf.offsetInBytes + 4;
    return new_offset;
  }

  @override
  String toString() {
    return "TransportNotConfiguredSignalException";
  }
}

class LeaveRequestSignalException extends SignalException {
  final int disconnectReason;
  final int action;
  LeaveRequestSignalException({
    required int this.disconnectReason,
    required int this.action,
  });
  LeaveRequestSignalException._(int this.disconnectReason, int this.action);
  static LiftRetVal<LeaveRequestSignalException> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final disconnectReason_lifted = FfiConverterInt32.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final disconnectReason = disconnectReason_lifted.value;
    new_offset += disconnectReason_lifted.bytesRead;
    final action_lifted = FfiConverterInt32.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final action = action_lifted.value;
    new_offset += action_lifted.bytesRead;
    return LiftRetVal(
      LeaveRequestSignalException._(disconnectReason, action),
      new_offset,
    );
  }

  @override
  RustBuffer lower() {
    final buf = Uint8List(allocationSize());
    write(buf);
    return toRustBuffer(buf);
  }

  @override
  int allocationSize() {
    return FfiConverterInt32.allocationSize(disconnectReason) +
        FfiConverterInt32.allocationSize(action) +
        4;
  }

  @override
  int write(Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, 5);
    int new_offset = buf.offsetInBytes + 4;
    new_offset += FfiConverterInt32.write(
      disconnectReason,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterInt32.write(
      action,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset;
  }

  @override
  String toString() {
    return "LeaveRequestSignalException($disconnectReason, $action)";
  }
}

class InvalidInputSignalException extends SignalException {
  final String reason;
  InvalidInputSignalException(String this.reason);
  InvalidInputSignalException._(String this.reason);
  static LiftRetVal<InvalidInputSignalException> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final reason_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final reason = reason_lifted.value;
    new_offset += reason_lifted.bytesRead;
    return LiftRetVal(InvalidInputSignalException._(reason), new_offset);
  }

  @override
  RustBuffer lower() {
    final buf = Uint8List(allocationSize());
    write(buf);
    return toRustBuffer(buf);
  }

  @override
  int allocationSize() {
    return FfiConverterString.allocationSize(reason) + 4;
  }

  @override
  int write(Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, 6);
    int new_offset = buf.offsetInBytes + 4;
    new_offset += FfiConverterString.write(
      reason,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset;
  }

  @override
  String toString() {
    return "InvalidInputSignalException($reason)";
  }
}

class OtherSignalException extends SignalException {
  final String reason;
  OtherSignalException(String this.reason);
  OtherSignalException._(String this.reason);
  static LiftRetVal<OtherSignalException> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final reason_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final reason = reason_lifted.value;
    new_offset += reason_lifted.bytesRead;
    return LiftRetVal(OtherSignalException._(reason), new_offset);
  }

  @override
  RustBuffer lower() {
    final buf = Uint8List(allocationSize());
    write(buf);
    return toRustBuffer(buf);
  }

  @override
  int allocationSize() {
    return FfiConverterString.allocationSize(reason) + 4;
  }

  @override
  int write(Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, 7);
    int new_offset = buf.offsetInBytes + 4;
    new_offset += FfiConverterString.write(
      reason,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset;
  }

  @override
  String toString() {
    return "OtherSignalException($reason)";
  }
}

class SignalExceptionErrorHandler extends UniffiRustCallStatusErrorHandler {
  @override
  Exception lift(RustBuffer errorBuf) {
    return FfiConverterSignalException.lift(errorBuf);
  }
}

final SignalExceptionErrorHandler signalExceptionErrorHandler =
    SignalExceptionErrorHandler();

abstract class SignalEvent {
  RustBuffer lower();
  int allocationSize();
  int write(Uint8List buf);
}

class FfiConverterSignalEvent {
  static SignalEvent lift(RustBuffer buffer) {
    return FfiConverterSignalEvent.read(buffer.asUint8List()).value;
  }

  static LiftRetVal<SignalEvent> read(Uint8List buf) {
    final index = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    final subview = Uint8List.view(buf.buffer, buf.offsetInBytes + 4);
    switch (index) {
      case 1:
        final lifted = SignalSignalEvent.read(subview);
        return LiftRetVal<SignalEvent>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 2:
        final lifted = ClosedSignalEvent.read(subview);
        return LiftRetVal<SignalEvent>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      default:
        throw UniffiInternalError(
          UniffiInternalError.unexpectedEnumCase,
          "Unable to determine enum variant",
        );
    }
  }

  static RustBuffer lower(SignalEvent value) {
    return value.lower();
  }

  static int allocationSize(SignalEvent value) {
    return value.allocationSize();
  }

  static int write(SignalEvent value, Uint8List buf) {
    return value.write(buf) - buf.offsetInBytes;
  }
}

class SignalSignalEvent extends SignalEvent {
  final Bytes payload;
  SignalSignalEvent(Bytes this.payload);
  SignalSignalEvent._(Bytes this.payload);
  static LiftRetVal<SignalSignalEvent> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final payload_lifted = FfiConverterBytes.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final payload = payload_lifted.value;
    new_offset += payload_lifted.bytesRead;
    return LiftRetVal(SignalSignalEvent._(payload), new_offset);
  }

  @override
  RustBuffer lower() {
    final buf = Uint8List(allocationSize());
    write(buf);
    return toRustBuffer(buf);
  }

  @override
  int allocationSize() {
    return FfiConverterBytes.allocationSize(payload) + 4;
  }

  @override
  int write(Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, 1);
    int new_offset = buf.offsetInBytes + 4;
    new_offset += FfiConverterBytes.write(
      payload,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset;
  }
}

class ClosedSignalEvent extends SignalEvent {
  final String reason;
  ClosedSignalEvent(String this.reason);
  ClosedSignalEvent._(String this.reason);
  static LiftRetVal<ClosedSignalEvent> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final reason_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final reason = reason_lifted.value;
    new_offset += reason_lifted.bytesRead;
    return LiftRetVal(ClosedSignalEvent._(reason), new_offset);
  }

  @override
  RustBuffer lower() {
    final buf = Uint8List(allocationSize());
    write(buf);
    return toRustBuffer(buf);
  }

  @override
  int allocationSize() {
    return FfiConverterString.allocationSize(reason) + 4;
  }

  @override
  int write(Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, 2);
    int new_offset = buf.offsetInBytes + 4;
    new_offset += FfiConverterString.write(
      reason,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset;
  }
}

abstract class SignalRequestException implements Exception {
  RustBuffer lower();
  int allocationSize();
  int write(Uint8List buf);
}

class FfiConverterSignalRequestException {
  static SignalRequestException lift(RustBuffer buffer) {
    return FfiConverterSignalRequestException.read(buffer.asUint8List()).value;
  }

  static LiftRetVal<SignalRequestException> read(Uint8List buf) {
    final index = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    final subview = Uint8List.view(buf.buffer, buf.offsetInBytes + 4);
    switch (index) {
      case 1:
        final lifted = DecodeSignalRequestException.read(subview);
        return LiftRetVal<SignalRequestException>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 2:
        final lifted = EmptyRequestSignalRequestException.read(subview);
        return LiftRetVal<SignalRequestException>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 3:
        final lifted = ClosedSignalRequestException.read(subview);
        return LiftRetVal<SignalRequestException>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      default:
        throw UniffiInternalError(
          UniffiInternalError.unexpectedEnumCase,
          "Unable to determine enum variant",
        );
    }
  }

  static RustBuffer lower(SignalRequestException value) {
    return value.lower();
  }

  static int allocationSize(SignalRequestException value) {
    return value.allocationSize();
  }

  static int write(SignalRequestException value, Uint8List buf) {
    return value.write(buf) - buf.offsetInBytes;
  }
}

class DecodeSignalRequestException extends SignalRequestException {
  final String reason;
  DecodeSignalRequestException(String this.reason);
  DecodeSignalRequestException._(String this.reason);
  static LiftRetVal<DecodeSignalRequestException> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final reason_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final reason = reason_lifted.value;
    new_offset += reason_lifted.bytesRead;
    return LiftRetVal(DecodeSignalRequestException._(reason), new_offset);
  }

  @override
  RustBuffer lower() {
    final buf = Uint8List(allocationSize());
    write(buf);
    return toRustBuffer(buf);
  }

  @override
  int allocationSize() {
    return FfiConverterString.allocationSize(reason) + 4;
  }

  @override
  int write(Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, 1);
    int new_offset = buf.offsetInBytes + 4;
    new_offset += FfiConverterString.write(
      reason,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset;
  }

  @override
  String toString() {
    return "DecodeSignalRequestException($reason)";
  }
}

class EmptyRequestSignalRequestException extends SignalRequestException {
  EmptyRequestSignalRequestException();
  EmptyRequestSignalRequestException._();
  static LiftRetVal<EmptyRequestSignalRequestException> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    return LiftRetVal(EmptyRequestSignalRequestException._(), new_offset);
  }

  @override
  RustBuffer lower() {
    final buf = Uint8List(allocationSize());
    write(buf);
    return toRustBuffer(buf);
  }

  @override
  int allocationSize() {
    return 4;
  }

  @override
  int write(Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, 2);
    int new_offset = buf.offsetInBytes + 4;
    return new_offset;
  }

  @override
  String toString() {
    return "EmptyRequestSignalRequestException";
  }
}

class ClosedSignalRequestException extends SignalRequestException {
  ClosedSignalRequestException();
  ClosedSignalRequestException._();
  static LiftRetVal<ClosedSignalRequestException> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    return LiftRetVal(ClosedSignalRequestException._(), new_offset);
  }

  @override
  RustBuffer lower() {
    final buf = Uint8List(allocationSize());
    write(buf);
    return toRustBuffer(buf);
  }

  @override
  int allocationSize() {
    return 4;
  }

  @override
  int write(Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, 3);
    int new_offset = buf.offsetInBytes + 4;
    return new_offset;
  }

  @override
  String toString() {
    return "ClosedSignalRequestException";
  }
}

class SignalRequestExceptionErrorHandler
    extends UniffiRustCallStatusErrorHandler {
  @override
  Exception lift(RustBuffer errorBuf) {
    return FfiConverterSignalRequestException.lift(errorBuf);
  }
}

final SignalRequestExceptionErrorHandler signalRequestExceptionErrorHandler =
    SignalRequestExceptionErrorHandler();

enum TelemetryException implements Exception {
  noTransport,
  atCapacity,
  lifecycleUnavailable,
}

class FfiConverterTelemetryException {
  static LiftRetVal<TelemetryException> read(Uint8List buf) {
    final index = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    switch (index) {
      case 1:
        return LiftRetVal(TelemetryException.noTransport, 4);
      case 2:
        return LiftRetVal(TelemetryException.atCapacity, 4);
      case 3:
        return LiftRetVal(TelemetryException.lifecycleUnavailable, 4);
      default:
        throw UniffiInternalError(
          UniffiInternalError.unexpectedEnumCase,
          "Unable to determine enum variant",
        );
    }
  }

  static TelemetryException lift(RustBuffer buffer) {
    return FfiConverterTelemetryException.read(buffer.asUint8List()).value;
  }

  static RustBuffer lower(TelemetryException input) {
    return toRustBuffer(createUint8ListFromInt(input.index + 1));
  }

  static int allocationSize(TelemetryException _value) {
    return 4;
  }

  static int write(TelemetryException value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, value.index + 1);
    return 4;
  }
}

class TelemetryExceptionErrorHandler extends UniffiRustCallStatusErrorHandler {
  @override
  Exception lift(RustBuffer errorBuf) {
    return FfiConverterTelemetryException.lift(errorBuf);
  }
}

final TelemetryExceptionErrorHandler telemetryExceptionErrorHandler =
    TelemetryExceptionErrorHandler();

abstract class ByteStreamReaderInterface {
  void close();
  ByteStreamInfo info();
  Future<Bytes?> next();
  Future<StreamProgress?> nextProgress();
  Future<Bytes> readAll();
}

final _ByteStreamReaderFinalizer = Finalizer<Pointer<Void>>((ptr) {
  rustCall(
    (status) => uniffi_livekit_ffi_fn_free_bytestreamreader(ptr, status),
  );
});

class ByteStreamReader implements ByteStreamReaderInterface {
  late final Pointer<Void> _ptr;
  bool _uniffiDisposed = false;
  ByteStreamReader._(this._ptr) {
    _ByteStreamReaderFinalizer.attach(this, _ptr, detach: this);
  }
  factory ByteStreamReader.lift(Pointer<Void> ptr) {
    return ByteStreamReader._(ptr);
  }
  Pointer<Void> uniffiClonePointer() {
    if (_uniffiDisposed) {
      throw StateError("Cannot use a disposed ByteStreamReader");
    }
    return rustCall(
      (status) => uniffi_livekit_ffi_fn_clone_bytestreamreader(_ptr, status),
    );
  }

  void dispose() {
    if (_uniffiDisposed) {
      return;
    }
    final status = calloc<RustCallStatus>();
    _uniffiDisposed = true;
    _ByteStreamReaderFinalizer.detach(this);
    try {
      uniffi_livekit_ffi_fn_free_bytestreamreader(_ptr, status);
      checkCallStatus(NullRustCallStatusErrorHandler(), status);
    } finally {
      calloc.free(status);
    }
  }

  void close() {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_bytestreamreader_close(
        uniffiClonePointer(),
        status,
      );
    }, null);
  }

  ByteStreamInfo info() {
    return rustCallWithLifter(
      (status) => uniffi_livekit_ffi_fn_method_bytestreamreader_info(
        uniffiClonePointer(),
        status,
      ),
      FfiConverterByteStreamInfo.lift,
      null,
    );
  }

  Future<Bytes?> next() {
    return uniffiRustCallAsync(
      () => uniffi_livekit_ffi_fn_method_bytestreamreader_next(
        uniffiClonePointer(),
      ),
      ffi_livekit_ffi_rust_future_poll_rust_buffer,
      ffi_livekit_ffi_rust_future_complete_rust_buffer,
      ffi_livekit_ffi_rust_future_free_rust_buffer,
      FfiConverterOptionalBytes.lift,
      dataStreamExceptionErrorHandler,
    );
  }

  Future<StreamProgress?> nextProgress() {
    return uniffiRustCallAsync(
      () => uniffi_livekit_ffi_fn_method_bytestreamreader_next_progress(
        uniffiClonePointer(),
      ),
      ffi_livekit_ffi_rust_future_poll_rust_buffer,
      ffi_livekit_ffi_rust_future_complete_rust_buffer,
      ffi_livekit_ffi_rust_future_free_rust_buffer,
      FfiConverterOptionalStreamProgress.lift,
      null,
    );
  }

  Future<Bytes> readAll() {
    return uniffiRustCallAsync(
      () => uniffi_livekit_ffi_fn_method_bytestreamreader_read_all(
        uniffiClonePointer(),
      ),
      ffi_livekit_ffi_rust_future_poll_rust_buffer,
      ffi_livekit_ffi_rust_future_complete_rust_buffer,
      ffi_livekit_ffi_rust_future_free_rust_buffer,
      FfiConverterBytes.lift,
      dataStreamExceptionErrorHandler,
    );
  }
}

class FfiConverterByteStreamReader {
  static ByteStreamReader lift(Pointer<Void> ptr) {
    return ByteStreamReader.lift(ptr);
  }

  static Pointer<Void> lower(ByteStreamReader value) {
    return value.uniffiClonePointer();
  }

  static int allocationSize(ByteStreamReader value) {
    return 8;
  }

  static LiftRetVal<ByteStreamReader> read(Uint8List buf) {
    final handle = buf.buffer.asByteData(buf.offsetInBytes).getInt64(0);
    final pointer = Pointer<Void>.fromAddress(handle);
    return LiftRetVal(ByteStreamReader.lift(pointer), 8);
  }

  static int write(ByteStreamReader value, Uint8List buf) {
    final handle = lower(value);
    buf.buffer.asByteData(buf.offsetInBytes).setInt64(0, handle.address);
    return 8;
  }
}

abstract class IncomingDataStreamManagerInterface {
  void abortAllStreams();
  void abortStreamsFrom({required String identity});
  void handlePacketReceived({
    required Bytes packet,
    required EncryptionType encryptionType,
  });
  Future<int> openStreamCount();
}

final _IncomingDataStreamManagerFinalizer = Finalizer<Pointer<Void>>((ptr) {
  rustCall(
    (status) =>
        uniffi_livekit_ffi_fn_free_incomingdatastreammanager(ptr, status),
  );
});

class IncomingDataStreamManager implements IncomingDataStreamManagerInterface {
  late final Pointer<Void> _ptr;
  bool _uniffiDisposed = false;
  IncomingDataStreamManager._(this._ptr) {
    _IncomingDataStreamManagerFinalizer.attach(this, _ptr, detach: this);
  }
  IncomingDataStreamManager({
    required IncomingDataStreamManagerDelegate delegate,
    required int? maxPayloadByteLength,
  }) : _ptr = rustCall(
         (
           status,
         ) => uniffi_livekit_ffi_fn_constructor_incomingdatastreammanager_new(
           FfiConverterCallbackInterfaceIncomingDataStreamManagerDelegate.lower(
             delegate,
           ),
           FfiConverterOptionalUInt64.lower(maxPayloadByteLength),
           status,
         ),
         null,
       ) {
    _IncomingDataStreamManagerFinalizer.attach(this, _ptr, detach: this);
  }
  factory IncomingDataStreamManager.lift(Pointer<Void> ptr) {
    return IncomingDataStreamManager._(ptr);
  }
  Pointer<Void> uniffiClonePointer() {
    if (_uniffiDisposed) {
      throw StateError("Cannot use a disposed IncomingDataStreamManager");
    }
    return rustCall(
      (status) =>
          uniffi_livekit_ffi_fn_clone_incomingdatastreammanager(_ptr, status),
    );
  }

  void dispose() {
    if (_uniffiDisposed) {
      return;
    }
    final status = calloc<RustCallStatus>();
    _uniffiDisposed = true;
    _IncomingDataStreamManagerFinalizer.detach(this);
    try {
      uniffi_livekit_ffi_fn_free_incomingdatastreammanager(_ptr, status);
      checkCallStatus(NullRustCallStatusErrorHandler(), status);
    } finally {
      calloc.free(status);
    }
  }

  void abortAllStreams() {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_incomingdatastreammanager_abort_all_streams(
        uniffiClonePointer(),
        status,
      );
    }, null);
  }

  void abortStreamsFrom({required String identity}) {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_incomingdatastreammanager_abort_streams_from(
        uniffiClonePointer(),
        FfiConverterString.lower(identity),
        status,
      );
    }, null);
  }

  void handlePacketReceived({
    required Bytes packet,
    required EncryptionType encryptionType,
  }) {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_incomingdatastreammanager_handle_packet_received(
        uniffiClonePointer(),
        FfiConverterBytes.lower(packet),
        FfiConverterEncryptionType.lower(encryptionType),
        status,
      );
    }, null);
  }

  Future<int> openStreamCount() {
    return uniffiRustCallAsync(
      () =>
          uniffi_livekit_ffi_fn_method_incomingdatastreammanager_open_stream_count(
            uniffiClonePointer(),
          ),
      ffi_livekit_ffi_rust_future_poll_u64,
      ffi_livekit_ffi_rust_future_complete_u64,
      ffi_livekit_ffi_rust_future_free_u64,
      FfiConverterUInt64.lift,
      null,
    );
  }
}

class FfiConverterIncomingDataStreamManager {
  static IncomingDataStreamManager lift(Pointer<Void> ptr) {
    return IncomingDataStreamManager.lift(ptr);
  }

  static Pointer<Void> lower(IncomingDataStreamManager value) {
    return value.uniffiClonePointer();
  }

  static int allocationSize(IncomingDataStreamManager value) {
    return 8;
  }

  static LiftRetVal<IncomingDataStreamManager> read(Uint8List buf) {
    final handle = buf.buffer.asByteData(buf.offsetInBytes).getInt64(0);
    final pointer = Pointer<Void>.fromAddress(handle);
    return LiftRetVal(IncomingDataStreamManager.lift(pointer), 8);
  }

  static int write(IncomingDataStreamManager value, Uint8List buf) {
    final handle = lower(value);
    buf.buffer.asByteData(buf.offsetInBytes).setInt64(0, handle.address);
    return 8;
  }
}

abstract class IncomingDataStreamManagerDelegate {
  void onByteStreamOpened(ByteStreamReader reader, String identity);
  void onTextStreamOpened(TextStreamReader reader, String identity);
  void onStreamClosed(String streamId, String identity);
}

class FfiConverterCallbackInterfaceIncomingDataStreamManagerDelegate {
  static final _handleMap =
      UniffiHandleMap<IncomingDataStreamManagerDelegate>();
  static bool _vtableInitialized = false;
  static IncomingDataStreamManagerDelegate lift(Pointer<Void> handle) {
    final rawHandle = handle.address;
    if ((rawHandle & 0x1) == 0) {
      return _IncomingDataStreamManagerDelegateImpl._internal(handle);
    }
    return _handleMap.remove(rawHandle);
  }

  static Pointer<Void> lower(IncomingDataStreamManagerDelegate value) {
    if (value is _IncomingDataStreamManagerDelegateImpl) {
      return value.uniffiClonePointer();
    }
    _ensureVTableInitialized();
    final handle = _handleMap.insert(value);
    return Pointer<Void>.fromAddress(handle);
  }

  static void _ensureVTableInitialized() {
    if (!_vtableInitialized) {
      initIncomingDataStreamManagerDelegateVTable();
      _vtableInitialized = true;
    }
  }

  static LiftRetVal<IncomingDataStreamManagerDelegate> read(Uint8List buf) {
    final handle = buf.buffer.asByteData(buf.offsetInBytes).getInt64(0);
    final pointer = Pointer<Void>.fromAddress(handle);
    return LiftRetVal(lift(pointer), 8);
  }

  static int write(IncomingDataStreamManagerDelegate value, Uint8List buf) {
    final handle = lower(value);
    buf.buffer.asByteData(buf.offsetInBytes).setInt64(0, handle.address);
    return 8;
  }

  static int allocationSize(IncomingDataStreamManagerDelegate value) {
    return 8;
  }
}

typedef UniffiCallbackInterfaceIncomingDataStreamManagerDelegateMethod0 =
    Void Function(
      Uint64,
      Pointer<Void>,
      RustBuffer,
      Pointer<Void>,
      Pointer<RustCallStatus>,
    );
typedef UniffiCallbackInterfaceIncomingDataStreamManagerDelegateMethod0Dart =
    void Function(
      int,
      Pointer<Void>,
      RustBuffer,
      Pointer<Void>,
      Pointer<RustCallStatus>,
    );
typedef UniffiCallbackInterfaceIncomingDataStreamManagerDelegateMethod1 =
    Void Function(
      Uint64,
      Pointer<Void>,
      RustBuffer,
      Pointer<Void>,
      Pointer<RustCallStatus>,
    );
typedef UniffiCallbackInterfaceIncomingDataStreamManagerDelegateMethod1Dart =
    void Function(
      int,
      Pointer<Void>,
      RustBuffer,
      Pointer<Void>,
      Pointer<RustCallStatus>,
    );
typedef UniffiCallbackInterfaceIncomingDataStreamManagerDelegateMethod2 =
    Void Function(
      Uint64,
      RustBuffer,
      RustBuffer,
      Pointer<Void>,
      Pointer<RustCallStatus>,
    );
typedef UniffiCallbackInterfaceIncomingDataStreamManagerDelegateMethod2Dart =
    void Function(
      int,
      RustBuffer,
      RustBuffer,
      Pointer<Void>,
      Pointer<RustCallStatus>,
    );
typedef UniffiCallbackInterfaceIncomingDataStreamManagerDelegateFree =
    Void Function(Uint64);
typedef UniffiCallbackInterfaceIncomingDataStreamManagerDelegateFreeDart =
    void Function(int);
typedef UniffiCallbackInterfaceIncomingDataStreamManagerDelegateClone =
    Uint64 Function(Uint64);
typedef UniffiCallbackInterfaceIncomingDataStreamManagerDelegateCloneDart =
    int Function(int);

final class _IncomingDataStreamManagerDelegateImpl
    implements IncomingDataStreamManagerDelegate {
  _IncomingDataStreamManagerDelegateImpl._internal(this._ptr) {
    _IncomingDataStreamManagerDelegateImplFinalizer.attach(
      this,
      _ptr,
      detach: this,
    );
  }
  static final Finalizer<Pointer<Void>>
  _IncomingDataStreamManagerDelegateImplFinalizer = Finalizer<Pointer<Void>>((
    ptr,
  ) {
    rustCall(
      (status) => uniffi_livekit_ffi_fn_free_incomingdatastreammanagerdelegate(
        ptr,
        status,
      ),
    );
  });
  final Pointer<Void> _ptr;
  bool _uniffiDisposed = false;
  Pointer<Void> uniffiClonePointer() {
    if (_uniffiDisposed) {
      throw StateError(
        "Cannot use a disposed IncomingDataStreamManagerDelegate",
      );
    }
    return rustCall(
      (status) => uniffi_livekit_ffi_fn_clone_incomingdatastreammanagerdelegate(
        _ptr,
        status,
      ),
    );
  }

  void dispose() {
    if (_uniffiDisposed) {
      return;
    }
    final status = calloc<RustCallStatus>();
    _uniffiDisposed = true;
    _IncomingDataStreamManagerDelegateImplFinalizer.detach(this);
    try {
      uniffi_livekit_ffi_fn_free_incomingdatastreammanagerdelegate(
        _ptr,
        status,
      );
      checkCallStatus(NullRustCallStatusErrorHandler(), status);
    } finally {
      calloc.free(status);
    }
  }

  @override
  void onByteStreamOpened(ByteStreamReader reader, String identity) {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_incomingdatastreammanagerdelegate_on_byte_stream_opened(
        uniffiClonePointer(),
        FfiConverterByteStreamReader.lower(reader),
        FfiConverterString.lower(identity),
        status,
      );
    }, null);
  }

  @override
  void onTextStreamOpened(TextStreamReader reader, String identity) {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_incomingdatastreammanagerdelegate_on_text_stream_opened(
        uniffiClonePointer(),
        FfiConverterTextStreamReader.lower(reader),
        FfiConverterString.lower(identity),
        status,
      );
    }, null);
  }

  @override
  void onStreamClosed(String streamId, String identity) {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_incomingdatastreammanagerdelegate_on_stream_closed(
        uniffiClonePointer(),
        FfiConverterString.lower(streamId),
        FfiConverterString.lower(identity),
        status,
      );
    }, null);
  }
}

final class UniffiVTableCallbackInterfaceIncomingDataStreamManagerDelegate
    extends Struct {
  external Pointer<
    NativeFunction<UniffiCallbackInterfaceIncomingDataStreamManagerDelegateFree>
  >
  uniffiFree;
  external Pointer<
    NativeFunction<
      UniffiCallbackInterfaceIncomingDataStreamManagerDelegateClone
    >
  >
  uniffiClone;
  external Pointer<
    NativeFunction<
      UniffiCallbackInterfaceIncomingDataStreamManagerDelegateMethod0
    >
  >
  onByteStreamOpened;
  external Pointer<
    NativeFunction<
      UniffiCallbackInterfaceIncomingDataStreamManagerDelegateMethod1
    >
  >
  onTextStreamOpened;
  external Pointer<
    NativeFunction<
      UniffiCallbackInterfaceIncomingDataStreamManagerDelegateMethod2
    >
  >
  onStreamClosed;
}

void incomingDataStreamManagerDelegateOnByteStreamOpened(
  int uniffiHandle,
  Pointer<Void> reader,
  RustBuffer identity,
  Pointer<Void> outReturn,
  Pointer<RustCallStatus> callStatus,
) {
  final status = callStatus.ref;
  try {
    final obj = FfiConverterCallbackInterfaceIncomingDataStreamManagerDelegate
        ._handleMap
        .get(uniffiHandle);
    final arg0 = FfiConverterByteStreamReader.lift(reader);
    final arg1 = FfiConverterString.lift(identity);
    obj.onByteStreamOpened(arg0, arg1);
    status.code = CALL_SUCCESS;
  } catch (e) {
    status.code = CALL_UNEXPECTED_ERROR;
    try {
      status.errorBuf = FfiConverterString.lower(e.toString());
    } catch (_) {
      status.code = CALL_UNEXPECTED_ERROR;
      try {
        status.errorBuf = FfiConverterString.lower(
          "uniffi: callback error could not be encoded",
        );
      } catch (_) {
        status.errorBuf = Struct.create<RustBuffer>();
      }
    }
  } finally {
    uniffiFreeRustBuffer(identity);
  }
}

final Pointer<
  NativeFunction<
    UniffiCallbackInterfaceIncomingDataStreamManagerDelegateMethod0
  >
>
incomingDataStreamManagerDelegateOnByteStreamOpenedPointer =
    Pointer.fromFunction<
      UniffiCallbackInterfaceIncomingDataStreamManagerDelegateMethod0
    >(incomingDataStreamManagerDelegateOnByteStreamOpened);
void incomingDataStreamManagerDelegateOnTextStreamOpened(
  int uniffiHandle,
  Pointer<Void> reader,
  RustBuffer identity,
  Pointer<Void> outReturn,
  Pointer<RustCallStatus> callStatus,
) {
  final status = callStatus.ref;
  try {
    final obj = FfiConverterCallbackInterfaceIncomingDataStreamManagerDelegate
        ._handleMap
        .get(uniffiHandle);
    final arg0 = FfiConverterTextStreamReader.lift(reader);
    final arg1 = FfiConverterString.lift(identity);
    obj.onTextStreamOpened(arg0, arg1);
    status.code = CALL_SUCCESS;
  } catch (e) {
    status.code = CALL_UNEXPECTED_ERROR;
    try {
      status.errorBuf = FfiConverterString.lower(e.toString());
    } catch (_) {
      status.code = CALL_UNEXPECTED_ERROR;
      try {
        status.errorBuf = FfiConverterString.lower(
          "uniffi: callback error could not be encoded",
        );
      } catch (_) {
        status.errorBuf = Struct.create<RustBuffer>();
      }
    }
  } finally {
    uniffiFreeRustBuffer(identity);
  }
}

final Pointer<
  NativeFunction<
    UniffiCallbackInterfaceIncomingDataStreamManagerDelegateMethod1
  >
>
incomingDataStreamManagerDelegateOnTextStreamOpenedPointer =
    Pointer.fromFunction<
      UniffiCallbackInterfaceIncomingDataStreamManagerDelegateMethod1
    >(incomingDataStreamManagerDelegateOnTextStreamOpened);
void incomingDataStreamManagerDelegateOnStreamClosed(
  int uniffiHandle,
  RustBuffer streamId,
  RustBuffer identity,
  Pointer<Void> outReturn,
  Pointer<RustCallStatus> callStatus,
) {
  final status = callStatus.ref;
  try {
    final obj = FfiConverterCallbackInterfaceIncomingDataStreamManagerDelegate
        ._handleMap
        .get(uniffiHandle);
    final arg0 = FfiConverterString.lift(streamId);
    final arg1 = FfiConverterString.lift(identity);
    obj.onStreamClosed(arg0, arg1);
    status.code = CALL_SUCCESS;
  } catch (e) {
    status.code = CALL_UNEXPECTED_ERROR;
    try {
      status.errorBuf = FfiConverterString.lower(e.toString());
    } catch (_) {
      status.code = CALL_UNEXPECTED_ERROR;
      try {
        status.errorBuf = FfiConverterString.lower(
          "uniffi: callback error could not be encoded",
        );
      } catch (_) {
        status.errorBuf = Struct.create<RustBuffer>();
      }
    }
  } finally {
    uniffiFreeRustBuffer(streamId);
    uniffiFreeRustBuffer(identity);
  }
}

final Pointer<
  NativeFunction<
    UniffiCallbackInterfaceIncomingDataStreamManagerDelegateMethod2
  >
>
incomingDataStreamManagerDelegateOnStreamClosedPointer =
    Pointer.fromFunction<
      UniffiCallbackInterfaceIncomingDataStreamManagerDelegateMethod2
    >(incomingDataStreamManagerDelegateOnStreamClosed);
void incomingDataStreamManagerDelegateFreeCallback(int handle) {
  try {
    FfiConverterCallbackInterfaceIncomingDataStreamManagerDelegate._handleMap
        .remove(handle);
  } catch (e) {}
}

final Pointer<
  NativeFunction<UniffiCallbackInterfaceIncomingDataStreamManagerDelegateFree>
>
incomingDataStreamManagerDelegateFreePointer =
    Pointer.fromFunction<
      UniffiCallbackInterfaceIncomingDataStreamManagerDelegateFree
    >(incomingDataStreamManagerDelegateFreeCallback);
int incomingDataStreamManagerDelegateCloneCallback(int handle) {
  try {
    final obj = FfiConverterCallbackInterfaceIncomingDataStreamManagerDelegate
        ._handleMap
        .get(handle);
    final newHandle =
        FfiConverterCallbackInterfaceIncomingDataStreamManagerDelegate
            ._handleMap
            .insert(obj);
    return newHandle;
  } catch (e) {
    return 0;
  }
}

final Pointer<
  NativeFunction<UniffiCallbackInterfaceIncomingDataStreamManagerDelegateClone>
>
incomingDataStreamManagerDelegateClonePointer =
    Pointer.fromFunction<
      UniffiCallbackInterfaceIncomingDataStreamManagerDelegateClone
    >(incomingDataStreamManagerDelegateCloneCallback, 0);
late final Pointer<
  UniffiVTableCallbackInterfaceIncomingDataStreamManagerDelegate
>
incomingDataStreamManagerDelegateVTable;
void initIncomingDataStreamManagerDelegateVTable() {
  if (FfiConverterCallbackInterfaceIncomingDataStreamManagerDelegate
      ._vtableInitialized) {
    return;
  }
  incomingDataStreamManagerDelegateVTable =
      calloc<UniffiVTableCallbackInterfaceIncomingDataStreamManagerDelegate>();
  incomingDataStreamManagerDelegateVTable.ref.uniffiFree =
      incomingDataStreamManagerDelegateFreePointer;
  incomingDataStreamManagerDelegateVTable.ref.uniffiClone =
      incomingDataStreamManagerDelegateClonePointer;
  incomingDataStreamManagerDelegateVTable.ref.onByteStreamOpened =
      incomingDataStreamManagerDelegateOnByteStreamOpenedPointer;
  incomingDataStreamManagerDelegateVTable.ref.onTextStreamOpened =
      incomingDataStreamManagerDelegateOnTextStreamOpenedPointer;
  incomingDataStreamManagerDelegateVTable.ref.onStreamClosed =
      incomingDataStreamManagerDelegateOnStreamClosedPointer;
  rustCall((status) {
    uniffi_livekit_ffi_fn_init_callback_vtable_incomingdatastreammanagerdelegate(
      incomingDataStreamManagerDelegateVTable,
    );
    checkCallStatus(NullRustCallStatusErrorHandler(), status);
  });
  FfiConverterCallbackInterfaceIncomingDataStreamManagerDelegate
          ._vtableInitialized =
      true;
}

abstract class TextStreamReaderInterface {
  void close();
  TextStreamInfo info();
  Future<String?> next();
  Future<StreamProgress?> nextProgress();
  Future<String> readAll();
}

final _TextStreamReaderFinalizer = Finalizer<Pointer<Void>>((ptr) {
  rustCall(
    (status) => uniffi_livekit_ffi_fn_free_textstreamreader(ptr, status),
  );
});

class TextStreamReader implements TextStreamReaderInterface {
  late final Pointer<Void> _ptr;
  bool _uniffiDisposed = false;
  TextStreamReader._(this._ptr) {
    _TextStreamReaderFinalizer.attach(this, _ptr, detach: this);
  }
  factory TextStreamReader.lift(Pointer<Void> ptr) {
    return TextStreamReader._(ptr);
  }
  Pointer<Void> uniffiClonePointer() {
    if (_uniffiDisposed) {
      throw StateError("Cannot use a disposed TextStreamReader");
    }
    return rustCall(
      (status) => uniffi_livekit_ffi_fn_clone_textstreamreader(_ptr, status),
    );
  }

  void dispose() {
    if (_uniffiDisposed) {
      return;
    }
    final status = calloc<RustCallStatus>();
    _uniffiDisposed = true;
    _TextStreamReaderFinalizer.detach(this);
    try {
      uniffi_livekit_ffi_fn_free_textstreamreader(_ptr, status);
      checkCallStatus(NullRustCallStatusErrorHandler(), status);
    } finally {
      calloc.free(status);
    }
  }

  void close() {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_textstreamreader_close(
        uniffiClonePointer(),
        status,
      );
    }, null);
  }

  TextStreamInfo info() {
    return rustCallWithLifter(
      (status) => uniffi_livekit_ffi_fn_method_textstreamreader_info(
        uniffiClonePointer(),
        status,
      ),
      FfiConverterTextStreamInfo.lift,
      null,
    );
  }

  Future<String?> next() {
    return uniffiRustCallAsync(
      () => uniffi_livekit_ffi_fn_method_textstreamreader_next(
        uniffiClonePointer(),
      ),
      ffi_livekit_ffi_rust_future_poll_rust_buffer,
      ffi_livekit_ffi_rust_future_complete_rust_buffer,
      ffi_livekit_ffi_rust_future_free_rust_buffer,
      FfiConverterOptionalString.lift,
      dataStreamExceptionErrorHandler,
    );
  }

  Future<StreamProgress?> nextProgress() {
    return uniffiRustCallAsync(
      () => uniffi_livekit_ffi_fn_method_textstreamreader_next_progress(
        uniffiClonePointer(),
      ),
      ffi_livekit_ffi_rust_future_poll_rust_buffer,
      ffi_livekit_ffi_rust_future_complete_rust_buffer,
      ffi_livekit_ffi_rust_future_free_rust_buffer,
      FfiConverterOptionalStreamProgress.lift,
      null,
    );
  }

  Future<String> readAll() {
    return uniffiRustCallAsync(
      () => uniffi_livekit_ffi_fn_method_textstreamreader_read_all(
        uniffiClonePointer(),
      ),
      ffi_livekit_ffi_rust_future_poll_rust_buffer,
      ffi_livekit_ffi_rust_future_complete_rust_buffer,
      ffi_livekit_ffi_rust_future_free_rust_buffer,
      FfiConverterString.lift,
      dataStreamExceptionErrorHandler,
    );
  }
}

class FfiConverterTextStreamReader {
  static TextStreamReader lift(Pointer<Void> ptr) {
    return TextStreamReader.lift(ptr);
  }

  static Pointer<Void> lower(TextStreamReader value) {
    return value.uniffiClonePointer();
  }

  static int allocationSize(TextStreamReader value) {
    return 8;
  }

  static LiftRetVal<TextStreamReader> read(Uint8List buf) {
    final handle = buf.buffer.asByteData(buf.offsetInBytes).getInt64(0);
    final pointer = Pointer<Void>.fromAddress(handle);
    return LiftRetVal(TextStreamReader.lift(pointer), 8);
  }

  static int write(TextStreamReader value, Uint8List buf) {
    final handle = lower(value);
    buf.buffer.asByteData(buf.offsetInBytes).setInt64(0, handle.address);
    return 8;
  }
}

abstract class ByteStreamWriterInterface {
  Future<void> close({
    String? reason = null,
    Map<String, String> attributes = const {},
  });
  Future<void> closeWithReason({required String reason});
  ByteStreamInfo info();
  Future<bool> isOpen();
  Future<void> write({required Bytes data});
}

final _ByteStreamWriterFinalizer = Finalizer<Pointer<Void>>((ptr) {
  rustCall(
    (status) => uniffi_livekit_ffi_fn_free_bytestreamwriter(ptr, status),
  );
});

class ByteStreamWriter implements ByteStreamWriterInterface {
  late final Pointer<Void> _ptr;
  bool _uniffiDisposed = false;
  ByteStreamWriter._(this._ptr) {
    _ByteStreamWriterFinalizer.attach(this, _ptr, detach: this);
  }
  factory ByteStreamWriter.lift(Pointer<Void> ptr) {
    return ByteStreamWriter._(ptr);
  }
  Pointer<Void> uniffiClonePointer() {
    if (_uniffiDisposed) {
      throw StateError("Cannot use a disposed ByteStreamWriter");
    }
    return rustCall(
      (status) => uniffi_livekit_ffi_fn_clone_bytestreamwriter(_ptr, status),
    );
  }

  void dispose() {
    if (_uniffiDisposed) {
      return;
    }
    final status = calloc<RustCallStatus>();
    _uniffiDisposed = true;
    _ByteStreamWriterFinalizer.detach(this);
    try {
      uniffi_livekit_ffi_fn_free_bytestreamwriter(_ptr, status);
      checkCallStatus(NullRustCallStatusErrorHandler(), status);
    } finally {
      calloc.free(status);
    }
  }

  Future<void> close({
    String? reason = null,
    Map<String, String> attributes = const {},
  }) {
    return uniffiRustCallAsync(
      () => uniffi_livekit_ffi_fn_method_bytestreamwriter_close(
        uniffiClonePointer(),
        FfiConverterOptionalString.lower(reason),
        FfiConverterMapStringToString.lower(attributes),
      ),
      ffi_livekit_ffi_rust_future_poll_void,
      ffi_livekit_ffi_rust_future_complete_void,
      ffi_livekit_ffi_rust_future_free_void,
      (_) {},
      dataStreamExceptionErrorHandler,
    );
  }

  Future<void> closeWithReason({required String reason}) {
    return uniffiRustCallAsync(
      () => uniffi_livekit_ffi_fn_method_bytestreamwriter_close_with_reason(
        uniffiClonePointer(),
        FfiConverterString.lower(reason),
      ),
      ffi_livekit_ffi_rust_future_poll_void,
      ffi_livekit_ffi_rust_future_complete_void,
      ffi_livekit_ffi_rust_future_free_void,
      (_) {},
      dataStreamExceptionErrorHandler,
    );
  }

  ByteStreamInfo info() {
    return rustCallWithLifter(
      (status) => uniffi_livekit_ffi_fn_method_bytestreamwriter_info(
        uniffiClonePointer(),
        status,
      ),
      FfiConverterByteStreamInfo.lift,
      null,
    );
  }

  Future<bool> isOpen() {
    return uniffiRustCallAsync(
      () => uniffi_livekit_ffi_fn_method_bytestreamwriter_is_open(
        uniffiClonePointer(),
      ),
      ffi_livekit_ffi_rust_future_poll_i8,
      ffi_livekit_ffi_rust_future_complete_i8,
      ffi_livekit_ffi_rust_future_free_i8,
      FfiConverterBool.lift,
      null,
    );
  }

  Future<void> write({required Bytes data}) {
    return uniffiRustCallAsync(
      () => uniffi_livekit_ffi_fn_method_bytestreamwriter_write(
        uniffiClonePointer(),
        FfiConverterBytes.lower(data),
      ),
      ffi_livekit_ffi_rust_future_poll_void,
      ffi_livekit_ffi_rust_future_complete_void,
      ffi_livekit_ffi_rust_future_free_void,
      (_) {},
      dataStreamExceptionErrorHandler,
    );
  }
}

class FfiConverterByteStreamWriter {
  static ByteStreamWriter lift(Pointer<Void> ptr) {
    return ByteStreamWriter.lift(ptr);
  }

  static Pointer<Void> lower(ByteStreamWriter value) {
    return value.uniffiClonePointer();
  }

  static int allocationSize(ByteStreamWriter value) {
    return 8;
  }

  static LiftRetVal<ByteStreamWriter> read(Uint8List buf) {
    final handle = buf.buffer.asByteData(buf.offsetInBytes).getInt64(0);
    final pointer = Pointer<Void>.fromAddress(handle);
    return LiftRetVal(ByteStreamWriter.lift(pointer), 8);
  }

  static int write(ByteStreamWriter value, Uint8List buf) {
    final handle = lower(value);
    buf.buffer.asByteData(buf.offsetInBytes).setInt64(0, handle.address);
    return 8;
  }
}

abstract class OutgoingDataStreamManagerInterface {
  Future<ByteStreamInfo> sendBytes({
    required Bytes data,
    required StreamByteOptions options,
  });
  Future<ByteStreamInfo> sendFile({
    required String path,
    required StreamByteOptions options,
  });
  Future<TextStreamInfo> sendText({
    required String text,
    required StreamTextOptions options,
  });
  Future<ByteStreamWriter> streamBytes({required StreamByteOptions options});
  Future<TextStreamWriter> streamText({required StreamTextOptions options});
}

final _OutgoingDataStreamManagerFinalizer = Finalizer<Pointer<Void>>((ptr) {
  rustCall(
    (status) =>
        uniffi_livekit_ffi_fn_free_outgoingdatastreammanager(ptr, status),
  );
});

class OutgoingDataStreamManager implements OutgoingDataStreamManagerInterface {
  late final Pointer<Void> _ptr;
  bool _uniffiDisposed = false;
  OutgoingDataStreamManager._(this._ptr) {
    _OutgoingDataStreamManagerFinalizer.attach(this, _ptr, detach: this);
  }
  OutgoingDataStreamManager({
    required OutgoingDataStreamManagerDelegate delegate,
    required RemoteParticipantRegistryDelegate registry,
  }) : _ptr = rustCall(
         (
           status,
         ) => uniffi_livekit_ffi_fn_constructor_outgoingdatastreammanager_new(
           FfiConverterCallbackInterfaceOutgoingDataStreamManagerDelegate.lower(
             delegate,
           ),
           FfiConverterCallbackInterfaceRemoteParticipantRegistryDelegate.lower(
             registry,
           ),
           status,
         ),
         null,
       ) {
    _OutgoingDataStreamManagerFinalizer.attach(this, _ptr, detach: this);
  }
  factory OutgoingDataStreamManager.lift(Pointer<Void> ptr) {
    return OutgoingDataStreamManager._(ptr);
  }
  Pointer<Void> uniffiClonePointer() {
    if (_uniffiDisposed) {
      throw StateError("Cannot use a disposed OutgoingDataStreamManager");
    }
    return rustCall(
      (status) =>
          uniffi_livekit_ffi_fn_clone_outgoingdatastreammanager(_ptr, status),
    );
  }

  void dispose() {
    if (_uniffiDisposed) {
      return;
    }
    final status = calloc<RustCallStatus>();
    _uniffiDisposed = true;
    _OutgoingDataStreamManagerFinalizer.detach(this);
    try {
      uniffi_livekit_ffi_fn_free_outgoingdatastreammanager(_ptr, status);
      checkCallStatus(NullRustCallStatusErrorHandler(), status);
    } finally {
      calloc.free(status);
    }
  }

  Future<ByteStreamInfo> sendBytes({
    required Bytes data,
    required StreamByteOptions options,
  }) {
    return uniffiRustCallAsync(
      () => uniffi_livekit_ffi_fn_method_outgoingdatastreammanager_send_bytes(
        uniffiClonePointer(),
        FfiConverterBytes.lower(data),
        FfiConverterStreamByteOptions.lower(options),
      ),
      ffi_livekit_ffi_rust_future_poll_rust_buffer,
      ffi_livekit_ffi_rust_future_complete_rust_buffer,
      ffi_livekit_ffi_rust_future_free_rust_buffer,
      FfiConverterByteStreamInfo.lift,
      dataStreamExceptionErrorHandler,
    );
  }

  Future<ByteStreamInfo> sendFile({
    required String path,
    required StreamByteOptions options,
  }) {
    return uniffiRustCallAsync(
      () => uniffi_livekit_ffi_fn_method_outgoingdatastreammanager_send_file(
        uniffiClonePointer(),
        FfiConverterString.lower(path),
        FfiConverterStreamByteOptions.lower(options),
      ),
      ffi_livekit_ffi_rust_future_poll_rust_buffer,
      ffi_livekit_ffi_rust_future_complete_rust_buffer,
      ffi_livekit_ffi_rust_future_free_rust_buffer,
      FfiConverterByteStreamInfo.lift,
      dataStreamExceptionErrorHandler,
    );
  }

  Future<TextStreamInfo> sendText({
    required String text,
    required StreamTextOptions options,
  }) {
    return uniffiRustCallAsync(
      () => uniffi_livekit_ffi_fn_method_outgoingdatastreammanager_send_text(
        uniffiClonePointer(),
        FfiConverterString.lower(text),
        FfiConverterStreamTextOptions.lower(options),
      ),
      ffi_livekit_ffi_rust_future_poll_rust_buffer,
      ffi_livekit_ffi_rust_future_complete_rust_buffer,
      ffi_livekit_ffi_rust_future_free_rust_buffer,
      FfiConverterTextStreamInfo.lift,
      dataStreamExceptionErrorHandler,
    );
  }

  Future<ByteStreamWriter> streamBytes({required StreamByteOptions options}) {
    return uniffiRustCallAsync(
      () => uniffi_livekit_ffi_fn_method_outgoingdatastreammanager_stream_bytes(
        uniffiClonePointer(),
        FfiConverterStreamByteOptions.lower(options),
      ),
      ffi_livekit_ffi_rust_future_poll_u64,
      ffi_livekit_ffi_rust_future_complete_u64,
      ffi_livekit_ffi_rust_future_free_u64,
      (ptr) =>
          FfiConverterByteStreamWriter.lift(Pointer<Void>.fromAddress(ptr)),
      dataStreamExceptionErrorHandler,
    );
  }

  Future<TextStreamWriter> streamText({required StreamTextOptions options}) {
    return uniffiRustCallAsync(
      () => uniffi_livekit_ffi_fn_method_outgoingdatastreammanager_stream_text(
        uniffiClonePointer(),
        FfiConverterStreamTextOptions.lower(options),
      ),
      ffi_livekit_ffi_rust_future_poll_u64,
      ffi_livekit_ffi_rust_future_complete_u64,
      ffi_livekit_ffi_rust_future_free_u64,
      (ptr) =>
          FfiConverterTextStreamWriter.lift(Pointer<Void>.fromAddress(ptr)),
      dataStreamExceptionErrorHandler,
    );
  }
}

class FfiConverterOutgoingDataStreamManager {
  static OutgoingDataStreamManager lift(Pointer<Void> ptr) {
    return OutgoingDataStreamManager.lift(ptr);
  }

  static Pointer<Void> lower(OutgoingDataStreamManager value) {
    return value.uniffiClonePointer();
  }

  static int allocationSize(OutgoingDataStreamManager value) {
    return 8;
  }

  static LiftRetVal<OutgoingDataStreamManager> read(Uint8List buf) {
    final handle = buf.buffer.asByteData(buf.offsetInBytes).getInt64(0);
    final pointer = Pointer<Void>.fromAddress(handle);
    return LiftRetVal(OutgoingDataStreamManager.lift(pointer), 8);
  }

  static int write(OutgoingDataStreamManager value, Uint8List buf) {
    final handle = lower(value);
    buf.buffer.asByteData(buf.offsetInBytes).setInt64(0, handle.address);
    return 8;
  }
}

abstract class OutgoingDataStreamManagerDelegate {
  Future<void> onPacketsAvailable(List<Bytes> packets);
}

class FfiConverterCallbackInterfaceOutgoingDataStreamManagerDelegate {
  static final _handleMap =
      UniffiHandleMap<OutgoingDataStreamManagerDelegate>();
  static bool _vtableInitialized = false;
  static OutgoingDataStreamManagerDelegate lift(Pointer<Void> handle) {
    final rawHandle = handle.address;
    if ((rawHandle & 0x1) == 0) {
      return _OutgoingDataStreamManagerDelegateImpl._internal(handle);
    }
    return _handleMap.remove(rawHandle);
  }

  static Pointer<Void> lower(OutgoingDataStreamManagerDelegate value) {
    if (value is _OutgoingDataStreamManagerDelegateImpl) {
      return value.uniffiClonePointer();
    }
    _ensureVTableInitialized();
    final handle = _handleMap.insert(value);
    return Pointer<Void>.fromAddress(handle);
  }

  static void _ensureVTableInitialized() {
    if (!_vtableInitialized) {
      initOutgoingDataStreamManagerDelegateVTable();
      _vtableInitialized = true;
    }
  }

  static LiftRetVal<OutgoingDataStreamManagerDelegate> read(Uint8List buf) {
    final handle = buf.buffer.asByteData(buf.offsetInBytes).getInt64(0);
    final pointer = Pointer<Void>.fromAddress(handle);
    return LiftRetVal(lift(pointer), 8);
  }

  static int write(OutgoingDataStreamManagerDelegate value, Uint8List buf) {
    final handle = lower(value);
    buf.buffer.asByteData(buf.offsetInBytes).setInt64(0, handle.address);
    return 8;
  }

  static int allocationSize(OutgoingDataStreamManagerDelegate value) {
    return 8;
  }
}

typedef UniffiForeignFutureCompleteVoid = Void Function(
  Uint64,
  UniffiForeignFutureResultVoid,
);
typedef UniffiForeignFutureCompleteVoidDart = void Function(
  int,
  UniffiForeignFutureResultVoid,
);

final class UniffiForeignFutureResultVoid extends Struct {
  external RustCallStatus callStatus;
}

typedef UniffiCallbackInterfaceOutgoingDataStreamManagerDelegateMethod0 =
    Void Function(
      Uint64,
      RustBuffer,
      Pointer<NativeFunction<UniffiForeignFutureCompleteVoid>>,
      Uint64,
      Pointer<UniffiForeignFuture>,
    );
typedef UniffiCallbackInterfaceOutgoingDataStreamManagerDelegateMethod0Dart =
    void Function(
      int,
      RustBuffer,
      Pointer<NativeFunction<UniffiForeignFutureCompleteVoid>>,
      int,
      Pointer<UniffiForeignFuture>,
    );
typedef UniffiCallbackInterfaceOutgoingDataStreamManagerDelegateFree =
    Void Function(Uint64);
typedef UniffiCallbackInterfaceOutgoingDataStreamManagerDelegateFreeDart =
    void Function(int);
typedef UniffiCallbackInterfaceOutgoingDataStreamManagerDelegateClone =
    Uint64 Function(Uint64);
typedef UniffiCallbackInterfaceOutgoingDataStreamManagerDelegateCloneDart =
    int Function(int);

final class _OutgoingDataStreamManagerDelegateImpl
    implements OutgoingDataStreamManagerDelegate {
  _OutgoingDataStreamManagerDelegateImpl._internal(this._ptr) {
    _OutgoingDataStreamManagerDelegateImplFinalizer.attach(
      this,
      _ptr,
      detach: this,
    );
  }
  static final Finalizer<Pointer<Void>>
  _OutgoingDataStreamManagerDelegateImplFinalizer = Finalizer<Pointer<Void>>((
    ptr,
  ) {
    rustCall(
      (status) => uniffi_livekit_ffi_fn_free_outgoingdatastreammanagerdelegate(
        ptr,
        status,
      ),
    );
  });
  final Pointer<Void> _ptr;
  bool _uniffiDisposed = false;
  Pointer<Void> uniffiClonePointer() {
    if (_uniffiDisposed) {
      throw StateError(
        "Cannot use a disposed OutgoingDataStreamManagerDelegate",
      );
    }
    return rustCall(
      (status) => uniffi_livekit_ffi_fn_clone_outgoingdatastreammanagerdelegate(
        _ptr,
        status,
      ),
    );
  }

  void dispose() {
    if (_uniffiDisposed) {
      return;
    }
    final status = calloc<RustCallStatus>();
    _uniffiDisposed = true;
    _OutgoingDataStreamManagerDelegateImplFinalizer.detach(this);
    try {
      uniffi_livekit_ffi_fn_free_outgoingdatastreammanagerdelegate(
        _ptr,
        status,
      );
      checkCallStatus(NullRustCallStatusErrorHandler(), status);
    } finally {
      calloc.free(status);
    }
  }

  @override
  Future<void> onPacketsAvailable(List<Bytes> packets) {
    return uniffiRustCallAsync(
      () =>
          uniffi_livekit_ffi_fn_method_outgoingdatastreammanagerdelegate_on_packets_available(
            uniffiClonePointer(),
            FfiConverterSequenceBytes.lower(packets),
          ),
      ffi_livekit_ffi_rust_future_poll_void,
      ffi_livekit_ffi_rust_future_complete_void,
      ffi_livekit_ffi_rust_future_free_void,
      (_) {},
      packetDeliveryExceptionErrorHandler,
    );
  }
}

final class UniffiVTableCallbackInterfaceOutgoingDataStreamManagerDelegate
    extends Struct {
  external Pointer<
    NativeFunction<UniffiCallbackInterfaceOutgoingDataStreamManagerDelegateFree>
  >
  uniffiFree;
  external Pointer<
    NativeFunction<
      UniffiCallbackInterfaceOutgoingDataStreamManagerDelegateClone
    >
  >
  uniffiClone;
  external Pointer<
    NativeFunction<
      UniffiCallbackInterfaceOutgoingDataStreamManagerDelegateMethod0
    >
  >
  onPacketsAvailable;
}

void outgoingDataStreamManagerDelegateOnPacketsAvailable(
  int uniffiHandle,
  RustBuffer packets,
  Pointer<NativeFunction<UniffiForeignFutureCompleteVoid>> uniffiFutureCallback,
  int uniffiCallbackData,
  Pointer<UniffiForeignFuture> outReturn,
) {
  try {
    final callback = uniffiFutureCallback
        .asFunction<UniffiForeignFutureCompleteVoidDart>();
    final state = UniffiForeignFutureState();
    final handle = uniffiForeignFutureHandleMap.insert(state);
    outReturn.ref.handle = handle;
    outReturn.ref.free = uniffiForeignFutureFreePointer;
    () async {
      var completed = false;
      try {
        final obj =
            FfiConverterCallbackInterfaceOutgoingDataStreamManagerDelegate
                ._handleMap
                .get(uniffiHandle);
        final arg0 = FfiConverterSequenceBytes.lift(packets);
        final result = await obj.onPacketsAvailable(arg0);
        if (completed) {
          return;
        }
        final resultStruct = Struct.create<UniffiForeignFutureResultVoid>();
        {
          resultStruct.callStatus.code = CALL_SUCCESS;
          completed = true;
          uniffiForeignFutureHandleMap.maybeRemove(handle);
          callback(uniffiCallbackData, resultStruct);
        }
      } catch (e) {
        if (completed) {
          return;
        }
        final resultStruct = Struct.create<UniffiForeignFutureResultVoid>();
        {
          resultStruct.callStatus.code = CALL_UNEXPECTED_ERROR;
          try {
            if (e is PacketDeliveryException) {
              final buffer = FfiConverterPacketDeliveryException.lower(e);
              resultStruct.callStatus.errorBuf = buffer;
              resultStruct.callStatus.code = CALL_ERROR;
            } else {
              resultStruct.callStatus.errorBuf = FfiConverterString.lower(
                e.toString(),
              );
            }
          } catch (_) {
            resultStruct.callStatus.code = CALL_UNEXPECTED_ERROR;
            try {
              resultStruct.callStatus.errorBuf = FfiConverterString.lower(
                "uniffi: callback error could not be encoded",
              );
            } catch (_) {
              resultStruct.callStatus.errorBuf = Struct.create<RustBuffer>();
            }
          }
          completed = true;
          uniffiForeignFutureHandleMap.maybeRemove(handle);
          callback(uniffiCallbackData, resultStruct);
        }
      } finally {
        uniffiForeignFutureHandleMap.maybeRemove(handle);
      }
    }();
  } finally {
    uniffiFreeRustBuffer(packets);
  }
}

final Pointer<
  NativeFunction<
    UniffiCallbackInterfaceOutgoingDataStreamManagerDelegateMethod0
  >
>
outgoingDataStreamManagerDelegateOnPacketsAvailablePointer =
    Pointer.fromFunction<
      UniffiCallbackInterfaceOutgoingDataStreamManagerDelegateMethod0
    >(outgoingDataStreamManagerDelegateOnPacketsAvailable);
void outgoingDataStreamManagerDelegateFreeCallback(int handle) {
  try {
    FfiConverterCallbackInterfaceOutgoingDataStreamManagerDelegate._handleMap
        .remove(handle);
  } catch (e) {}
}

final Pointer<
  NativeFunction<UniffiCallbackInterfaceOutgoingDataStreamManagerDelegateFree>
>
outgoingDataStreamManagerDelegateFreePointer =
    Pointer.fromFunction<
      UniffiCallbackInterfaceOutgoingDataStreamManagerDelegateFree
    >(outgoingDataStreamManagerDelegateFreeCallback);
int outgoingDataStreamManagerDelegateCloneCallback(int handle) {
  try {
    final obj = FfiConverterCallbackInterfaceOutgoingDataStreamManagerDelegate
        ._handleMap
        .get(handle);
    final newHandle =
        FfiConverterCallbackInterfaceOutgoingDataStreamManagerDelegate
            ._handleMap
            .insert(obj);
    return newHandle;
  } catch (e) {
    return 0;
  }
}

final Pointer<
  NativeFunction<UniffiCallbackInterfaceOutgoingDataStreamManagerDelegateClone>
>
outgoingDataStreamManagerDelegateClonePointer =
    Pointer.fromFunction<
      UniffiCallbackInterfaceOutgoingDataStreamManagerDelegateClone
    >(outgoingDataStreamManagerDelegateCloneCallback, 0);
late final Pointer<
  UniffiVTableCallbackInterfaceOutgoingDataStreamManagerDelegate
>
outgoingDataStreamManagerDelegateVTable;
void initOutgoingDataStreamManagerDelegateVTable() {
  if (FfiConverterCallbackInterfaceOutgoingDataStreamManagerDelegate
      ._vtableInitialized) {
    return;
  }
  outgoingDataStreamManagerDelegateVTable =
      calloc<UniffiVTableCallbackInterfaceOutgoingDataStreamManagerDelegate>();
  outgoingDataStreamManagerDelegateVTable.ref.uniffiFree =
      outgoingDataStreamManagerDelegateFreePointer;
  outgoingDataStreamManagerDelegateVTable.ref.uniffiClone =
      outgoingDataStreamManagerDelegateClonePointer;
  outgoingDataStreamManagerDelegateVTable.ref.onPacketsAvailable =
      outgoingDataStreamManagerDelegateOnPacketsAvailablePointer;
  rustCall((status) {
    uniffi_livekit_ffi_fn_init_callback_vtable_outgoingdatastreammanagerdelegate(
      outgoingDataStreamManagerDelegateVTable,
    );
    checkCallStatus(NullRustCallStatusErrorHandler(), status);
  });
  FfiConverterCallbackInterfaceOutgoingDataStreamManagerDelegate
          ._vtableInitialized =
      true;
}

abstract class RemoteParticipantRegistryDelegate {
  int remoteClientProtocol(String identity);
  List<ClientCapability> remoteCapabilities(String identity);
  List<String> remoteIdentities();
}

class FfiConverterCallbackInterfaceRemoteParticipantRegistryDelegate {
  static final _handleMap =
      UniffiHandleMap<RemoteParticipantRegistryDelegate>();
  static bool _vtableInitialized = false;
  static RemoteParticipantRegistryDelegate lift(Pointer<Void> handle) {
    final rawHandle = handle.address;
    if ((rawHandle & 0x1) == 0) {
      return _RemoteParticipantRegistryDelegateImpl._internal(handle);
    }
    return _handleMap.remove(rawHandle);
  }

  static Pointer<Void> lower(RemoteParticipantRegistryDelegate value) {
    if (value is _RemoteParticipantRegistryDelegateImpl) {
      return value.uniffiClonePointer();
    }
    _ensureVTableInitialized();
    final handle = _handleMap.insert(value);
    return Pointer<Void>.fromAddress(handle);
  }

  static void _ensureVTableInitialized() {
    if (!_vtableInitialized) {
      initRemoteParticipantRegistryDelegateVTable();
      _vtableInitialized = true;
    }
  }

  static LiftRetVal<RemoteParticipantRegistryDelegate> read(Uint8List buf) {
    final handle = buf.buffer.asByteData(buf.offsetInBytes).getInt64(0);
    final pointer = Pointer<Void>.fromAddress(handle);
    return LiftRetVal(lift(pointer), 8);
  }

  static int write(RemoteParticipantRegistryDelegate value, Uint8List buf) {
    final handle = lower(value);
    buf.buffer.asByteData(buf.offsetInBytes).setInt64(0, handle.address);
    return 8;
  }

  static int allocationSize(RemoteParticipantRegistryDelegate value) {
    return 8;
  }
}

typedef UniffiCallbackInterfaceRemoteParticipantRegistryDelegateMethod0 =
    Void Function(Uint64, RustBuffer, Pointer<Int32>, Pointer<RustCallStatus>);
typedef UniffiCallbackInterfaceRemoteParticipantRegistryDelegateMethod0Dart =
    void Function(int, RustBuffer, Pointer<Int32>, Pointer<RustCallStatus>);
typedef UniffiCallbackInterfaceRemoteParticipantRegistryDelegateMethod1 =
    Void Function(
      Uint64,
      RustBuffer,
      Pointer<RustBuffer>,
      Pointer<RustCallStatus>,
    );
typedef UniffiCallbackInterfaceRemoteParticipantRegistryDelegateMethod1Dart =
    void Function(
      int,
      RustBuffer,
      Pointer<RustBuffer>,
      Pointer<RustCallStatus>,
    );
typedef UniffiCallbackInterfaceRemoteParticipantRegistryDelegateMethod2 =
    Void Function(Uint64, Pointer<RustBuffer>, Pointer<RustCallStatus>);
typedef UniffiCallbackInterfaceRemoteParticipantRegistryDelegateMethod2Dart =
    void Function(int, Pointer<RustBuffer>, Pointer<RustCallStatus>);
typedef UniffiCallbackInterfaceRemoteParticipantRegistryDelegateFree =
    Void Function(Uint64);
typedef UniffiCallbackInterfaceRemoteParticipantRegistryDelegateFreeDart =
    void Function(int);
typedef UniffiCallbackInterfaceRemoteParticipantRegistryDelegateClone =
    Uint64 Function(Uint64);
typedef UniffiCallbackInterfaceRemoteParticipantRegistryDelegateCloneDart =
    int Function(int);

final class _RemoteParticipantRegistryDelegateImpl
    implements RemoteParticipantRegistryDelegate {
  _RemoteParticipantRegistryDelegateImpl._internal(this._ptr) {
    _RemoteParticipantRegistryDelegateImplFinalizer.attach(
      this,
      _ptr,
      detach: this,
    );
  }
  static final Finalizer<Pointer<Void>>
  _RemoteParticipantRegistryDelegateImplFinalizer = Finalizer<Pointer<Void>>((
    ptr,
  ) {
    rustCall(
      (status) => uniffi_livekit_ffi_fn_free_remoteparticipantregistrydelegate(
        ptr,
        status,
      ),
    );
  });
  final Pointer<Void> _ptr;
  bool _uniffiDisposed = false;
  Pointer<Void> uniffiClonePointer() {
    if (_uniffiDisposed) {
      throw StateError(
        "Cannot use a disposed RemoteParticipantRegistryDelegate",
      );
    }
    return rustCall(
      (status) => uniffi_livekit_ffi_fn_clone_remoteparticipantregistrydelegate(
        _ptr,
        status,
      ),
    );
  }

  void dispose() {
    if (_uniffiDisposed) {
      return;
    }
    final status = calloc<RustCallStatus>();
    _uniffiDisposed = true;
    _RemoteParticipantRegistryDelegateImplFinalizer.detach(this);
    try {
      uniffi_livekit_ffi_fn_free_remoteparticipantregistrydelegate(
        _ptr,
        status,
      );
      checkCallStatus(NullRustCallStatusErrorHandler(), status);
    } finally {
      calloc.free(status);
    }
  }

  @override
  int remoteClientProtocol(String identity) {
    return rustCallWithLifter(
      (status) =>
          uniffi_livekit_ffi_fn_method_remoteparticipantregistrydelegate_remote_client_protocol(
            uniffiClonePointer(),
            FfiConverterString.lower(identity),
            status,
          ),
      FfiConverterInt32.lift,
      null,
    );
  }

  @override
  List<ClientCapability> remoteCapabilities(String identity) {
    return rustCallWithLifter(
      (status) =>
          uniffi_livekit_ffi_fn_method_remoteparticipantregistrydelegate_remote_capabilities(
            uniffiClonePointer(),
            FfiConverterString.lower(identity),
            status,
          ),
      FfiConverterSequenceClientCapability.lift,
      null,
    );
  }

  @override
  List<String> remoteIdentities() {
    return rustCallWithLifter(
      (status) =>
          uniffi_livekit_ffi_fn_method_remoteparticipantregistrydelegate_remote_identities(
            uniffiClonePointer(),
            status,
          ),
      FfiConverterSequenceString.lift,
      null,
    );
  }
}

final class UniffiVTableCallbackInterfaceRemoteParticipantRegistryDelegate
    extends Struct {
  external Pointer<
    NativeFunction<UniffiCallbackInterfaceRemoteParticipantRegistryDelegateFree>
  >
  uniffiFree;
  external Pointer<
    NativeFunction<
      UniffiCallbackInterfaceRemoteParticipantRegistryDelegateClone
    >
  >
  uniffiClone;
  external Pointer<
    NativeFunction<
      UniffiCallbackInterfaceRemoteParticipantRegistryDelegateMethod0
    >
  >
  remoteClientProtocol;
  external Pointer<
    NativeFunction<
      UniffiCallbackInterfaceRemoteParticipantRegistryDelegateMethod1
    >
  >
  remoteCapabilities;
  external Pointer<
    NativeFunction<
      UniffiCallbackInterfaceRemoteParticipantRegistryDelegateMethod2
    >
  >
  remoteIdentities;
}

void remoteParticipantRegistryDelegateRemoteClientProtocol(
  int uniffiHandle,
  RustBuffer identity,
  Pointer<Int32> outReturn,
  Pointer<RustCallStatus> callStatus,
) {
  final status = callStatus.ref;
  try {
    final obj = FfiConverterCallbackInterfaceRemoteParticipantRegistryDelegate
        ._handleMap
        .get(uniffiHandle);
    final arg0 = FfiConverterString.lift(identity);
    final result = obj.remoteClientProtocol(arg0);
    outReturn.value = FfiConverterInt32.lower(result);
  } catch (e) {
    status.code = CALL_UNEXPECTED_ERROR;
    try {
      status.errorBuf = FfiConverterString.lower(e.toString());
    } catch (_) {
      status.code = CALL_UNEXPECTED_ERROR;
      try {
        status.errorBuf = FfiConverterString.lower(
          "uniffi: callback error could not be encoded",
        );
      } catch (_) {
        status.errorBuf = Struct.create<RustBuffer>();
      }
    }
  } finally {
    uniffiFreeRustBuffer(identity);
  }
}

final Pointer<
  NativeFunction<
    UniffiCallbackInterfaceRemoteParticipantRegistryDelegateMethod0
  >
>
remoteParticipantRegistryDelegateRemoteClientProtocolPointer =
    Pointer.fromFunction<
      UniffiCallbackInterfaceRemoteParticipantRegistryDelegateMethod0
    >(remoteParticipantRegistryDelegateRemoteClientProtocol);
void remoteParticipantRegistryDelegateRemoteCapabilities(
  int uniffiHandle,
  RustBuffer identity,
  Pointer<RustBuffer> outReturn,
  Pointer<RustCallStatus> callStatus,
) {
  final status = callStatus.ref;
  try {
    final obj = FfiConverterCallbackInterfaceRemoteParticipantRegistryDelegate
        ._handleMap
        .get(uniffiHandle);
    final arg0 = FfiConverterString.lift(identity);
    final result = obj.remoteCapabilities(arg0);
    outReturn.ref = FfiConverterSequenceClientCapability.lower(result);
  } catch (e) {
    status.code = CALL_UNEXPECTED_ERROR;
    try {
      status.errorBuf = FfiConverterString.lower(e.toString());
    } catch (_) {
      status.code = CALL_UNEXPECTED_ERROR;
      try {
        status.errorBuf = FfiConverterString.lower(
          "uniffi: callback error could not be encoded",
        );
      } catch (_) {
        status.errorBuf = Struct.create<RustBuffer>();
      }
    }
  } finally {
    uniffiFreeRustBuffer(identity);
  }
}

final Pointer<
  NativeFunction<
    UniffiCallbackInterfaceRemoteParticipantRegistryDelegateMethod1
  >
>
remoteParticipantRegistryDelegateRemoteCapabilitiesPointer =
    Pointer.fromFunction<
      UniffiCallbackInterfaceRemoteParticipantRegistryDelegateMethod1
    >(remoteParticipantRegistryDelegateRemoteCapabilities);
void remoteParticipantRegistryDelegateRemoteIdentities(
  int uniffiHandle,
  Pointer<RustBuffer> outReturn,
  Pointer<RustCallStatus> callStatus,
) {
  final status = callStatus.ref;
  try {
    final obj = FfiConverterCallbackInterfaceRemoteParticipantRegistryDelegate
        ._handleMap
        .get(uniffiHandle);
    final result = obj.remoteIdentities();
    outReturn.ref = FfiConverterSequenceString.lower(result);
  } catch (e) {
    status.code = CALL_UNEXPECTED_ERROR;
    try {
      status.errorBuf = FfiConverterString.lower(e.toString());
    } catch (_) {
      status.code = CALL_UNEXPECTED_ERROR;
      try {
        status.errorBuf = FfiConverterString.lower(
          "uniffi: callback error could not be encoded",
        );
      } catch (_) {
        status.errorBuf = Struct.create<RustBuffer>();
      }
    }
  } finally {}
}

final Pointer<
  NativeFunction<
    UniffiCallbackInterfaceRemoteParticipantRegistryDelegateMethod2
  >
>
remoteParticipantRegistryDelegateRemoteIdentitiesPointer =
    Pointer.fromFunction<
      UniffiCallbackInterfaceRemoteParticipantRegistryDelegateMethod2
    >(remoteParticipantRegistryDelegateRemoteIdentities);
void remoteParticipantRegistryDelegateFreeCallback(int handle) {
  try {
    FfiConverterCallbackInterfaceRemoteParticipantRegistryDelegate._handleMap
        .remove(handle);
  } catch (e) {}
}

final Pointer<
  NativeFunction<UniffiCallbackInterfaceRemoteParticipantRegistryDelegateFree>
>
remoteParticipantRegistryDelegateFreePointer =
    Pointer.fromFunction<
      UniffiCallbackInterfaceRemoteParticipantRegistryDelegateFree
    >(remoteParticipantRegistryDelegateFreeCallback);
int remoteParticipantRegistryDelegateCloneCallback(int handle) {
  try {
    final obj = FfiConverterCallbackInterfaceRemoteParticipantRegistryDelegate
        ._handleMap
        .get(handle);
    final newHandle =
        FfiConverterCallbackInterfaceRemoteParticipantRegistryDelegate
            ._handleMap
            .insert(obj);
    return newHandle;
  } catch (e) {
    return 0;
  }
}

final Pointer<
  NativeFunction<UniffiCallbackInterfaceRemoteParticipantRegistryDelegateClone>
>
remoteParticipantRegistryDelegateClonePointer =
    Pointer.fromFunction<
      UniffiCallbackInterfaceRemoteParticipantRegistryDelegateClone
    >(remoteParticipantRegistryDelegateCloneCallback, 0);
late final Pointer<
  UniffiVTableCallbackInterfaceRemoteParticipantRegistryDelegate
>
remoteParticipantRegistryDelegateVTable;
void initRemoteParticipantRegistryDelegateVTable() {
  if (FfiConverterCallbackInterfaceRemoteParticipantRegistryDelegate
      ._vtableInitialized) {
    return;
  }
  remoteParticipantRegistryDelegateVTable =
      calloc<UniffiVTableCallbackInterfaceRemoteParticipantRegistryDelegate>();
  remoteParticipantRegistryDelegateVTable.ref.uniffiFree =
      remoteParticipantRegistryDelegateFreePointer;
  remoteParticipantRegistryDelegateVTable.ref.uniffiClone =
      remoteParticipantRegistryDelegateClonePointer;
  remoteParticipantRegistryDelegateVTable.ref.remoteClientProtocol =
      remoteParticipantRegistryDelegateRemoteClientProtocolPointer;
  remoteParticipantRegistryDelegateVTable.ref.remoteCapabilities =
      remoteParticipantRegistryDelegateRemoteCapabilitiesPointer;
  remoteParticipantRegistryDelegateVTable.ref.remoteIdentities =
      remoteParticipantRegistryDelegateRemoteIdentitiesPointer;
  rustCall((status) {
    uniffi_livekit_ffi_fn_init_callback_vtable_remoteparticipantregistrydelegate(
      remoteParticipantRegistryDelegateVTable,
    );
    checkCallStatus(NullRustCallStatusErrorHandler(), status);
  });
  FfiConverterCallbackInterfaceRemoteParticipantRegistryDelegate
          ._vtableInitialized =
      true;
}

abstract class StreamProgressDelegate {
  void onProgress(StreamProgress progress);
}

class FfiConverterCallbackInterfaceStreamProgressDelegate {
  static final _handleMap = UniffiHandleMap<StreamProgressDelegate>();
  static bool _vtableInitialized = false;
  static StreamProgressDelegate lift(Pointer<Void> handle) {
    final rawHandle = handle.address;
    if ((rawHandle & 0x1) == 0) {
      return _StreamProgressDelegateImpl._internal(handle);
    }
    return _handleMap.remove(rawHandle);
  }

  static Pointer<Void> lower(StreamProgressDelegate value) {
    if (value is _StreamProgressDelegateImpl) {
      return value.uniffiClonePointer();
    }
    _ensureVTableInitialized();
    final handle = _handleMap.insert(value);
    return Pointer<Void>.fromAddress(handle);
  }

  static void _ensureVTableInitialized() {
    if (!_vtableInitialized) {
      initStreamProgressDelegateVTable();
      _vtableInitialized = true;
    }
  }

  static LiftRetVal<StreamProgressDelegate> read(Uint8List buf) {
    final handle = buf.buffer.asByteData(buf.offsetInBytes).getInt64(0);
    final pointer = Pointer<Void>.fromAddress(handle);
    return LiftRetVal(lift(pointer), 8);
  }

  static int write(StreamProgressDelegate value, Uint8List buf) {
    final handle = lower(value);
    buf.buffer.asByteData(buf.offsetInBytes).setInt64(0, handle.address);
    return 8;
  }

  static int allocationSize(StreamProgressDelegate value) {
    return 8;
  }
}

typedef UniffiCallbackInterfaceStreamProgressDelegateMethod0 = Void Function(
  Uint64,
  RustBuffer,
  Pointer<Void>,
  Pointer<RustCallStatus>,
);
typedef UniffiCallbackInterfaceStreamProgressDelegateMethod0Dart =
    void Function(int, RustBuffer, Pointer<Void>, Pointer<RustCallStatus>);
typedef UniffiCallbackInterfaceStreamProgressDelegateFree = Void Function(
  Uint64,
);
typedef UniffiCallbackInterfaceStreamProgressDelegateFreeDart = void Function(
  int,
);
typedef UniffiCallbackInterfaceStreamProgressDelegateClone = Uint64 Function(
  Uint64,
);
typedef UniffiCallbackInterfaceStreamProgressDelegateCloneDart = int Function(
  int,
);

final class _StreamProgressDelegateImpl implements StreamProgressDelegate {
  _StreamProgressDelegateImpl._internal(this._ptr) {
    _StreamProgressDelegateImplFinalizer.attach(this, _ptr, detach: this);
  }
  static final Finalizer<Pointer<Void>> _StreamProgressDelegateImplFinalizer =
      Finalizer<Pointer<Void>>((ptr) {
        rustCall(
          (status) =>
              uniffi_livekit_ffi_fn_free_streamprogressdelegate(ptr, status),
        );
      });
  final Pointer<Void> _ptr;
  bool _uniffiDisposed = false;
  Pointer<Void> uniffiClonePointer() {
    if (_uniffiDisposed) {
      throw StateError("Cannot use a disposed StreamProgressDelegate");
    }
    return rustCall(
      (status) =>
          uniffi_livekit_ffi_fn_clone_streamprogressdelegate(_ptr, status),
    );
  }

  void dispose() {
    if (_uniffiDisposed) {
      return;
    }
    final status = calloc<RustCallStatus>();
    _uniffiDisposed = true;
    _StreamProgressDelegateImplFinalizer.detach(this);
    try {
      uniffi_livekit_ffi_fn_free_streamprogressdelegate(_ptr, status);
      checkCallStatus(NullRustCallStatusErrorHandler(), status);
    } finally {
      calloc.free(status);
    }
  }

  @override
  void onProgress(StreamProgress progress) {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_streamprogressdelegate_on_progress(
        uniffiClonePointer(),
        FfiConverterStreamProgress.lower(progress),
        status,
      );
    }, null);
  }
}

final class UniffiVTableCallbackInterfaceStreamProgressDelegate extends Struct {
  external Pointer<
    NativeFunction<UniffiCallbackInterfaceStreamProgressDelegateFree>
  >
  uniffiFree;
  external Pointer<
    NativeFunction<UniffiCallbackInterfaceStreamProgressDelegateClone>
  >
  uniffiClone;
  external Pointer<
    NativeFunction<UniffiCallbackInterfaceStreamProgressDelegateMethod0>
  >
  onProgress;
}

void streamProgressDelegateOnProgress(
  int uniffiHandle,
  RustBuffer progress,
  Pointer<Void> outReturn,
  Pointer<RustCallStatus> callStatus,
) {
  final status = callStatus.ref;
  try {
    final obj = FfiConverterCallbackInterfaceStreamProgressDelegate._handleMap
        .get(uniffiHandle);
    final arg0 = FfiConverterStreamProgress.lift(progress);
    obj.onProgress(arg0);
    status.code = CALL_SUCCESS;
  } catch (e) {
    status.code = CALL_UNEXPECTED_ERROR;
    try {
      status.errorBuf = FfiConverterString.lower(e.toString());
    } catch (_) {
      status.code = CALL_UNEXPECTED_ERROR;
      try {
        status.errorBuf = FfiConverterString.lower(
          "uniffi: callback error could not be encoded",
        );
      } catch (_) {
        status.errorBuf = Struct.create<RustBuffer>();
      }
    }
  } finally {
    uniffiFreeRustBuffer(progress);
  }
}

final Pointer<
  NativeFunction<UniffiCallbackInterfaceStreamProgressDelegateMethod0>
>
streamProgressDelegateOnProgressPointer =
    Pointer.fromFunction<UniffiCallbackInterfaceStreamProgressDelegateMethod0>(
      streamProgressDelegateOnProgress,
    );
void streamProgressDelegateFreeCallback(int handle) {
  try {
    FfiConverterCallbackInterfaceStreamProgressDelegate._handleMap.remove(
      handle,
    );
  } catch (e) {}
}

final Pointer<NativeFunction<UniffiCallbackInterfaceStreamProgressDelegateFree>>
streamProgressDelegateFreePointer =
    Pointer.fromFunction<UniffiCallbackInterfaceStreamProgressDelegateFree>(
      streamProgressDelegateFreeCallback,
    );
int streamProgressDelegateCloneCallback(int handle) {
  try {
    final obj = FfiConverterCallbackInterfaceStreamProgressDelegate._handleMap
        .get(handle);
    final newHandle = FfiConverterCallbackInterfaceStreamProgressDelegate
        ._handleMap
        .insert(obj);
    return newHandle;
  } catch (e) {
    return 0;
  }
}

final Pointer<
  NativeFunction<UniffiCallbackInterfaceStreamProgressDelegateClone>
>
streamProgressDelegateClonePointer =
    Pointer.fromFunction<UniffiCallbackInterfaceStreamProgressDelegateClone>(
      streamProgressDelegateCloneCallback,
      0,
    );
late final Pointer<UniffiVTableCallbackInterfaceStreamProgressDelegate>
streamProgressDelegateVTable;
void initStreamProgressDelegateVTable() {
  if (FfiConverterCallbackInterfaceStreamProgressDelegate._vtableInitialized) {
    return;
  }
  streamProgressDelegateVTable =
      calloc<UniffiVTableCallbackInterfaceStreamProgressDelegate>();
  streamProgressDelegateVTable.ref.uniffiFree =
      streamProgressDelegateFreePointer;
  streamProgressDelegateVTable.ref.uniffiClone =
      streamProgressDelegateClonePointer;
  streamProgressDelegateVTable.ref.onProgress =
      streamProgressDelegateOnProgressPointer;
  rustCall((status) {
    uniffi_livekit_ffi_fn_init_callback_vtable_streamprogressdelegate(
      streamProgressDelegateVTable,
    );
    checkCallStatus(NullRustCallStatusErrorHandler(), status);
  });
  FfiConverterCallbackInterfaceStreamProgressDelegate._vtableInitialized = true;
}

abstract class TextStreamWriterInterface {
  Future<void> close({
    String? reason = null,
    Map<String, String> attributes = const {},
  });
  Future<void> closeWithReason({required String reason});
  TextStreamInfo info();
  Future<bool> isOpen();
  Future<void> write({required String text});
}

final _TextStreamWriterFinalizer = Finalizer<Pointer<Void>>((ptr) {
  rustCall(
    (status) => uniffi_livekit_ffi_fn_free_textstreamwriter(ptr, status),
  );
});

class TextStreamWriter implements TextStreamWriterInterface {
  late final Pointer<Void> _ptr;
  bool _uniffiDisposed = false;
  TextStreamWriter._(this._ptr) {
    _TextStreamWriterFinalizer.attach(this, _ptr, detach: this);
  }
  factory TextStreamWriter.lift(Pointer<Void> ptr) {
    return TextStreamWriter._(ptr);
  }
  Pointer<Void> uniffiClonePointer() {
    if (_uniffiDisposed) {
      throw StateError("Cannot use a disposed TextStreamWriter");
    }
    return rustCall(
      (status) => uniffi_livekit_ffi_fn_clone_textstreamwriter(_ptr, status),
    );
  }

  void dispose() {
    if (_uniffiDisposed) {
      return;
    }
    final status = calloc<RustCallStatus>();
    _uniffiDisposed = true;
    _TextStreamWriterFinalizer.detach(this);
    try {
      uniffi_livekit_ffi_fn_free_textstreamwriter(_ptr, status);
      checkCallStatus(NullRustCallStatusErrorHandler(), status);
    } finally {
      calloc.free(status);
    }
  }

  Future<void> close({
    String? reason = null,
    Map<String, String> attributes = const {},
  }) {
    return uniffiRustCallAsync(
      () => uniffi_livekit_ffi_fn_method_textstreamwriter_close(
        uniffiClonePointer(),
        FfiConverterOptionalString.lower(reason),
        FfiConverterMapStringToString.lower(attributes),
      ),
      ffi_livekit_ffi_rust_future_poll_void,
      ffi_livekit_ffi_rust_future_complete_void,
      ffi_livekit_ffi_rust_future_free_void,
      (_) {},
      dataStreamExceptionErrorHandler,
    );
  }

  Future<void> closeWithReason({required String reason}) {
    return uniffiRustCallAsync(
      () => uniffi_livekit_ffi_fn_method_textstreamwriter_close_with_reason(
        uniffiClonePointer(),
        FfiConverterString.lower(reason),
      ),
      ffi_livekit_ffi_rust_future_poll_void,
      ffi_livekit_ffi_rust_future_complete_void,
      ffi_livekit_ffi_rust_future_free_void,
      (_) {},
      dataStreamExceptionErrorHandler,
    );
  }

  TextStreamInfo info() {
    return rustCallWithLifter(
      (status) => uniffi_livekit_ffi_fn_method_textstreamwriter_info(
        uniffiClonePointer(),
        status,
      ),
      FfiConverterTextStreamInfo.lift,
      null,
    );
  }

  Future<bool> isOpen() {
    return uniffiRustCallAsync(
      () => uniffi_livekit_ffi_fn_method_textstreamwriter_is_open(
        uniffiClonePointer(),
      ),
      ffi_livekit_ffi_rust_future_poll_i8,
      ffi_livekit_ffi_rust_future_complete_i8,
      ffi_livekit_ffi_rust_future_free_i8,
      FfiConverterBool.lift,
      null,
    );
  }

  Future<void> write({required String text}) {
    return uniffiRustCallAsync(
      () => uniffi_livekit_ffi_fn_method_textstreamwriter_write(
        uniffiClonePointer(),
        FfiConverterString.lower(text),
      ),
      ffi_livekit_ffi_rust_future_poll_void,
      ffi_livekit_ffi_rust_future_complete_void,
      ffi_livekit_ffi_rust_future_free_void,
      (_) {},
      dataStreamExceptionErrorHandler,
    );
  }
}

class FfiConverterTextStreamWriter {
  static TextStreamWriter lift(Pointer<Void> ptr) {
    return TextStreamWriter.lift(ptr);
  }

  static Pointer<Void> lower(TextStreamWriter value) {
    return value.uniffiClonePointer();
  }

  static int allocationSize(TextStreamWriter value) {
    return 8;
  }

  static LiftRetVal<TextStreamWriter> read(Uint8List buf) {
    final handle = buf.buffer.asByteData(buf.offsetInBytes).getInt64(0);
    final pointer = Pointer<Void>.fromAddress(handle);
    return LiftRetVal(TextStreamWriter.lift(pointer), 8);
  }

  static int write(TextStreamWriter value, Uint8List buf) {
    final handle = lower(value);
    buf.buffer.asByteData(buf.offsetInBytes).setInt64(0, handle.address);
    return 8;
  }
}

abstract class IncomingStreamQueueInterface {
  void close();
  Future<ClosedStream?> nextClosedStream();
  Future<OpenedStream?> nextOpenedStream();
}

final _IncomingStreamQueueFinalizer = Finalizer<Pointer<Void>>((ptr) {
  rustCall(
    (status) => uniffi_livekit_ffi_fn_free_incomingstreamqueue(ptr, status),
  );
});

class IncomingStreamQueue implements IncomingStreamQueueInterface {
  late final Pointer<Void> _ptr;
  bool _uniffiDisposed = false;
  IncomingStreamQueue._(this._ptr) {
    _IncomingStreamQueueFinalizer.attach(this, _ptr, detach: this);
  }
  factory IncomingStreamQueue.lift(Pointer<Void> ptr) {
    return IncomingStreamQueue._(ptr);
  }
  Pointer<Void> uniffiClonePointer() {
    if (_uniffiDisposed) {
      throw StateError("Cannot use a disposed IncomingStreamQueue");
    }
    return rustCall(
      (status) => uniffi_livekit_ffi_fn_clone_incomingstreamqueue(_ptr, status),
    );
  }

  void dispose() {
    if (_uniffiDisposed) {
      return;
    }
    final status = calloc<RustCallStatus>();
    _uniffiDisposed = true;
    _IncomingStreamQueueFinalizer.detach(this);
    try {
      uniffi_livekit_ffi_fn_free_incomingstreamqueue(_ptr, status);
      checkCallStatus(NullRustCallStatusErrorHandler(), status);
    } finally {
      calloc.free(status);
    }
  }

  void close() {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_incomingstreamqueue_close(
        uniffiClonePointer(),
        status,
      );
    }, null);
  }

  Future<ClosedStream?> nextClosedStream() {
    return uniffiRustCallAsync(
      () => uniffi_livekit_ffi_fn_method_incomingstreamqueue_next_closed_stream(
        uniffiClonePointer(),
      ),
      ffi_livekit_ffi_rust_future_poll_rust_buffer,
      ffi_livekit_ffi_rust_future_complete_rust_buffer,
      ffi_livekit_ffi_rust_future_free_rust_buffer,
      FfiConverterOptionalClosedStream.lift,
      null,
    );
  }

  Future<OpenedStream?> nextOpenedStream() {
    return uniffiRustCallAsync(
      () => uniffi_livekit_ffi_fn_method_incomingstreamqueue_next_opened_stream(
        uniffiClonePointer(),
      ),
      ffi_livekit_ffi_rust_future_poll_rust_buffer,
      ffi_livekit_ffi_rust_future_complete_rust_buffer,
      ffi_livekit_ffi_rust_future_free_rust_buffer,
      FfiConverterOptionalOpenedStream.lift,
      null,
    );
  }
}

class FfiConverterIncomingStreamQueue {
  static IncomingStreamQueue lift(Pointer<Void> ptr) {
    return IncomingStreamQueue.lift(ptr);
  }

  static Pointer<Void> lower(IncomingStreamQueue value) {
    return value.uniffiClonePointer();
  }

  static int allocationSize(IncomingStreamQueue value) {
    return 8;
  }

  static LiftRetVal<IncomingStreamQueue> read(Uint8List buf) {
    final handle = buf.buffer.asByteData(buf.offsetInBytes).getInt64(0);
    final pointer = Pointer<Void>.fromAddress(handle);
    return LiftRetVal(IncomingStreamQueue.lift(pointer), 8);
  }

  static int write(IncomingStreamQueue value, Uint8List buf) {
    final handle = lower(value);
    buf.buffer.asByteData(buf.offsetInBytes).setInt64(0, handle.address);
    return 8;
  }
}

abstract class OutgoingBatchAckInterface {
  void complete();
  void fail({required String reason});
}

final _OutgoingBatchAckFinalizer = Finalizer<Pointer<Void>>((ptr) {
  rustCall(
    (status) => uniffi_livekit_ffi_fn_free_outgoingbatchack(ptr, status),
  );
});

class OutgoingBatchAck implements OutgoingBatchAckInterface {
  late final Pointer<Void> _ptr;
  bool _uniffiDisposed = false;
  OutgoingBatchAck._(this._ptr) {
    _OutgoingBatchAckFinalizer.attach(this, _ptr, detach: this);
  }
  factory OutgoingBatchAck.lift(Pointer<Void> ptr) {
    return OutgoingBatchAck._(ptr);
  }
  Pointer<Void> uniffiClonePointer() {
    if (_uniffiDisposed) {
      throw StateError("Cannot use a disposed OutgoingBatchAck");
    }
    return rustCall(
      (status) => uniffi_livekit_ffi_fn_clone_outgoingbatchack(_ptr, status),
    );
  }

  void dispose() {
    if (_uniffiDisposed) {
      return;
    }
    final status = calloc<RustCallStatus>();
    _uniffiDisposed = true;
    _OutgoingBatchAckFinalizer.detach(this);
    try {
      uniffi_livekit_ffi_fn_free_outgoingbatchack(_ptr, status);
      checkCallStatus(NullRustCallStatusErrorHandler(), status);
    } finally {
      calloc.free(status);
    }
  }

  void complete() {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_outgoingbatchack_complete(
        uniffiClonePointer(),
        status,
      );
    }, null);
  }

  void fail({required String reason}) {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_outgoingbatchack_fail(
        uniffiClonePointer(),
        FfiConverterString.lower(reason),
        status,
      );
    }, null);
  }
}

class FfiConverterOutgoingBatchAck {
  static OutgoingBatchAck lift(Pointer<Void> ptr) {
    return OutgoingBatchAck.lift(ptr);
  }

  static Pointer<Void> lower(OutgoingBatchAck value) {
    return value.uniffiClonePointer();
  }

  static int allocationSize(OutgoingBatchAck value) {
    return 8;
  }

  static LiftRetVal<OutgoingBatchAck> read(Uint8List buf) {
    final handle = buf.buffer.asByteData(buf.offsetInBytes).getInt64(0);
    final pointer = Pointer<Void>.fromAddress(handle);
    return LiftRetVal(OutgoingBatchAck.lift(pointer), 8);
  }

  static int write(OutgoingBatchAck value, Uint8List buf) {
    final handle = lower(value);
    buf.buffer.asByteData(buf.offsetInBytes).setInt64(0, handle.address);
    return 8;
  }
}

abstract class OutgoingPacketQueueInterface {
  void close();
  Future<OutgoingPacketBatch?> nextBatch();
}

final _OutgoingPacketQueueFinalizer = Finalizer<Pointer<Void>>((ptr) {
  rustCall(
    (status) => uniffi_livekit_ffi_fn_free_outgoingpacketqueue(ptr, status),
  );
});

class OutgoingPacketQueue implements OutgoingPacketQueueInterface {
  late final Pointer<Void> _ptr;
  bool _uniffiDisposed = false;
  OutgoingPacketQueue._(this._ptr) {
    _OutgoingPacketQueueFinalizer.attach(this, _ptr, detach: this);
  }
  factory OutgoingPacketQueue.lift(Pointer<Void> ptr) {
    return OutgoingPacketQueue._(ptr);
  }
  Pointer<Void> uniffiClonePointer() {
    if (_uniffiDisposed) {
      throw StateError("Cannot use a disposed OutgoingPacketQueue");
    }
    return rustCall(
      (status) => uniffi_livekit_ffi_fn_clone_outgoingpacketqueue(_ptr, status),
    );
  }

  void dispose() {
    if (_uniffiDisposed) {
      return;
    }
    final status = calloc<RustCallStatus>();
    _uniffiDisposed = true;
    _OutgoingPacketQueueFinalizer.detach(this);
    try {
      uniffi_livekit_ffi_fn_free_outgoingpacketqueue(_ptr, status);
      checkCallStatus(NullRustCallStatusErrorHandler(), status);
    } finally {
      calloc.free(status);
    }
  }

  void close() {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_outgoingpacketqueue_close(
        uniffiClonePointer(),
        status,
      );
    }, null);
  }

  Future<OutgoingPacketBatch?> nextBatch() {
    return uniffiRustCallAsync(
      () => uniffi_livekit_ffi_fn_method_outgoingpacketqueue_next_batch(
        uniffiClonePointer(),
      ),
      ffi_livekit_ffi_rust_future_poll_rust_buffer,
      ffi_livekit_ffi_rust_future_complete_rust_buffer,
      ffi_livekit_ffi_rust_future_free_rust_buffer,
      FfiConverterOptionalOutgoingPacketBatch.lift,
      null,
    );
  }
}

class FfiConverterOutgoingPacketQueue {
  static OutgoingPacketQueue lift(Pointer<Void> ptr) {
    return OutgoingPacketQueue.lift(ptr);
  }

  static Pointer<Void> lower(OutgoingPacketQueue value) {
    return value.uniffiClonePointer();
  }

  static int allocationSize(OutgoingPacketQueue value) {
    return 8;
  }

  static LiftRetVal<OutgoingPacketQueue> read(Uint8List buf) {
    final handle = buf.buffer.asByteData(buf.offsetInBytes).getInt64(0);
    final pointer = Pointer<Void>.fromAddress(handle);
    return LiftRetVal(OutgoingPacketQueue.lift(pointer), 8);
  }

  static int write(OutgoingPacketQueue value, Uint8List buf) {
    final handle = lower(value);
    buf.buffer.asByteData(buf.offsetInBytes).setInt64(0, handle.address);
    return 8;
  }
}

abstract class LocalDataTrackManagerInterface {
  void handleSfuPublishResponse({required Uint8List res});
  void handleSfuRequestResponse({required Uint8List res});
  Future<List<Bytes>> publishResponsesForSyncState();
  Future<LocalDataTrack> publishTrack({required DataTrackOptions options});
  void republishTracks();
}

final _LocalDataTrackManagerFinalizer = Finalizer<Pointer<Void>>((ptr) {
  rustCall(
    (status) => uniffi_livekit_ffi_fn_free_localdatatrackmanager(ptr, status),
  );
});

class LocalDataTrackManager implements LocalDataTrackManagerInterface {
  late final Pointer<Void> _ptr;
  bool _uniffiDisposed = false;
  LocalDataTrackManager._(this._ptr) {
    _LocalDataTrackManagerFinalizer.attach(this, _ptr, detach: this);
  }
  LocalDataTrackManager({
    required LocalDataTrackManagerDelegate delegate,
    required EncryptionProvider? encryptionProvider,
  }) : _ptr = rustCall(
         (status) =>
             uniffi_livekit_ffi_fn_constructor_localdatatrackmanager_new(
               FfiConverterCallbackInterfaceLocalDataTrackManagerDelegate.lower(
                 delegate,
               ),
               FfiConverterOptionalEncryptionProvider.lower(encryptionProvider),
               status,
             ),
         null,
       ) {
    _LocalDataTrackManagerFinalizer.attach(this, _ptr, detach: this);
  }
  factory LocalDataTrackManager.lift(Pointer<Void> ptr) {
    return LocalDataTrackManager._(ptr);
  }
  Pointer<Void> uniffiClonePointer() {
    if (_uniffiDisposed) {
      throw StateError("Cannot use a disposed LocalDataTrackManager");
    }
    return rustCall(
      (status) =>
          uniffi_livekit_ffi_fn_clone_localdatatrackmanager(_ptr, status),
    );
  }

  void dispose() {
    if (_uniffiDisposed) {
      return;
    }
    final status = calloc<RustCallStatus>();
    _uniffiDisposed = true;
    _LocalDataTrackManagerFinalizer.detach(this);
    try {
      uniffi_livekit_ffi_fn_free_localdatatrackmanager(_ptr, status);
      checkCallStatus(NullRustCallStatusErrorHandler(), status);
    } finally {
      calloc.free(status);
    }
  }

  void handleSfuPublishResponse({required Uint8List res}) {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_localdatatrackmanager_handle_sfu_publish_response(
        uniffiClonePointer(),
        FfiConverterUint8List.lower(res),
        status,
      );
    }, handleSignalResponseExceptionErrorHandler);
  }

  void handleSfuRequestResponse({required Uint8List res}) {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_localdatatrackmanager_handle_sfu_request_response(
        uniffiClonePointer(),
        FfiConverterUint8List.lower(res),
        status,
      );
    }, handleSignalResponseExceptionErrorHandler);
  }

  Future<List<Bytes>> publishResponsesForSyncState() {
    return uniffiRustCallAsync(
      () =>
          uniffi_livekit_ffi_fn_method_localdatatrackmanager_publish_responses_for_sync_state(
            uniffiClonePointer(),
          ),
      ffi_livekit_ffi_rust_future_poll_rust_buffer,
      ffi_livekit_ffi_rust_future_complete_rust_buffer,
      ffi_livekit_ffi_rust_future_free_rust_buffer,
      FfiConverterSequenceBytes.lift,
      null,
    );
  }

  Future<LocalDataTrack> publishTrack({required DataTrackOptions options}) {
    return uniffiRustCallAsync(
      () => uniffi_livekit_ffi_fn_method_localdatatrackmanager_publish_track(
        uniffiClonePointer(),
        FfiConverterDataTrackOptions.lower(options),
      ),
      ffi_livekit_ffi_rust_future_poll_u64,
      ffi_livekit_ffi_rust_future_complete_u64,
      ffi_livekit_ffi_rust_future_free_u64,
      (ptr) => FfiConverterLocalDataTrack.lift(Pointer<Void>.fromAddress(ptr)),
      publishExceptionErrorHandler,
    );
  }

  void republishTracks() {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_localdatatrackmanager_republish_tracks(
        uniffiClonePointer(),
        status,
      );
    }, null);
  }
}

class FfiConverterLocalDataTrackManager {
  static LocalDataTrackManager lift(Pointer<Void> ptr) {
    return LocalDataTrackManager.lift(ptr);
  }

  static Pointer<Void> lower(LocalDataTrackManager value) {
    return value.uniffiClonePointer();
  }

  static int allocationSize(LocalDataTrackManager value) {
    return 8;
  }

  static LiftRetVal<LocalDataTrackManager> read(Uint8List buf) {
    final handle = buf.buffer.asByteData(buf.offsetInBytes).getInt64(0);
    final pointer = Pointer<Void>.fromAddress(handle);
    return LiftRetVal(LocalDataTrackManager.lift(pointer), 8);
  }

  static int write(LocalDataTrackManager value, Uint8List buf) {
    final handle = lower(value);
    buf.buffer.asByteData(buf.offsetInBytes).setInt64(0, handle.address);
    return 8;
  }
}

abstract class LocalDataTrackManagerDelegate {
  void onSignalRequest(Uint8List request);
  void onPacketsAvailable(List<Bytes> packets);
}

class FfiConverterCallbackInterfaceLocalDataTrackManagerDelegate {
  static final _handleMap = UniffiHandleMap<LocalDataTrackManagerDelegate>();
  static bool _vtableInitialized = false;
  static LocalDataTrackManagerDelegate lift(Pointer<Void> handle) {
    final rawHandle = handle.address;
    if ((rawHandle & 0x1) == 0) {
      return _LocalDataTrackManagerDelegateImpl._internal(handle);
    }
    return _handleMap.remove(rawHandle);
  }

  static Pointer<Void> lower(LocalDataTrackManagerDelegate value) {
    if (value is _LocalDataTrackManagerDelegateImpl) {
      return value.uniffiClonePointer();
    }
    _ensureVTableInitialized();
    final handle = _handleMap.insert(value);
    return Pointer<Void>.fromAddress(handle);
  }

  static void _ensureVTableInitialized() {
    if (!_vtableInitialized) {
      initLocalDataTrackManagerDelegateVTable();
      _vtableInitialized = true;
    }
  }

  static LiftRetVal<LocalDataTrackManagerDelegate> read(Uint8List buf) {
    final handle = buf.buffer.asByteData(buf.offsetInBytes).getInt64(0);
    final pointer = Pointer<Void>.fromAddress(handle);
    return LiftRetVal(lift(pointer), 8);
  }

  static int write(LocalDataTrackManagerDelegate value, Uint8List buf) {
    final handle = lower(value);
    buf.buffer.asByteData(buf.offsetInBytes).setInt64(0, handle.address);
    return 8;
  }

  static int allocationSize(LocalDataTrackManagerDelegate value) {
    return 8;
  }
}

typedef UniffiCallbackInterfaceLocalDataTrackManagerDelegateMethod0 =
    Void Function(Uint64, RustBuffer, Pointer<Void>, Pointer<RustCallStatus>);
typedef UniffiCallbackInterfaceLocalDataTrackManagerDelegateMethod0Dart =
    void Function(int, RustBuffer, Pointer<Void>, Pointer<RustCallStatus>);
typedef UniffiCallbackInterfaceLocalDataTrackManagerDelegateMethod1 =
    Void Function(Uint64, RustBuffer, Pointer<Void>, Pointer<RustCallStatus>);
typedef UniffiCallbackInterfaceLocalDataTrackManagerDelegateMethod1Dart =
    void Function(int, RustBuffer, Pointer<Void>, Pointer<RustCallStatus>);
typedef UniffiCallbackInterfaceLocalDataTrackManagerDelegateFree =
    Void Function(Uint64);
typedef UniffiCallbackInterfaceLocalDataTrackManagerDelegateFreeDart =
    void Function(int);
typedef UniffiCallbackInterfaceLocalDataTrackManagerDelegateClone =
    Uint64 Function(Uint64);
typedef UniffiCallbackInterfaceLocalDataTrackManagerDelegateCloneDart =
    int Function(int);

final class _LocalDataTrackManagerDelegateImpl
    implements LocalDataTrackManagerDelegate {
  _LocalDataTrackManagerDelegateImpl._internal(this._ptr) {
    _LocalDataTrackManagerDelegateImplFinalizer.attach(
      this,
      _ptr,
      detach: this,
    );
  }
  static final Finalizer<Pointer<Void>>
  _LocalDataTrackManagerDelegateImplFinalizer = Finalizer<Pointer<Void>>((ptr) {
    rustCall(
      (status) =>
          uniffi_livekit_ffi_fn_free_localdatatrackmanagerdelegate(ptr, status),
    );
  });
  final Pointer<Void> _ptr;
  bool _uniffiDisposed = false;
  Pointer<Void> uniffiClonePointer() {
    if (_uniffiDisposed) {
      throw StateError("Cannot use a disposed LocalDataTrackManagerDelegate");
    }
    return rustCall(
      (status) => uniffi_livekit_ffi_fn_clone_localdatatrackmanagerdelegate(
        _ptr,
        status,
      ),
    );
  }

  void dispose() {
    if (_uniffiDisposed) {
      return;
    }
    final status = calloc<RustCallStatus>();
    _uniffiDisposed = true;
    _LocalDataTrackManagerDelegateImplFinalizer.detach(this);
    try {
      uniffi_livekit_ffi_fn_free_localdatatrackmanagerdelegate(_ptr, status);
      checkCallStatus(NullRustCallStatusErrorHandler(), status);
    } finally {
      calloc.free(status);
    }
  }

  @override
  void onSignalRequest(Uint8List request) {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_localdatatrackmanagerdelegate_on_signal_request(
        uniffiClonePointer(),
        FfiConverterUint8List.lower(request),
        status,
      );
    }, null);
  }

  @override
  void onPacketsAvailable(List<Bytes> packets) {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_localdatatrackmanagerdelegate_on_packets_available(
        uniffiClonePointer(),
        FfiConverterSequenceBytes.lower(packets),
        status,
      );
    }, null);
  }
}

final class UniffiVTableCallbackInterfaceLocalDataTrackManagerDelegate
    extends Struct {
  external Pointer<
    NativeFunction<UniffiCallbackInterfaceLocalDataTrackManagerDelegateFree>
  >
  uniffiFree;
  external Pointer<
    NativeFunction<UniffiCallbackInterfaceLocalDataTrackManagerDelegateClone>
  >
  uniffiClone;
  external Pointer<
    NativeFunction<UniffiCallbackInterfaceLocalDataTrackManagerDelegateMethod0>
  >
  onSignalRequest;
  external Pointer<
    NativeFunction<UniffiCallbackInterfaceLocalDataTrackManagerDelegateMethod1>
  >
  onPacketsAvailable;
}

void localDataTrackManagerDelegateOnSignalRequest(
  int uniffiHandle,
  RustBuffer request,
  Pointer<Void> outReturn,
  Pointer<RustCallStatus> callStatus,
) {
  final status = callStatus.ref;
  try {
    final obj = FfiConverterCallbackInterfaceLocalDataTrackManagerDelegate
        ._handleMap
        .get(uniffiHandle);
    final arg0 = FfiConverterUint8List.lift(request);
    obj.onSignalRequest(arg0);
    status.code = CALL_SUCCESS;
  } catch (e) {
    status.code = CALL_UNEXPECTED_ERROR;
    try {
      status.errorBuf = FfiConverterString.lower(e.toString());
    } catch (_) {
      status.code = CALL_UNEXPECTED_ERROR;
      try {
        status.errorBuf = FfiConverterString.lower(
          "uniffi: callback error could not be encoded",
        );
      } catch (_) {
        status.errorBuf = Struct.create<RustBuffer>();
      }
    }
  } finally {
    uniffiFreeRustBuffer(request);
  }
}

final Pointer<
  NativeFunction<UniffiCallbackInterfaceLocalDataTrackManagerDelegateMethod0>
>
localDataTrackManagerDelegateOnSignalRequestPointer =
    Pointer.fromFunction<
      UniffiCallbackInterfaceLocalDataTrackManagerDelegateMethod0
    >(localDataTrackManagerDelegateOnSignalRequest);
void localDataTrackManagerDelegateOnPacketsAvailable(
  int uniffiHandle,
  RustBuffer packets,
  Pointer<Void> outReturn,
  Pointer<RustCallStatus> callStatus,
) {
  final status = callStatus.ref;
  try {
    final obj = FfiConverterCallbackInterfaceLocalDataTrackManagerDelegate
        ._handleMap
        .get(uniffiHandle);
    final arg0 = FfiConverterSequenceBytes.lift(packets);
    obj.onPacketsAvailable(arg0);
    status.code = CALL_SUCCESS;
  } catch (e) {
    status.code = CALL_UNEXPECTED_ERROR;
    try {
      status.errorBuf = FfiConverterString.lower(e.toString());
    } catch (_) {
      status.code = CALL_UNEXPECTED_ERROR;
      try {
        status.errorBuf = FfiConverterString.lower(
          "uniffi: callback error could not be encoded",
        );
      } catch (_) {
        status.errorBuf = Struct.create<RustBuffer>();
      }
    }
  } finally {
    uniffiFreeRustBuffer(packets);
  }
}

final Pointer<
  NativeFunction<UniffiCallbackInterfaceLocalDataTrackManagerDelegateMethod1>
>
localDataTrackManagerDelegateOnPacketsAvailablePointer =
    Pointer.fromFunction<
      UniffiCallbackInterfaceLocalDataTrackManagerDelegateMethod1
    >(localDataTrackManagerDelegateOnPacketsAvailable);
void localDataTrackManagerDelegateFreeCallback(int handle) {
  try {
    FfiConverterCallbackInterfaceLocalDataTrackManagerDelegate._handleMap
        .remove(handle);
  } catch (e) {}
}

final Pointer<
  NativeFunction<UniffiCallbackInterfaceLocalDataTrackManagerDelegateFree>
>
localDataTrackManagerDelegateFreePointer =
    Pointer.fromFunction<
      UniffiCallbackInterfaceLocalDataTrackManagerDelegateFree
    >(localDataTrackManagerDelegateFreeCallback);
int localDataTrackManagerDelegateCloneCallback(int handle) {
  try {
    final obj = FfiConverterCallbackInterfaceLocalDataTrackManagerDelegate
        ._handleMap
        .get(handle);
    final newHandle = FfiConverterCallbackInterfaceLocalDataTrackManagerDelegate
        ._handleMap
        .insert(obj);
    return newHandle;
  } catch (e) {
    return 0;
  }
}

final Pointer<
  NativeFunction<UniffiCallbackInterfaceLocalDataTrackManagerDelegateClone>
>
localDataTrackManagerDelegateClonePointer =
    Pointer.fromFunction<
      UniffiCallbackInterfaceLocalDataTrackManagerDelegateClone
    >(localDataTrackManagerDelegateCloneCallback, 0);
late final Pointer<UniffiVTableCallbackInterfaceLocalDataTrackManagerDelegate>
localDataTrackManagerDelegateVTable;
void initLocalDataTrackManagerDelegateVTable() {
  if (FfiConverterCallbackInterfaceLocalDataTrackManagerDelegate
      ._vtableInitialized) {
    return;
  }
  localDataTrackManagerDelegateVTable =
      calloc<UniffiVTableCallbackInterfaceLocalDataTrackManagerDelegate>();
  localDataTrackManagerDelegateVTable.ref.uniffiFree =
      localDataTrackManagerDelegateFreePointer;
  localDataTrackManagerDelegateVTable.ref.uniffiClone =
      localDataTrackManagerDelegateClonePointer;
  localDataTrackManagerDelegateVTable.ref.onSignalRequest =
      localDataTrackManagerDelegateOnSignalRequestPointer;
  localDataTrackManagerDelegateVTable.ref.onPacketsAvailable =
      localDataTrackManagerDelegateOnPacketsAvailablePointer;
  rustCall((status) {
    uniffi_livekit_ffi_fn_init_callback_vtable_localdatatrackmanagerdelegate(
      localDataTrackManagerDelegateVTable,
    );
    checkCallStatus(NullRustCallStatusErrorHandler(), status);
  });
  FfiConverterCallbackInterfaceLocalDataTrackManagerDelegate
          ._vtableInitialized =
      true;
}

abstract class RemoteDataTrackManagerInterface {
  void handlePacketReceived({required Bytes packet});
  void handleSfuJoinResponse({required Uint8List res});
  void handleSfuParticipantUpdate({
    required Uint8List res,
    required String localParticipantIdentity,
  });
  void handleSubscriberHandles({required Uint8List res});
  void resendSubscriptionUpdates();
}

final _RemoteDataTrackManagerFinalizer = Finalizer<Pointer<Void>>((ptr) {
  rustCall(
    (status) => uniffi_livekit_ffi_fn_free_remotedatatrackmanager(ptr, status),
  );
});

class RemoteDataTrackManager implements RemoteDataTrackManagerInterface {
  late final Pointer<Void> _ptr;
  bool _uniffiDisposed = false;
  RemoteDataTrackManager._(this._ptr) {
    _RemoteDataTrackManagerFinalizer.attach(this, _ptr, detach: this);
  }
  RemoteDataTrackManager({
    required RemoteDataTrackManagerDelegate delegate,
    required DecryptionProvider? decryptionProvider,
  }) : _ptr = rustCall(
         (
           status,
         ) => uniffi_livekit_ffi_fn_constructor_remotedatatrackmanager_new(
           FfiConverterCallbackInterfaceRemoteDataTrackManagerDelegate.lower(
             delegate,
           ),
           FfiConverterOptionalDecryptionProvider.lower(decryptionProvider),
           status,
         ),
         null,
       ) {
    _RemoteDataTrackManagerFinalizer.attach(this, _ptr, detach: this);
  }
  factory RemoteDataTrackManager.lift(Pointer<Void> ptr) {
    return RemoteDataTrackManager._(ptr);
  }
  Pointer<Void> uniffiClonePointer() {
    if (_uniffiDisposed) {
      throw StateError("Cannot use a disposed RemoteDataTrackManager");
    }
    return rustCall(
      (status) =>
          uniffi_livekit_ffi_fn_clone_remotedatatrackmanager(_ptr, status),
    );
  }

  void dispose() {
    if (_uniffiDisposed) {
      return;
    }
    final status = calloc<RustCallStatus>();
    _uniffiDisposed = true;
    _RemoteDataTrackManagerFinalizer.detach(this);
    try {
      uniffi_livekit_ffi_fn_free_remotedatatrackmanager(_ptr, status);
      checkCallStatus(NullRustCallStatusErrorHandler(), status);
    } finally {
      calloc.free(status);
    }
  }

  void handlePacketReceived({required Bytes packet}) {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_remotedatatrackmanager_handle_packet_received(
        uniffiClonePointer(),
        FfiConverterBytes.lower(packet),
        status,
      );
    }, null);
  }

  void handleSfuJoinResponse({required Uint8List res}) {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_remotedatatrackmanager_handle_sfu_join_response(
        uniffiClonePointer(),
        FfiConverterUint8List.lower(res),
        status,
      );
    }, handleSignalResponseExceptionErrorHandler);
  }

  void handleSfuParticipantUpdate({
    required Uint8List res,
    required String localParticipantIdentity,
  }) {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_remotedatatrackmanager_handle_sfu_participant_update(
        uniffiClonePointer(),
        FfiConverterUint8List.lower(res),
        FfiConverterString.lower(localParticipantIdentity),
        status,
      );
    }, handleSignalResponseExceptionErrorHandler);
  }

  void handleSubscriberHandles({required Uint8List res}) {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_remotedatatrackmanager_handle_subscriber_handles(
        uniffiClonePointer(),
        FfiConverterUint8List.lower(res),
        status,
      );
    }, handleSignalResponseExceptionErrorHandler);
  }

  void resendSubscriptionUpdates() {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_remotedatatrackmanager_resend_subscription_updates(
        uniffiClonePointer(),
        status,
      );
    }, null);
  }
}

class FfiConverterRemoteDataTrackManager {
  static RemoteDataTrackManager lift(Pointer<Void> ptr) {
    return RemoteDataTrackManager.lift(ptr);
  }

  static Pointer<Void> lower(RemoteDataTrackManager value) {
    return value.uniffiClonePointer();
  }

  static int allocationSize(RemoteDataTrackManager value) {
    return 8;
  }

  static LiftRetVal<RemoteDataTrackManager> read(Uint8List buf) {
    final handle = buf.buffer.asByteData(buf.offsetInBytes).getInt64(0);
    final pointer = Pointer<Void>.fromAddress(handle);
    return LiftRetVal(RemoteDataTrackManager.lift(pointer), 8);
  }

  static int write(RemoteDataTrackManager value, Uint8List buf) {
    final handle = lower(value);
    buf.buffer.asByteData(buf.offsetInBytes).setInt64(0, handle.address);
    return 8;
  }
}

abstract class RemoteDataTrackManagerDelegate {
  void onSignalRequest(Uint8List request);
  void onTrackPublished(RemoteDataTrack track);
  void onTrackUnpublished(DataTrackSid sid);
}

class FfiConverterCallbackInterfaceRemoteDataTrackManagerDelegate {
  static final _handleMap = UniffiHandleMap<RemoteDataTrackManagerDelegate>();
  static bool _vtableInitialized = false;
  static RemoteDataTrackManagerDelegate lift(Pointer<Void> handle) {
    final rawHandle = handle.address;
    if ((rawHandle & 0x1) == 0) {
      return _RemoteDataTrackManagerDelegateImpl._internal(handle);
    }
    return _handleMap.remove(rawHandle);
  }

  static Pointer<Void> lower(RemoteDataTrackManagerDelegate value) {
    if (value is _RemoteDataTrackManagerDelegateImpl) {
      return value.uniffiClonePointer();
    }
    _ensureVTableInitialized();
    final handle = _handleMap.insert(value);
    return Pointer<Void>.fromAddress(handle);
  }

  static void _ensureVTableInitialized() {
    if (!_vtableInitialized) {
      initRemoteDataTrackManagerDelegateVTable();
      _vtableInitialized = true;
    }
  }

  static LiftRetVal<RemoteDataTrackManagerDelegate> read(Uint8List buf) {
    final handle = buf.buffer.asByteData(buf.offsetInBytes).getInt64(0);
    final pointer = Pointer<Void>.fromAddress(handle);
    return LiftRetVal(lift(pointer), 8);
  }

  static int write(RemoteDataTrackManagerDelegate value, Uint8List buf) {
    final handle = lower(value);
    buf.buffer.asByteData(buf.offsetInBytes).setInt64(0, handle.address);
    return 8;
  }

  static int allocationSize(RemoteDataTrackManagerDelegate value) {
    return 8;
  }
}

typedef UniffiCallbackInterfaceRemoteDataTrackManagerDelegateMethod0 =
    Void Function(Uint64, RustBuffer, Pointer<Void>, Pointer<RustCallStatus>);
typedef UniffiCallbackInterfaceRemoteDataTrackManagerDelegateMethod0Dart =
    void Function(int, RustBuffer, Pointer<Void>, Pointer<RustCallStatus>);
typedef UniffiCallbackInterfaceRemoteDataTrackManagerDelegateMethod1 =
    Void Function(
      Uint64,
      Pointer<Void>,
      Pointer<Void>,
      Pointer<RustCallStatus>,
    );
typedef UniffiCallbackInterfaceRemoteDataTrackManagerDelegateMethod1Dart =
    void Function(int, Pointer<Void>, Pointer<Void>, Pointer<RustCallStatus>);
typedef UniffiCallbackInterfaceRemoteDataTrackManagerDelegateMethod2 =
    Void Function(Uint64, RustBuffer, Pointer<Void>, Pointer<RustCallStatus>);
typedef UniffiCallbackInterfaceRemoteDataTrackManagerDelegateMethod2Dart =
    void Function(int, RustBuffer, Pointer<Void>, Pointer<RustCallStatus>);
typedef UniffiCallbackInterfaceRemoteDataTrackManagerDelegateFree =
    Void Function(Uint64);
typedef UniffiCallbackInterfaceRemoteDataTrackManagerDelegateFreeDart =
    void Function(int);
typedef UniffiCallbackInterfaceRemoteDataTrackManagerDelegateClone =
    Uint64 Function(Uint64);
typedef UniffiCallbackInterfaceRemoteDataTrackManagerDelegateCloneDart =
    int Function(int);

final class _RemoteDataTrackManagerDelegateImpl
    implements RemoteDataTrackManagerDelegate {
  _RemoteDataTrackManagerDelegateImpl._internal(this._ptr) {
    _RemoteDataTrackManagerDelegateImplFinalizer.attach(
      this,
      _ptr,
      detach: this,
    );
  }
  static final Finalizer<Pointer<Void>>
  _RemoteDataTrackManagerDelegateImplFinalizer = Finalizer<Pointer<Void>>((
    ptr,
  ) {
    rustCall(
      (status) => uniffi_livekit_ffi_fn_free_remotedatatrackmanagerdelegate(
        ptr,
        status,
      ),
    );
  });
  final Pointer<Void> _ptr;
  bool _uniffiDisposed = false;
  Pointer<Void> uniffiClonePointer() {
    if (_uniffiDisposed) {
      throw StateError("Cannot use a disposed RemoteDataTrackManagerDelegate");
    }
    return rustCall(
      (status) => uniffi_livekit_ffi_fn_clone_remotedatatrackmanagerdelegate(
        _ptr,
        status,
      ),
    );
  }

  void dispose() {
    if (_uniffiDisposed) {
      return;
    }
    final status = calloc<RustCallStatus>();
    _uniffiDisposed = true;
    _RemoteDataTrackManagerDelegateImplFinalizer.detach(this);
    try {
      uniffi_livekit_ffi_fn_free_remotedatatrackmanagerdelegate(_ptr, status);
      checkCallStatus(NullRustCallStatusErrorHandler(), status);
    } finally {
      calloc.free(status);
    }
  }

  @override
  void onSignalRequest(Uint8List request) {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_remotedatatrackmanagerdelegate_on_signal_request(
        uniffiClonePointer(),
        FfiConverterUint8List.lower(request),
        status,
      );
    }, null);
  }

  @override
  void onTrackPublished(RemoteDataTrack track) {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_remotedatatrackmanagerdelegate_on_track_published(
        uniffiClonePointer(),
        FfiConverterRemoteDataTrack.lower(track),
        status,
      );
    }, null);
  }

  @override
  void onTrackUnpublished(DataTrackSid sid) {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_remotedatatrackmanagerdelegate_on_track_unpublished(
        uniffiClonePointer(),
        FfiConverterDataTrackSid.lower(sid),
        status,
      );
    }, null);
  }
}

final class UniffiVTableCallbackInterfaceRemoteDataTrackManagerDelegate
    extends Struct {
  external Pointer<
    NativeFunction<UniffiCallbackInterfaceRemoteDataTrackManagerDelegateFree>
  >
  uniffiFree;
  external Pointer<
    NativeFunction<UniffiCallbackInterfaceRemoteDataTrackManagerDelegateClone>
  >
  uniffiClone;
  external Pointer<
    NativeFunction<UniffiCallbackInterfaceRemoteDataTrackManagerDelegateMethod0>
  >
  onSignalRequest;
  external Pointer<
    NativeFunction<UniffiCallbackInterfaceRemoteDataTrackManagerDelegateMethod1>
  >
  onTrackPublished;
  external Pointer<
    NativeFunction<UniffiCallbackInterfaceRemoteDataTrackManagerDelegateMethod2>
  >
  onTrackUnpublished;
}

void remoteDataTrackManagerDelegateOnSignalRequest(
  int uniffiHandle,
  RustBuffer request,
  Pointer<Void> outReturn,
  Pointer<RustCallStatus> callStatus,
) {
  final status = callStatus.ref;
  try {
    final obj = FfiConverterCallbackInterfaceRemoteDataTrackManagerDelegate
        ._handleMap
        .get(uniffiHandle);
    final arg0 = FfiConverterUint8List.lift(request);
    obj.onSignalRequest(arg0);
    status.code = CALL_SUCCESS;
  } catch (e) {
    status.code = CALL_UNEXPECTED_ERROR;
    try {
      status.errorBuf = FfiConverterString.lower(e.toString());
    } catch (_) {
      status.code = CALL_UNEXPECTED_ERROR;
      try {
        status.errorBuf = FfiConverterString.lower(
          "uniffi: callback error could not be encoded",
        );
      } catch (_) {
        status.errorBuf = Struct.create<RustBuffer>();
      }
    }
  } finally {
    uniffiFreeRustBuffer(request);
  }
}

final Pointer<
  NativeFunction<UniffiCallbackInterfaceRemoteDataTrackManagerDelegateMethod0>
>
remoteDataTrackManagerDelegateOnSignalRequestPointer =
    Pointer.fromFunction<
      UniffiCallbackInterfaceRemoteDataTrackManagerDelegateMethod0
    >(remoteDataTrackManagerDelegateOnSignalRequest);
void remoteDataTrackManagerDelegateOnTrackPublished(
  int uniffiHandle,
  Pointer<Void> track,
  Pointer<Void> outReturn,
  Pointer<RustCallStatus> callStatus,
) {
  final status = callStatus.ref;
  try {
    final obj = FfiConverterCallbackInterfaceRemoteDataTrackManagerDelegate
        ._handleMap
        .get(uniffiHandle);
    final arg0 = FfiConverterRemoteDataTrack.lift(track);
    obj.onTrackPublished(arg0);
    status.code = CALL_SUCCESS;
  } catch (e) {
    status.code = CALL_UNEXPECTED_ERROR;
    try {
      status.errorBuf = FfiConverterString.lower(e.toString());
    } catch (_) {
      status.code = CALL_UNEXPECTED_ERROR;
      try {
        status.errorBuf = FfiConverterString.lower(
          "uniffi: callback error could not be encoded",
        );
      } catch (_) {
        status.errorBuf = Struct.create<RustBuffer>();
      }
    }
  } finally {}
}

final Pointer<
  NativeFunction<UniffiCallbackInterfaceRemoteDataTrackManagerDelegateMethod1>
>
remoteDataTrackManagerDelegateOnTrackPublishedPointer =
    Pointer.fromFunction<
      UniffiCallbackInterfaceRemoteDataTrackManagerDelegateMethod1
    >(remoteDataTrackManagerDelegateOnTrackPublished);
void remoteDataTrackManagerDelegateOnTrackUnpublished(
  int uniffiHandle,
  RustBuffer sid,
  Pointer<Void> outReturn,
  Pointer<RustCallStatus> callStatus,
) {
  final status = callStatus.ref;
  try {
    final obj = FfiConverterCallbackInterfaceRemoteDataTrackManagerDelegate
        ._handleMap
        .get(uniffiHandle);
    final arg0 = FfiConverterDataTrackSid.lift(sid);
    obj.onTrackUnpublished(arg0);
    status.code = CALL_SUCCESS;
  } catch (e) {
    status.code = CALL_UNEXPECTED_ERROR;
    try {
      status.errorBuf = FfiConverterString.lower(e.toString());
    } catch (_) {
      status.code = CALL_UNEXPECTED_ERROR;
      try {
        status.errorBuf = FfiConverterString.lower(
          "uniffi: callback error could not be encoded",
        );
      } catch (_) {
        status.errorBuf = Struct.create<RustBuffer>();
      }
    }
  } finally {
    uniffiFreeRustBuffer(sid);
  }
}

final Pointer<
  NativeFunction<UniffiCallbackInterfaceRemoteDataTrackManagerDelegateMethod2>
>
remoteDataTrackManagerDelegateOnTrackUnpublishedPointer =
    Pointer.fromFunction<
      UniffiCallbackInterfaceRemoteDataTrackManagerDelegateMethod2
    >(remoteDataTrackManagerDelegateOnTrackUnpublished);
void remoteDataTrackManagerDelegateFreeCallback(int handle) {
  try {
    FfiConverterCallbackInterfaceRemoteDataTrackManagerDelegate._handleMap
        .remove(handle);
  } catch (e) {}
}

final Pointer<
  NativeFunction<UniffiCallbackInterfaceRemoteDataTrackManagerDelegateFree>
>
remoteDataTrackManagerDelegateFreePointer =
    Pointer.fromFunction<
      UniffiCallbackInterfaceRemoteDataTrackManagerDelegateFree
    >(remoteDataTrackManagerDelegateFreeCallback);
int remoteDataTrackManagerDelegateCloneCallback(int handle) {
  try {
    final obj = FfiConverterCallbackInterfaceRemoteDataTrackManagerDelegate
        ._handleMap
        .get(handle);
    final newHandle =
        FfiConverterCallbackInterfaceRemoteDataTrackManagerDelegate._handleMap
            .insert(obj);
    return newHandle;
  } catch (e) {
    return 0;
  }
}

final Pointer<
  NativeFunction<UniffiCallbackInterfaceRemoteDataTrackManagerDelegateClone>
>
remoteDataTrackManagerDelegateClonePointer =
    Pointer.fromFunction<
      UniffiCallbackInterfaceRemoteDataTrackManagerDelegateClone
    >(remoteDataTrackManagerDelegateCloneCallback, 0);
late final Pointer<UniffiVTableCallbackInterfaceRemoteDataTrackManagerDelegate>
remoteDataTrackManagerDelegateVTable;
void initRemoteDataTrackManagerDelegateVTable() {
  if (FfiConverterCallbackInterfaceRemoteDataTrackManagerDelegate
      ._vtableInitialized) {
    return;
  }
  remoteDataTrackManagerDelegateVTable =
      calloc<UniffiVTableCallbackInterfaceRemoteDataTrackManagerDelegate>();
  remoteDataTrackManagerDelegateVTable.ref.uniffiFree =
      remoteDataTrackManagerDelegateFreePointer;
  remoteDataTrackManagerDelegateVTable.ref.uniffiClone =
      remoteDataTrackManagerDelegateClonePointer;
  remoteDataTrackManagerDelegateVTable.ref.onSignalRequest =
      remoteDataTrackManagerDelegateOnSignalRequestPointer;
  remoteDataTrackManagerDelegateVTable.ref.onTrackPublished =
      remoteDataTrackManagerDelegateOnTrackPublishedPointer;
  remoteDataTrackManagerDelegateVTable.ref.onTrackUnpublished =
      remoteDataTrackManagerDelegateOnTrackUnpublishedPointer;
  rustCall((status) {
    uniffi_livekit_ffi_fn_init_callback_vtable_remotedatatrackmanagerdelegate(
      remoteDataTrackManagerDelegateVTable,
    );
    checkCallStatus(NullRustCallStatusErrorHandler(), status);
  });
  FfiConverterCallbackInterfaceRemoteDataTrackManagerDelegate
          ._vtableInitialized =
      true;
}

abstract class SignalEventQueueInterface {
  Future<SignalEvent?> nextEvent();
}

final _SignalEventQueueFinalizer = Finalizer<Pointer<Void>>((ptr) {
  rustCall(
    (status) => uniffi_livekit_ffi_fn_free_signaleventqueue(ptr, status),
  );
});

class SignalEventQueue implements SignalEventQueueInterface {
  late final Pointer<Void> _ptr;
  bool _uniffiDisposed = false;
  SignalEventQueue._(this._ptr) {
    _SignalEventQueueFinalizer.attach(this, _ptr, detach: this);
  }
  factory SignalEventQueue.lift(Pointer<Void> ptr) {
    return SignalEventQueue._(ptr);
  }
  Pointer<Void> uniffiClonePointer() {
    if (_uniffiDisposed) {
      throw StateError("Cannot use a disposed SignalEventQueue");
    }
    return rustCall(
      (status) => uniffi_livekit_ffi_fn_clone_signaleventqueue(_ptr, status),
    );
  }

  void dispose() {
    if (_uniffiDisposed) {
      return;
    }
    final status = calloc<RustCallStatus>();
    _uniffiDisposed = true;
    _SignalEventQueueFinalizer.detach(this);
    try {
      uniffi_livekit_ffi_fn_free_signaleventqueue(_ptr, status);
      checkCallStatus(NullRustCallStatusErrorHandler(), status);
    } finally {
      calloc.free(status);
    }
  }

  Future<SignalEvent?> nextEvent() {
    return uniffiRustCallAsync(
      () => uniffi_livekit_ffi_fn_method_signaleventqueue_next_event(
        uniffiClonePointer(),
      ),
      ffi_livekit_ffi_rust_future_poll_rust_buffer,
      ffi_livekit_ffi_rust_future_complete_rust_buffer,
      ffi_livekit_ffi_rust_future_free_rust_buffer,
      FfiConverterOptionalSignalEvent.lift,
      null,
    );
  }
}

class FfiConverterSignalEventQueue {
  static SignalEventQueue lift(Pointer<Void> ptr) {
    return SignalEventQueue.lift(ptr);
  }

  static Pointer<Void> lower(SignalEventQueue value) {
    return value.uniffiClonePointer();
  }

  static int allocationSize(SignalEventQueue value) {
    return 8;
  }

  static LiftRetVal<SignalEventQueue> read(Uint8List buf) {
    final handle = buf.buffer.asByteData(buf.offsetInBytes).getInt64(0);
    final pointer = Pointer<Void>.fromAddress(handle);
    return LiftRetVal(SignalEventQueue.lift(pointer), 8);
  }

  static int write(SignalEventQueue value, Uint8List buf) {
    final handle = lower(value);
    buf.buffer.asByteData(buf.offsetInBytes).setInt64(0, handle.address);
    return 8;
  }
}

abstract class SignalSessionInterface {
  Future<void> close();
  Future<bool> isConnected();
  bool isSinglePcModeActive();
  int nextRequestId();
  Future<Bytes> restart({required ReconnectReason reason});
  Future<void> send({required Uint8List request});
  Future<void> setReconnected();
  String token();
}

final _SignalSessionFinalizer = Finalizer<Pointer<Void>>((ptr) {
  rustCall((status) => uniffi_livekit_ffi_fn_free_signalsession(ptr, status));
});

class SignalSession implements SignalSessionInterface {
  late final Pointer<Void> _ptr;
  bool _uniffiDisposed = false;
  SignalSession._(this._ptr) {
    _SignalSessionFinalizer.attach(this, _ptr, detach: this);
  }
  factory SignalSession.lift(Pointer<Void> ptr) {
    return SignalSession._(ptr);
  }
  Pointer<Void> uniffiClonePointer() {
    if (_uniffiDisposed) {
      throw StateError("Cannot use a disposed SignalSession");
    }
    return rustCall(
      (status) => uniffi_livekit_ffi_fn_clone_signalsession(_ptr, status),
    );
  }

  void dispose() {
    if (_uniffiDisposed) {
      return;
    }
    final status = calloc<RustCallStatus>();
    _uniffiDisposed = true;
    _SignalSessionFinalizer.detach(this);
    try {
      uniffi_livekit_ffi_fn_free_signalsession(_ptr, status);
      checkCallStatus(NullRustCallStatusErrorHandler(), status);
    } finally {
      calloc.free(status);
    }
  }

  Future<void> close() {
    return uniffiRustCallAsync(
      () => uniffi_livekit_ffi_fn_method_signalsession_close(
        uniffiClonePointer(),
      ),
      ffi_livekit_ffi_rust_future_poll_void,
      ffi_livekit_ffi_rust_future_complete_void,
      ffi_livekit_ffi_rust_future_free_void,
      (_) {},
      null,
    );
  }

  Future<bool> isConnected() {
    return uniffiRustCallAsync(
      () => uniffi_livekit_ffi_fn_method_signalsession_is_connected(
        uniffiClonePointer(),
      ),
      ffi_livekit_ffi_rust_future_poll_i8,
      ffi_livekit_ffi_rust_future_complete_i8,
      ffi_livekit_ffi_rust_future_free_i8,
      FfiConverterBool.lift,
      null,
    );
  }

  bool isSinglePcModeActive() {
    return rustCallWithLifter(
      (status) =>
          uniffi_livekit_ffi_fn_method_signalsession_is_single_pc_mode_active(
            uniffiClonePointer(),
            status,
          ),
      FfiConverterBool.lift,
      null,
    );
  }

  int nextRequestId() {
    return rustCallWithLifter(
      (status) => uniffi_livekit_ffi_fn_method_signalsession_next_request_id(
        uniffiClonePointer(),
        status,
      ),
      FfiConverterUInt32.lift,
      null,
    );
  }

  Future<Bytes> restart({required ReconnectReason reason}) {
    return uniffiRustCallAsync(
      () => uniffi_livekit_ffi_fn_method_signalsession_restart(
        uniffiClonePointer(),
        FfiConverterReconnectReason.lower(reason),
      ),
      ffi_livekit_ffi_rust_future_poll_rust_buffer,
      ffi_livekit_ffi_rust_future_complete_rust_buffer,
      ffi_livekit_ffi_rust_future_free_rust_buffer,
      FfiConverterBytes.lift,
      signalExceptionErrorHandler,
    );
  }

  Future<void> send({required Uint8List request}) {
    return uniffiRustCallAsync(
      () => uniffi_livekit_ffi_fn_method_signalsession_send(
        uniffiClonePointer(),
        FfiConverterUint8List.lower(request),
      ),
      ffi_livekit_ffi_rust_future_poll_void,
      ffi_livekit_ffi_rust_future_complete_void,
      ffi_livekit_ffi_rust_future_free_void,
      (_) {},
      signalRequestExceptionErrorHandler,
    );
  }

  Future<void> setReconnected() {
    return uniffiRustCallAsync(
      () => uniffi_livekit_ffi_fn_method_signalsession_set_reconnected(
        uniffiClonePointer(),
      ),
      ffi_livekit_ffi_rust_future_poll_void,
      ffi_livekit_ffi_rust_future_complete_void,
      ffi_livekit_ffi_rust_future_free_void,
      (_) {},
      null,
    );
  }

  String token() {
    return rustCallWithLifter(
      (status) => uniffi_livekit_ffi_fn_method_signalsession_token(
        uniffiClonePointer(),
        status,
      ),
      FfiConverterString.lift,
      null,
    );
  }
}

class FfiConverterSignalSession {
  static SignalSession lift(Pointer<Void> ptr) {
    return SignalSession.lift(ptr);
  }

  static Pointer<Void> lower(SignalSession value) {
    return value.uniffiClonePointer();
  }

  static int allocationSize(SignalSession value) {
    return 8;
  }

  static LiftRetVal<SignalSession> read(Uint8List buf) {
    final handle = buf.buffer.asByteData(buf.offsetInBytes).getInt64(0);
    final pointer = Pointer<Void>.fromAddress(handle);
    return LiftRetVal(SignalSession.lift(pointer), 8);
  }

  static int write(SignalSession value, Uint8List buf) {
    final handle = lower(value);
    buf.buffer.asByteData(buf.offsetInBytes).setInt64(0, handle.address);
    return 8;
  }
}

abstract class TelemetryExportQueueInterface {
  void complete({required int id, required ExportResponse response});
  void fail({required int id, required ExportException error});
  void finish();
  Future<PendingExport?> next();
  PendingExport? tryNext();
}

final _TelemetryExportQueueFinalizer = Finalizer<Pointer<Void>>((ptr) {
  rustCall(
    (status) => uniffi_livekit_ffi_fn_free_telemetryexportqueue(ptr, status),
  );
});

class TelemetryExportQueue implements TelemetryExportQueueInterface {
  late final Pointer<Void> _ptr;
  bool _uniffiDisposed = false;
  TelemetryExportQueue._(this._ptr) {
    _TelemetryExportQueueFinalizer.attach(this, _ptr, detach: this);
  }
  factory TelemetryExportQueue.lift(Pointer<Void> ptr) {
    return TelemetryExportQueue._(ptr);
  }
  Pointer<Void> uniffiClonePointer() {
    if (_uniffiDisposed) {
      throw StateError("Cannot use a disposed TelemetryExportQueue");
    }
    return rustCall(
      (status) =>
          uniffi_livekit_ffi_fn_clone_telemetryexportqueue(_ptr, status),
    );
  }

  void dispose() {
    if (_uniffiDisposed) {
      return;
    }
    final status = calloc<RustCallStatus>();
    _uniffiDisposed = true;
    _TelemetryExportQueueFinalizer.detach(this);
    try {
      uniffi_livekit_ffi_fn_free_telemetryexportqueue(_ptr, status);
      checkCallStatus(NullRustCallStatusErrorHandler(), status);
    } finally {
      calloc.free(status);
    }
  }

  void complete({required int id, required ExportResponse response}) {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_telemetryexportqueue_complete(
        uniffiClonePointer(),
        FfiConverterUInt64.lower(id),
        FfiConverterExportResponse.lower(response),
        status,
      );
    }, null);
  }

  void fail({required int id, required ExportException error}) {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_telemetryexportqueue_fail(
        uniffiClonePointer(),
        FfiConverterUInt64.lower(id),
        FfiConverterExportException.lower(error),
        status,
      );
    }, null);
  }

  void finish() {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_telemetryexportqueue_finish(
        uniffiClonePointer(),
        status,
      );
    }, null);
  }

  Future<PendingExport?> next() {
    return uniffiRustCallAsync(
      () => uniffi_livekit_ffi_fn_method_telemetryexportqueue_next(
        uniffiClonePointer(),
      ),
      ffi_livekit_ffi_rust_future_poll_rust_buffer,
      ffi_livekit_ffi_rust_future_complete_rust_buffer,
      ffi_livekit_ffi_rust_future_free_rust_buffer,
      FfiConverterOptionalPendingExport.lift,
      null,
    );
  }

  PendingExport? tryNext() {
    return rustCallWithLifter(
      (status) => uniffi_livekit_ffi_fn_method_telemetryexportqueue_try_next(
        uniffiClonePointer(),
        status,
      ),
      FfiConverterOptionalPendingExport.lift,
      null,
    );
  }
}

class FfiConverterTelemetryExportQueue {
  static TelemetryExportQueue lift(Pointer<Void> ptr) {
    return TelemetryExportQueue.lift(ptr);
  }

  static Pointer<Void> lower(TelemetryExportQueue value) {
    return value.uniffiClonePointer();
  }

  static int allocationSize(TelemetryExportQueue value) {
    return 8;
  }

  static LiftRetVal<TelemetryExportQueue> read(Uint8List buf) {
    final handle = buf.buffer.asByteData(buf.offsetInBytes).getInt64(0);
    final pointer = Pointer<Void>.fromAddress(handle);
    return LiftRetVal(TelemetryExportQueue.lift(pointer), 8);
  }

  static int write(TelemetryExportQueue value, Uint8List buf) {
    final handle = lower(value);
    buf.buffer.asByteData(buf.offsetInBytes).setInt64(0, handle.address);
    return 8;
  }
}

abstract class TelemetryScopeInterface {
  void disconnected({required DisconnectReason reason});
  void emit({required TelemetryEvent event});
  void emitCustom({
    required String name,
    required Map<String, String> attributes,
  });
  void emitCustomTyped({
    required String name,
    required Map<String, AttributeValue> attributes,
  });
  void log({required LogRecord record});
  void recordPeerStats({
    required List<RtcStat> report,
    required Map<String, String> tracks,
    required int? timestampNs,
  });
  void recordStatsReport({
    required String trackId,
    required TrackKind kind,
    required StreamDirection direction,
    required List<RtcStat> report,
    required int? timestampNs,
  });
  void setAttribute({required String key, required String? value});
  void setAttributeTyped({required String key, required AttributeValue? value});
  void setRoom({required RoomIdentity room});
  void setServer({required String url, required String token});
  TelemetrySpan start({required SpanName name, required TelemetrySpan? parent});
  int statsPollIntervalMs();
  void subscribeFailed({required String sid, required String errorType});
  void subscribeStarted({required SpanTrack track});
  void subscribed({required SpanTrack track});
  String traceId();
  void trackEnded({required String sid});
}

final _TelemetryScopeFinalizer = Finalizer<Pointer<Void>>((ptr) {
  rustCall((status) => uniffi_livekit_ffi_fn_free_telemetryscope(ptr, status));
});

class TelemetryScope implements TelemetryScopeInterface {
  late final Pointer<Void> _ptr;
  bool _uniffiDisposed = false;
  TelemetryScope._(this._ptr) {
    _TelemetryScopeFinalizer.attach(this, _ptr, detach: this);
  }
  factory TelemetryScope.lift(Pointer<Void> ptr) {
    return TelemetryScope._(ptr);
  }
  Pointer<Void> uniffiClonePointer() {
    if (_uniffiDisposed) {
      throw StateError("Cannot use a disposed TelemetryScope");
    }
    return rustCall(
      (status) => uniffi_livekit_ffi_fn_clone_telemetryscope(_ptr, status),
    );
  }

  void dispose() {
    if (_uniffiDisposed) {
      return;
    }
    final status = calloc<RustCallStatus>();
    _uniffiDisposed = true;
    _TelemetryScopeFinalizer.detach(this);
    try {
      uniffi_livekit_ffi_fn_free_telemetryscope(_ptr, status);
      checkCallStatus(NullRustCallStatusErrorHandler(), status);
    } finally {
      calloc.free(status);
    }
  }

  void disconnected({required DisconnectReason reason}) {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_telemetryscope_disconnected(
        uniffiClonePointer(),
        FfiConverterDisconnectReason.lower(reason),
        status,
      );
    }, null);
  }

  void emit({required TelemetryEvent event}) {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_telemetryscope_emit(
        uniffiClonePointer(),
        FfiConverterTelemetryEvent.lower(event),
        status,
      );
    }, null);
  }

  void emitCustom({
    required String name,
    required Map<String, String> attributes,
  }) {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_telemetryscope_emit_custom(
        uniffiClonePointer(),
        FfiConverterString.lower(name),
        FfiConverterMapStringToString.lower(attributes),
        status,
      );
    }, null);
  }

  void emitCustomTyped({
    required String name,
    required Map<String, AttributeValue> attributes,
  }) {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_telemetryscope_emit_custom_typed(
        uniffiClonePointer(),
        FfiConverterString.lower(name),
        FfiConverterMapStringToAttributeValue.lower(attributes),
        status,
      );
    }, null);
  }

  void log({required LogRecord record}) {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_telemetryscope_log(
        uniffiClonePointer(),
        FfiConverterLogRecord.lower(record),
        status,
      );
    }, null);
  }

  void recordPeerStats({
    required List<RtcStat> report,
    required Map<String, String> tracks,
    required int? timestampNs,
  }) {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_telemetryscope_record_peer_stats(
        uniffiClonePointer(),
        FfiConverterSequenceRtcStat.lower(report),
        FfiConverterMapStringToString.lower(tracks),
        FfiConverterOptionalUInt64.lower(timestampNs),
        status,
      );
    }, null);
  }

  void recordStatsReport({
    required String trackId,
    required TrackKind kind,
    required StreamDirection direction,
    required List<RtcStat> report,
    required int? timestampNs,
  }) {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_telemetryscope_record_stats_report(
        uniffiClonePointer(),
        FfiConverterString.lower(trackId),
        FfiConverterTrackKind.lower(kind),
        FfiConverterStreamDirection.lower(direction),
        FfiConverterSequenceRtcStat.lower(report),
        FfiConverterOptionalUInt64.lower(timestampNs),
        status,
      );
    }, null);
  }

  void setAttribute({required String key, required String? value}) {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_telemetryscope_set_attribute(
        uniffiClonePointer(),
        FfiConverterString.lower(key),
        FfiConverterOptionalString.lower(value),
        status,
      );
    }, null);
  }

  void setAttributeTyped({
    required String key,
    required AttributeValue? value,
  }) {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_telemetryscope_set_attribute_typed(
        uniffiClonePointer(),
        FfiConverterString.lower(key),
        FfiConverterOptionalAttributeValue.lower(value),
        status,
      );
    }, null);
  }

  void setRoom({required RoomIdentity room}) {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_telemetryscope_set_room(
        uniffiClonePointer(),
        FfiConverterRoomIdentity.lower(room),
        status,
      );
    }, null);
  }

  void setServer({required String url, required String token}) {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_telemetryscope_set_server(
        uniffiClonePointer(),
        FfiConverterString.lower(url),
        FfiConverterString.lower(token),
        status,
      );
    }, null);
  }

  TelemetrySpan start({
    required SpanName name,
    required TelemetrySpan? parent,
  }) {
    return rustCallWithLifter(
      (status) => uniffi_livekit_ffi_fn_method_telemetryscope_start(
        uniffiClonePointer(),
        FfiConverterSpanName.lower(name),
        FfiConverterOptionalTelemetrySpan.lower(parent),
        status,
      ),
      FfiConverterTelemetrySpan.lift,
      null,
    );
  }

  int statsPollIntervalMs() {
    return rustCallWithLifter(
      (status) =>
          uniffi_livekit_ffi_fn_method_telemetryscope_stats_poll_interval_ms(
            uniffiClonePointer(),
            status,
          ),
      FfiConverterUInt64.lift,
      null,
    );
  }

  void subscribeFailed({required String sid, required String errorType}) {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_telemetryscope_subscribe_failed(
        uniffiClonePointer(),
        FfiConverterString.lower(sid),
        FfiConverterString.lower(errorType),
        status,
      );
    }, null);
  }

  void subscribeStarted({required SpanTrack track}) {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_telemetryscope_subscribe_started(
        uniffiClonePointer(),
        FfiConverterSpanTrack.lower(track),
        status,
      );
    }, null);
  }

  void subscribed({required SpanTrack track}) {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_telemetryscope_subscribed(
        uniffiClonePointer(),
        FfiConverterSpanTrack.lower(track),
        status,
      );
    }, null);
  }

  String traceId() {
    return rustCallWithLifter(
      (status) => uniffi_livekit_ffi_fn_method_telemetryscope_trace_id(
        uniffiClonePointer(),
        status,
      ),
      FfiConverterString.lift,
      null,
    );
  }

  void trackEnded({required String sid}) {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_telemetryscope_track_ended(
        uniffiClonePointer(),
        FfiConverterString.lower(sid),
        status,
      );
    }, null);
  }
}

class FfiConverterTelemetryScope {
  static TelemetryScope lift(Pointer<Void> ptr) {
    return TelemetryScope.lift(ptr);
  }

  static Pointer<Void> lower(TelemetryScope value) {
    return value.uniffiClonePointer();
  }

  static int allocationSize(TelemetryScope value) {
    return 8;
  }

  static LiftRetVal<TelemetryScope> read(Uint8List buf) {
    final handle = buf.buffer.asByteData(buf.offsetInBytes).getInt64(0);
    final pointer = Pointer<Void>.fromAddress(handle);
    return LiftRetVal(TelemetryScope.lift(pointer), 8);
  }

  static int write(TelemetryScope value, Uint8List buf) {
    final handle = lower(value);
    buf.buffer.asByteData(buf.offsetInBytes).setInt64(0, handle.address);
    return 8;
  }
}

abstract class TelemetrySpanInterface {
  void cancel();
  TraceContext? context();
  String describe();
  void end({required SpanOutcome outcome, required String? error});
  void fail({required String error});
  bool isEnded();
  void setAttribute({required String key, required AttributeValue value});
  void setTrack({required SpanTrack track});
  void step({required SpanStep step});
  double totalSecs();
}

final _TelemetrySpanFinalizer = Finalizer<Pointer<Void>>((ptr) {
  rustCall((status) => uniffi_livekit_ffi_fn_free_telemetryspan(ptr, status));
});

class TelemetrySpan implements TelemetrySpanInterface {
  late final Pointer<Void> _ptr;
  bool _uniffiDisposed = false;
  TelemetrySpan._(this._ptr) {
    _TelemetrySpanFinalizer.attach(this, _ptr, detach: this);
  }
  factory TelemetrySpan.lift(Pointer<Void> ptr) {
    return TelemetrySpan._(ptr);
  }
  Pointer<Void> uniffiClonePointer() {
    if (_uniffiDisposed) {
      throw StateError("Cannot use a disposed TelemetrySpan");
    }
    return rustCall(
      (status) => uniffi_livekit_ffi_fn_clone_telemetryspan(_ptr, status),
    );
  }

  void dispose() {
    if (_uniffiDisposed) {
      return;
    }
    final status = calloc<RustCallStatus>();
    _uniffiDisposed = true;
    _TelemetrySpanFinalizer.detach(this);
    try {
      uniffi_livekit_ffi_fn_free_telemetryspan(_ptr, status);
      checkCallStatus(NullRustCallStatusErrorHandler(), status);
    } finally {
      calloc.free(status);
    }
  }

  void cancel() {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_telemetryspan_cancel(
        uniffiClonePointer(),
        status,
      );
    }, null);
  }

  TraceContext? context() {
    return rustCallWithLifter(
      (status) => uniffi_livekit_ffi_fn_method_telemetryspan_context(
        uniffiClonePointer(),
        status,
      ),
      FfiConverterOptionalTraceContext.lift,
      null,
    );
  }

  String describe() {
    return rustCallWithLifter(
      (status) => uniffi_livekit_ffi_fn_method_telemetryspan_describe(
        uniffiClonePointer(),
        status,
      ),
      FfiConverterString.lift,
      null,
    );
  }

  void end({required SpanOutcome outcome, required String? error}) {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_telemetryspan_end(
        uniffiClonePointer(),
        FfiConverterSpanOutcome.lower(outcome),
        FfiConverterOptionalString.lower(error),
        status,
      );
    }, null);
  }

  void fail({required String error}) {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_telemetryspan_fail(
        uniffiClonePointer(),
        FfiConverterString.lower(error),
        status,
      );
    }, null);
  }

  bool isEnded() {
    return rustCallWithLifter(
      (status) => uniffi_livekit_ffi_fn_method_telemetryspan_is_ended(
        uniffiClonePointer(),
        status,
      ),
      FfiConverterBool.lift,
      null,
    );
  }

  void setAttribute({required String key, required AttributeValue value}) {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_telemetryspan_set_attribute(
        uniffiClonePointer(),
        FfiConverterString.lower(key),
        FfiConverterAttributeValue.lower(value),
        status,
      );
    }, null);
  }

  void setTrack({required SpanTrack track}) {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_telemetryspan_set_track(
        uniffiClonePointer(),
        FfiConverterSpanTrack.lower(track),
        status,
      );
    }, null);
  }

  void step({required SpanStep step}) {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_telemetryspan_step(
        uniffiClonePointer(),
        FfiConverterSpanStep.lower(step),
        status,
      );
    }, null);
  }

  double totalSecs() {
    return rustCallWithLifter(
      (status) => uniffi_livekit_ffi_fn_method_telemetryspan_total_secs(
        uniffiClonePointer(),
        status,
      ),
      FfiConverterDouble64.lift,
      null,
    );
  }
}

class FfiConverterTelemetrySpan {
  static TelemetrySpan lift(Pointer<Void> ptr) {
    return TelemetrySpan.lift(ptr);
  }

  static Pointer<Void> lower(TelemetrySpan value) {
    return value.uniffiClonePointer();
  }

  static int allocationSize(TelemetrySpan value) {
    return 8;
  }

  static LiftRetVal<TelemetrySpan> read(Uint8List buf) {
    final handle = buf.buffer.asByteData(buf.offsetInBytes).getInt64(0);
    final pointer = Pointer<Void>.fromAddress(handle);
    return LiftRetVal(TelemetrySpan.lift(pointer), 8);
  }

  static int write(TelemetrySpan value, Uint8List buf) {
    final handle = lower(value);
    buf.buffer.asByteData(buf.offsetInBytes).setInt64(0, handle.address);
    return 8;
  }
}

abstract class LocalDataTrackInterface {
  DataTrackInfo info();
  bool isPublished();
  void tryPush({required DataTrackFrame frame});
  void unpublish();
  Future<void> waitForUnpublish();
}

final _LocalDataTrackFinalizer = Finalizer<Pointer<Void>>((ptr) {
  rustCall((status) => uniffi_livekit_ffi_fn_free_localdatatrack(ptr, status));
});

class LocalDataTrack implements LocalDataTrackInterface {
  late final Pointer<Void> _ptr;
  bool _uniffiDisposed = false;
  LocalDataTrack._(this._ptr) {
    _LocalDataTrackFinalizer.attach(this, _ptr, detach: this);
  }
  factory LocalDataTrack.lift(Pointer<Void> ptr) {
    return LocalDataTrack._(ptr);
  }
  Pointer<Void> uniffiClonePointer() {
    if (_uniffiDisposed) {
      throw StateError("Cannot use a disposed LocalDataTrack");
    }
    return rustCall(
      (status) => uniffi_livekit_ffi_fn_clone_localdatatrack(_ptr, status),
    );
  }

  void dispose() {
    if (_uniffiDisposed) {
      return;
    }
    final status = calloc<RustCallStatus>();
    _uniffiDisposed = true;
    _LocalDataTrackFinalizer.detach(this);
    try {
      uniffi_livekit_ffi_fn_free_localdatatrack(_ptr, status);
      checkCallStatus(NullRustCallStatusErrorHandler(), status);
    } finally {
      calloc.free(status);
    }
  }

  DataTrackInfo info() {
    return rustCallWithLifter(
      (status) => uniffi_livekit_ffi_fn_method_localdatatrack_info(
        uniffiClonePointer(),
        status,
      ),
      FfiConverterDataTrackInfo.lift,
      null,
    );
  }

  bool isPublished() {
    return rustCallWithLifter(
      (status) => uniffi_livekit_ffi_fn_method_localdatatrack_is_published(
        uniffiClonePointer(),
        status,
      ),
      FfiConverterBool.lift,
      null,
    );
  }

  void tryPush({required DataTrackFrame frame}) {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_localdatatrack_try_push(
        uniffiClonePointer(),
        FfiConverterDataTrackFrame.lower(frame),
        status,
      );
    }, pushFrameErrorReasonErrorHandler);
  }

  void unpublish() {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_localdatatrack_unpublish(
        uniffiClonePointer(),
        status,
      );
    }, null);
  }

  Future<void> waitForUnpublish() {
    return uniffiRustCallAsync(
      () => uniffi_livekit_ffi_fn_method_localdatatrack_wait_for_unpublish(
        uniffiClonePointer(),
      ),
      ffi_livekit_ffi_rust_future_poll_void,
      ffi_livekit_ffi_rust_future_complete_void,
      ffi_livekit_ffi_rust_future_free_void,
      (_) {},
      null,
    );
  }
}

class FfiConverterLocalDataTrack {
  static LocalDataTrack lift(Pointer<Void> ptr) {
    return LocalDataTrack.lift(ptr);
  }

  static Pointer<Void> lower(LocalDataTrack value) {
    return value.uniffiClonePointer();
  }

  static int allocationSize(LocalDataTrack value) {
    return 8;
  }

  static LiftRetVal<LocalDataTrack> read(Uint8List buf) {
    final handle = buf.buffer.asByteData(buf.offsetInBytes).getInt64(0);
    final pointer = Pointer<Void>.fromAddress(handle);
    return LiftRetVal(LocalDataTrack.lift(pointer), 8);
  }

  static int write(LocalDataTrack value, Uint8List buf) {
    final handle = lower(value);
    buf.buffer.asByteData(buf.offsetInBytes).setInt64(0, handle.address);
    return 8;
  }
}

abstract class DataTrackStreamInterface {
  void close();
  Future<DataTrackFrame?> next();
}

final _DataTrackStreamFinalizer = Finalizer<Pointer<Void>>((ptr) {
  rustCall((status) => uniffi_livekit_ffi_fn_free_datatrackstream(ptr, status));
});

class DataTrackStream implements DataTrackStreamInterface {
  late final Pointer<Void> _ptr;
  bool _uniffiDisposed = false;
  DataTrackStream._(this._ptr) {
    _DataTrackStreamFinalizer.attach(this, _ptr, detach: this);
  }
  factory DataTrackStream.lift(Pointer<Void> ptr) {
    return DataTrackStream._(ptr);
  }
  Pointer<Void> uniffiClonePointer() {
    if (_uniffiDisposed) {
      throw StateError("Cannot use a disposed DataTrackStream");
    }
    return rustCall(
      (status) => uniffi_livekit_ffi_fn_clone_datatrackstream(_ptr, status),
    );
  }

  void dispose() {
    if (_uniffiDisposed) {
      return;
    }
    final status = calloc<RustCallStatus>();
    _uniffiDisposed = true;
    _DataTrackStreamFinalizer.detach(this);
    try {
      uniffi_livekit_ffi_fn_free_datatrackstream(_ptr, status);
      checkCallStatus(NullRustCallStatusErrorHandler(), status);
    } finally {
      calloc.free(status);
    }
  }

  void close() {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_datatrackstream_close(
        uniffiClonePointer(),
        status,
      );
    }, null);
  }

  Future<DataTrackFrame?> next() {
    return uniffiRustCallAsync(
      () => uniffi_livekit_ffi_fn_method_datatrackstream_next(
        uniffiClonePointer(),
      ),
      ffi_livekit_ffi_rust_future_poll_rust_buffer,
      ffi_livekit_ffi_rust_future_complete_rust_buffer,
      ffi_livekit_ffi_rust_future_free_rust_buffer,
      FfiConverterOptionalDataTrackFrame.lift,
      null,
    );
  }
}

class FfiConverterDataTrackStream {
  static DataTrackStream lift(Pointer<Void> ptr) {
    return DataTrackStream.lift(ptr);
  }

  static Pointer<Void> lower(DataTrackStream value) {
    return value.uniffiClonePointer();
  }

  static int allocationSize(DataTrackStream value) {
    return 8;
  }

  static LiftRetVal<DataTrackStream> read(Uint8List buf) {
    final handle = buf.buffer.asByteData(buf.offsetInBytes).getInt64(0);
    final pointer = Pointer<Void>.fromAddress(handle);
    return LiftRetVal(DataTrackStream.lift(pointer), 8);
  }

  static int write(DataTrackStream value, Uint8List buf) {
    final handle = lower(value);
    buf.buffer.asByteData(buf.offsetInBytes).setInt64(0, handle.address);
    return 8;
  }
}

abstract class RemoteDataTrackInterface {
  DataTrackInfo info();
  bool isPublished();
  String publisherIdentity();
  void setPipelineOptions({required RemoteDataTrackPipelineOptions options});
  Future<DataTrackStream> subscribe();
  Future<DataTrackStream> subscribeWithOptions({
    required DataTrackSubscribeOptions options,
  });
  Future<void> waitForUnpublish();
}

final _RemoteDataTrackFinalizer = Finalizer<Pointer<Void>>((ptr) {
  rustCall((status) => uniffi_livekit_ffi_fn_free_remotedatatrack(ptr, status));
});

class RemoteDataTrack implements RemoteDataTrackInterface {
  late final Pointer<Void> _ptr;
  bool _uniffiDisposed = false;
  RemoteDataTrack._(this._ptr) {
    _RemoteDataTrackFinalizer.attach(this, _ptr, detach: this);
  }
  factory RemoteDataTrack.lift(Pointer<Void> ptr) {
    return RemoteDataTrack._(ptr);
  }
  Pointer<Void> uniffiClonePointer() {
    if (_uniffiDisposed) {
      throw StateError("Cannot use a disposed RemoteDataTrack");
    }
    return rustCall(
      (status) => uniffi_livekit_ffi_fn_clone_remotedatatrack(_ptr, status),
    );
  }

  void dispose() {
    if (_uniffiDisposed) {
      return;
    }
    final status = calloc<RustCallStatus>();
    _uniffiDisposed = true;
    _RemoteDataTrackFinalizer.detach(this);
    try {
      uniffi_livekit_ffi_fn_free_remotedatatrack(_ptr, status);
      checkCallStatus(NullRustCallStatusErrorHandler(), status);
    } finally {
      calloc.free(status);
    }
  }

  DataTrackInfo info() {
    return rustCallWithLifter(
      (status) => uniffi_livekit_ffi_fn_method_remotedatatrack_info(
        uniffiClonePointer(),
        status,
      ),
      FfiConverterDataTrackInfo.lift,
      null,
    );
  }

  bool isPublished() {
    return rustCallWithLifter(
      (status) => uniffi_livekit_ffi_fn_method_remotedatatrack_is_published(
        uniffiClonePointer(),
        status,
      ),
      FfiConverterBool.lift,
      null,
    );
  }

  String publisherIdentity() {
    return rustCallWithLifter(
      (status) =>
          uniffi_livekit_ffi_fn_method_remotedatatrack_publisher_identity(
            uniffiClonePointer(),
            status,
          ),
      FfiConverterString.lift,
      null,
    );
  }

  void setPipelineOptions({required RemoteDataTrackPipelineOptions options}) {
    return rustCall((status) {
      uniffi_livekit_ffi_fn_method_remotedatatrack_set_pipeline_options(
        uniffiClonePointer(),
        FfiConverterRemoteDataTrackPipelineOptions.lower(options),
        status,
      );
    }, null);
  }

  Future<DataTrackStream> subscribe() {
    return uniffiRustCallAsync(
      () => uniffi_livekit_ffi_fn_method_remotedatatrack_subscribe(
        uniffiClonePointer(),
      ),
      ffi_livekit_ffi_rust_future_poll_u64,
      ffi_livekit_ffi_rust_future_complete_u64,
      ffi_livekit_ffi_rust_future_free_u64,
      (ptr) => FfiConverterDataTrackStream.lift(Pointer<Void>.fromAddress(ptr)),
      dataTrackSubscribeExceptionErrorHandler,
    );
  }

  Future<DataTrackStream> subscribeWithOptions({
    required DataTrackSubscribeOptions options,
  }) {
    return uniffiRustCallAsync(
      () => uniffi_livekit_ffi_fn_method_remotedatatrack_subscribe_with_options(
        uniffiClonePointer(),
        FfiConverterDataTrackSubscribeOptions.lower(options),
      ),
      ffi_livekit_ffi_rust_future_poll_u64,
      ffi_livekit_ffi_rust_future_complete_u64,
      ffi_livekit_ffi_rust_future_free_u64,
      (ptr) => FfiConverterDataTrackStream.lift(Pointer<Void>.fromAddress(ptr)),
      dataTrackSubscribeExceptionErrorHandler,
    );
  }

  Future<void> waitForUnpublish() {
    return uniffiRustCallAsync(
      () => uniffi_livekit_ffi_fn_method_remotedatatrack_wait_for_unpublish(
        uniffiClonePointer(),
      ),
      ffi_livekit_ffi_rust_future_poll_void,
      ffi_livekit_ffi_rust_future_complete_void,
      ffi_livekit_ffi_rust_future_free_void,
      (_) {},
      null,
    );
  }
}

class FfiConverterRemoteDataTrack {
  static RemoteDataTrack lift(Pointer<Void> ptr) {
    return RemoteDataTrack.lift(ptr);
  }

  static Pointer<Void> lower(RemoteDataTrack value) {
    return value.uniffiClonePointer();
  }

  static int allocationSize(RemoteDataTrack value) {
    return 8;
  }

  static LiftRetVal<RemoteDataTrack> read(Uint8List buf) {
    final handle = buf.buffer.asByteData(buf.offsetInBytes).getInt64(0);
    final pointer = Pointer<Void>.fromAddress(handle);
    return LiftRetVal(RemoteDataTrack.lift(pointer), 8);
  }

  static int write(RemoteDataTrack value, Uint8List buf) {
    final handle = lower(value);
    buf.buffer.asByteData(buf.offsetInBytes).setInt64(0, handle.address);
    return 8;
  }
}

class FfiConverterBool {
  static bool lift(int value) {
    return value == 1;
  }

  static int lower(bool value) {
    return value ? 1 : 0;
  }

  static LiftRetVal<bool> read(Uint8List buf) {
    return LiftRetVal(FfiConverterBool.lift(buf.first), 1);
  }

  static RustBuffer lowerIntoRustBuffer(bool value) {
    return toRustBuffer(Uint8List.fromList([FfiConverterBool.lower(value)]));
  }

  static int allocationSize([bool value = false]) {
    return 1;
  }

  static int write(bool value, Uint8List buf) {
    buf.setAll(0, [value ? 1 : 0]);
    return allocationSize();
  }
}

typedef Bytes = Uint8List;
typedef FfiConverterBytes = FfiConverterUint8List;
typedef DataTrackSid = String;
typedef FfiConverterDataTrackSid = FfiConverterString;

class FfiConverterDouble64 {
  static double lift(double value) => value;
  static LiftRetVal<double> read(Uint8List buf) {
    return LiftRetVal(
      buf.buffer.asByteData(buf.offsetInBytes).getFloat64(0),
      8,
    );
  }

  static double lower(double value) => value;
  static int allocationSize([double value = 0]) {
    return 8;
  }

  static int write(double value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setFloat64(0, value);
    return FfiConverterDouble64.allocationSize();
  }
}

class FfiConverterDuration {
  static void _checkNonNegative(Duration value) {
    if (value.isNegative) {
      throw ArgumentError.value(
        value,
        "value",
        "Duration must not be negative",
      );
    }
  }

  static Duration lift(RustBuffer buf) {
    return FfiConverterDuration.read(buf.asUint8List()).value;
  }

  static RustBuffer lower(Duration value) {
    final buf = Uint8List(allocationSize(value));
    write(value, buf);
    return toRustBuffer(buf);
  }

  static LiftRetVal<Duration> read(Uint8List buf) {
    final bytes = buf.buffer.asByteData(buf.offsetInBytes, 12);
    final seconds = bytes.getUint64(0);
    final nanos = bytes.getUint32(8);
    if (nanos >= 1000000000) {
      throw FormatException("Invalid duration nanoseconds");
    }
    final micros = nanos ~/ 1000;
    const maxSeconds = 9223372036854;
    const maxRemainderMicros = 775807;
    if (seconds < 0 ||
        seconds > maxSeconds ||
        (seconds == maxSeconds && micros > maxRemainderMicros)) {
      throw RangeError("Duration outside Dart microsecond range");
    }
    return LiftRetVal(Duration(seconds: seconds, microseconds: micros), 12);
  }

  static int allocationSize([Duration value = const Duration()]) {
    _checkNonNegative(value);
    return 12;
  }

  static int write(Duration value, Uint8List buf) {
    _checkNonNegative(value);
    final bytes = buf.buffer.asByteData(buf.offsetInBytes, 12);
    bytes.setUint64(0, value.inSeconds);
    final ms = (value.inMicroseconds - (value.inSeconds * 1000000)) * 1000;
    bytes.setUint32(8, ms.toInt());
    return 12;
  }
}

class FfiConverterInt32 {
  static int lift(int value) => value;
  static LiftRetVal<int> read(Uint8List buf) {
    return LiftRetVal(buf.buffer.asByteData(buf.offsetInBytes).getInt32(0), 4);
  }

  static int lower(int value) {
    if (value < -2147483648 || value > 2147483647) {
      throw ArgumentError("Value out of range for i32: " + value.toString());
    }
    return value;
  }

  static int allocationSize([int value = 0]) {
    return 4;
  }

  static int write(int value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, lower(value));
    return 4;
  }
}

class FfiConverterInt64 {
  static int lift(int value) => value;
  static LiftRetVal<int> read(Uint8List buf) {
    return LiftRetVal(buf.buffer.asByteData(buf.offsetInBytes).getInt64(0), 8);
  }

  static int lower(int value) {
    if (value < -9223372036854775808 || value > 9223372036854775807) {
      throw ArgumentError("Value out of range for i64: " + value.toString());
    }
    return value;
  }

  static int allocationSize([int value = 0]) {
    return 8;
  }

  static int write(int value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt64(0, lower(value));
    return 8;
  }
}

class FfiConverterMapStringToAttributeValue {
  static Map<String, AttributeValue> lift(RustBuffer buf) {
    return FfiConverterMapStringToAttributeValue.read(buf.asUint8List()).value;
  }

  static LiftRetVal<Map<String, AttributeValue>> read(Uint8List buf) {
    final map = <String, AttributeValue>{};
    final length = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    int offset = buf.offsetInBytes + 4;
    for (var i = 0; i < length; i++) {
      final k = FfiConverterString.read(Uint8List.view(buf.buffer, offset));
      offset += k.bytesRead;
      final v = FfiConverterAttributeValue.read(
        Uint8List.view(buf.buffer, offset),
      );
      offset += v.bytesRead;
      map[k.value] = v.value;
    }
    return LiftRetVal(map, offset - buf.offsetInBytes);
  }

  static int write(Map<String, AttributeValue> value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, value.length);
    int offset = buf.offsetInBytes + 4;
    for (final entry in value.entries) {
      offset += FfiConverterString.write(
        entry.key,
        Uint8List.view(buf.buffer, offset),
      );
      offset += FfiConverterAttributeValue.write(
        entry.value,
        Uint8List.view(buf.buffer, offset),
      );
    }
    return offset - buf.offsetInBytes;
  }

  static int allocationSize(Map<String, AttributeValue> value) {
    return value.entries
        .map(
          (e) =>
              FfiConverterString.allocationSize(e.key) +
              FfiConverterAttributeValue.allocationSize(e.value),
        )
        .fold(4, (a, b) => a + b);
  }

  static RustBuffer lower(Map<String, AttributeValue> value) {
    final buf = Uint8List(allocationSize(value));
    write(value, buf);
    return toRustBuffer(buf);
  }
}

class FfiConverterMapStringToString {
  static Map<String, String> lift(RustBuffer buf) {
    return FfiConverterMapStringToString.read(buf.asUint8List()).value;
  }

  static LiftRetVal<Map<String, String>> read(Uint8List buf) {
    final map = <String, String>{};
    final length = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    int offset = buf.offsetInBytes + 4;
    for (var i = 0; i < length; i++) {
      final k = FfiConverterString.read(Uint8List.view(buf.buffer, offset));
      offset += k.bytesRead;
      final v = FfiConverterString.read(Uint8List.view(buf.buffer, offset));
      offset += v.bytesRead;
      map[k.value] = v.value;
    }
    return LiftRetVal(map, offset - buf.offsetInBytes);
  }

  static int write(Map<String, String> value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, value.length);
    int offset = buf.offsetInBytes + 4;
    for (final entry in value.entries) {
      offset += FfiConverterString.write(
        entry.key,
        Uint8List.view(buf.buffer, offset),
      );
      offset += FfiConverterString.write(
        entry.value,
        Uint8List.view(buf.buffer, offset),
      );
    }
    return offset - buf.offsetInBytes;
  }

  static int allocationSize(Map<String, String> value) {
    return value.entries
        .map(
          (e) =>
              FfiConverterString.allocationSize(e.key) +
              FfiConverterString.allocationSize(e.value),
        )
        .fold(4, (a, b) => a + b);
  }

  static RustBuffer lower(Map<String, String> value) {
    final buf = Uint8List(allocationSize(value));
    write(value, buf);
    return toRustBuffer(buf);
  }
}

class FfiConverterOptionalApiCredentials {
  static ApiCredentials? lift(RustBuffer buf) {
    return FfiConverterOptionalApiCredentials.read(buf.asUint8List()).value;
  }

  static LiftRetVal<ApiCredentials?> read(Uint8List buf) {
    if (ByteData.view(buf.buffer, buf.offsetInBytes).getInt8(0) == 0) {
      return LiftRetVal(null, 1);
    }
    final result = FfiConverterApiCredentials.read(
      Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
    );
    return LiftRetVal<ApiCredentials?>(result.value, result.bytesRead + 1);
  }

  static int allocationSize([ApiCredentials? value]) {
    if (value == null) {
      return 1;
    }
    return FfiConverterApiCredentials.allocationSize(value) + 1;
  }

  static RustBuffer lower(ApiCredentials? value) {
    if (value == null) {
      return toRustBuffer(Uint8List.fromList([0]));
    }
    final length = FfiConverterOptionalApiCredentials.allocationSize(value);
    final buf = Uint8List(length);
    FfiConverterOptionalApiCredentials.write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(ApiCredentials? value, Uint8List buf) {
    if (value == null) {
      buf[0] = 0;
      return 1;
    }
    buf[0] = 1;
    return FfiConverterApiCredentials.write(
          value,
          Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
        ) +
        1;
  }
}

class FfiConverterOptionalAttributeValue {
  static AttributeValue? lift(RustBuffer buf) {
    return FfiConverterOptionalAttributeValue.read(buf.asUint8List()).value;
  }

  static LiftRetVal<AttributeValue?> read(Uint8List buf) {
    if (ByteData.view(buf.buffer, buf.offsetInBytes).getInt8(0) == 0) {
      return LiftRetVal(null, 1);
    }
    final result = FfiConverterAttributeValue.read(
      Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
    );
    return LiftRetVal<AttributeValue?>(result.value, result.bytesRead + 1);
  }

  static int allocationSize([AttributeValue? value]) {
    if (value == null) {
      return 1;
    }
    return FfiConverterAttributeValue.allocationSize(value) + 1;
  }

  static RustBuffer lower(AttributeValue? value) {
    if (value == null) {
      return toRustBuffer(Uint8List.fromList([0]));
    }
    final length = FfiConverterOptionalAttributeValue.allocationSize(value);
    final buf = Uint8List(length);
    FfiConverterOptionalAttributeValue.write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(AttributeValue? value, Uint8List buf) {
    if (value == null) {
      buf[0] = 0;
      return 1;
    }
    buf[0] = 1;
    return FfiConverterAttributeValue.write(
          value,
          Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
        ) +
        1;
  }
}

class FfiConverterOptionalBool {
  static bool? lift(RustBuffer buf) {
    return FfiConverterOptionalBool.read(buf.asUint8List()).value;
  }

  static LiftRetVal<bool?> read(Uint8List buf) {
    if (ByteData.view(buf.buffer, buf.offsetInBytes).getInt8(0) == 0) {
      return LiftRetVal(null, 1);
    }
    final result = FfiConverterBool.read(
      Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
    );
    return LiftRetVal<bool?>(result.value, result.bytesRead + 1);
  }

  static int allocationSize([bool? value]) {
    if (value == null) {
      return 1;
    }
    return FfiConverterBool.allocationSize(value) + 1;
  }

  static RustBuffer lower(bool? value) {
    if (value == null) {
      return toRustBuffer(Uint8List.fromList([0]));
    }
    final length = FfiConverterOptionalBool.allocationSize(value);
    final buf = Uint8List(length);
    FfiConverterOptionalBool.write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(bool? value, Uint8List buf) {
    if (value == null) {
      buf[0] = 0;
      return 1;
    }
    buf[0] = 1;
    return FfiConverterBool.write(
          value,
          Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
        ) +
        1;
  }
}

class FfiConverterOptionalByteStreamReader {
  static ByteStreamReader? lift(RustBuffer buf) {
    return FfiConverterOptionalByteStreamReader.read(buf.asUint8List()).value;
  }

  static LiftRetVal<ByteStreamReader?> read(Uint8List buf) {
    if (ByteData.view(buf.buffer, buf.offsetInBytes).getInt8(0) == 0) {
      return LiftRetVal(null, 1);
    }
    final result = FfiConverterByteStreamReader.read(
      Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
    );
    return LiftRetVal<ByteStreamReader?>(result.value, result.bytesRead + 1);
  }

  static int allocationSize([ByteStreamReader? value]) {
    if (value == null) {
      return 1;
    }
    return FfiConverterByteStreamReader.allocationSize(value) + 1;
  }

  static RustBuffer lower(ByteStreamReader? value) {
    if (value == null) {
      return toRustBuffer(Uint8List.fromList([0]));
    }
    final length = FfiConverterOptionalByteStreamReader.allocationSize(value);
    final buf = Uint8List(length);
    FfiConverterOptionalByteStreamReader.write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(ByteStreamReader? value, Uint8List buf) {
    if (value == null) {
      buf[0] = 0;
      return 1;
    }
    buf[0] = 1;
    return FfiConverterByteStreamReader.write(
          value,
          Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
        ) +
        1;
  }
}

class FfiConverterOptionalBytes {
  static Bytes? lift(RustBuffer buf) {
    return FfiConverterOptionalBytes.read(buf.asUint8List()).value;
  }

  static LiftRetVal<Bytes?> read(Uint8List buf) {
    if (ByteData.view(buf.buffer, buf.offsetInBytes).getInt8(0) == 0) {
      return LiftRetVal(null, 1);
    }
    final result = FfiConverterBytes.read(
      Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
    );
    return LiftRetVal<Bytes?>(result.value, result.bytesRead + 1);
  }

  static int allocationSize([Bytes? value]) {
    if (value == null) {
      return 1;
    }
    return FfiConverterBytes.allocationSize(value) + 1;
  }

  static RustBuffer lower(Bytes? value) {
    if (value == null) {
      return toRustBuffer(Uint8List.fromList([0]));
    }
    final length = FfiConverterOptionalBytes.allocationSize(value);
    final buf = Uint8List(length);
    FfiConverterOptionalBytes.write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(Bytes? value, Uint8List buf) {
    if (value == null) {
      buf[0] = 0;
      return 1;
    }
    buf[0] = 1;
    return FfiConverterBytes.write(
          value,
          Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
        ) +
        1;
  }
}

class FfiConverterOptionalClosedStream {
  static ClosedStream? lift(RustBuffer buf) {
    return FfiConverterOptionalClosedStream.read(buf.asUint8List()).value;
  }

  static LiftRetVal<ClosedStream?> read(Uint8List buf) {
    if (ByteData.view(buf.buffer, buf.offsetInBytes).getInt8(0) == 0) {
      return LiftRetVal(null, 1);
    }
    final result = FfiConverterClosedStream.read(
      Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
    );
    return LiftRetVal<ClosedStream?>(result.value, result.bytesRead + 1);
  }

  static int allocationSize([ClosedStream? value]) {
    if (value == null) {
      return 1;
    }
    return FfiConverterClosedStream.allocationSize(value) + 1;
  }

  static RustBuffer lower(ClosedStream? value) {
    if (value == null) {
      return toRustBuffer(Uint8List.fromList([0]));
    }
    final length = FfiConverterOptionalClosedStream.allocationSize(value);
    final buf = Uint8List(length);
    FfiConverterOptionalClosedStream.write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(ClosedStream? value, Uint8List buf) {
    if (value == null) {
      buf[0] = 0;
      return 1;
    }
    buf[0] = 1;
    return FfiConverterClosedStream.write(
          value,
          Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
        ) +
        1;
  }
}

class FfiConverterOptionalDataTrackFrame {
  static DataTrackFrame? lift(RustBuffer buf) {
    return FfiConverterOptionalDataTrackFrame.read(buf.asUint8List()).value;
  }

  static LiftRetVal<DataTrackFrame?> read(Uint8List buf) {
    if (ByteData.view(buf.buffer, buf.offsetInBytes).getInt8(0) == 0) {
      return LiftRetVal(null, 1);
    }
    final result = FfiConverterDataTrackFrame.read(
      Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
    );
    return LiftRetVal<DataTrackFrame?>(result.value, result.bytesRead + 1);
  }

  static int allocationSize([DataTrackFrame? value]) {
    if (value == null) {
      return 1;
    }
    return FfiConverterDataTrackFrame.allocationSize(value) + 1;
  }

  static RustBuffer lower(DataTrackFrame? value) {
    if (value == null) {
      return toRustBuffer(Uint8List.fromList([0]));
    }
    final length = FfiConverterOptionalDataTrackFrame.allocationSize(value);
    final buf = Uint8List(length);
    FfiConverterOptionalDataTrackFrame.write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(DataTrackFrame? value, Uint8List buf) {
    if (value == null) {
      buf[0] = 0;
      return 1;
    }
    buf[0] = 1;
    return FfiConverterDataTrackFrame.write(
          value,
          Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
        ) +
        1;
  }
}

class FfiConverterOptionalDataTrackFrameEncoding {
  static DataTrackFrameEncoding? lift(RustBuffer buf) {
    return FfiConverterOptionalDataTrackFrameEncoding.read(buf.asUint8List())
        .value;
  }

  static LiftRetVal<DataTrackFrameEncoding?> read(Uint8List buf) {
    if (ByteData.view(buf.buffer, buf.offsetInBytes).getInt8(0) == 0) {
      return LiftRetVal(null, 1);
    }
    final result = FfiConverterDataTrackFrameEncoding.read(
      Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
    );
    return LiftRetVal<DataTrackFrameEncoding?>(
      result.value,
      result.bytesRead + 1,
    );
  }

  static int allocationSize([DataTrackFrameEncoding? value]) {
    if (value == null) {
      return 1;
    }
    return FfiConverterDataTrackFrameEncoding.allocationSize(value) + 1;
  }

  static RustBuffer lower(DataTrackFrameEncoding? value) {
    if (value == null) {
      return toRustBuffer(Uint8List.fromList([0]));
    }
    final length = FfiConverterOptionalDataTrackFrameEncoding.allocationSize(
      value,
    );
    final buf = Uint8List(length);
    FfiConverterOptionalDataTrackFrameEncoding.write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(DataTrackFrameEncoding? value, Uint8List buf) {
    if (value == null) {
      buf[0] = 0;
      return 1;
    }
    buf[0] = 1;
    return FfiConverterDataTrackFrameEncoding.write(
          value,
          Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
        ) +
        1;
  }
}

class FfiConverterOptionalDataTrackSchemaId {
  static DataTrackSchemaId? lift(RustBuffer buf) {
    return FfiConverterOptionalDataTrackSchemaId.read(buf.asUint8List()).value;
  }

  static LiftRetVal<DataTrackSchemaId?> read(Uint8List buf) {
    if (ByteData.view(buf.buffer, buf.offsetInBytes).getInt8(0) == 0) {
      return LiftRetVal(null, 1);
    }
    final result = FfiConverterDataTrackSchemaId.read(
      Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
    );
    return LiftRetVal<DataTrackSchemaId?>(result.value, result.bytesRead + 1);
  }

  static int allocationSize([DataTrackSchemaId? value]) {
    if (value == null) {
      return 1;
    }
    return FfiConverterDataTrackSchemaId.allocationSize(value) + 1;
  }

  static RustBuffer lower(DataTrackSchemaId? value) {
    if (value == null) {
      return toRustBuffer(Uint8List.fromList([0]));
    }
    final length = FfiConverterOptionalDataTrackSchemaId.allocationSize(value);
    final buf = Uint8List(length);
    FfiConverterOptionalDataTrackSchemaId.write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(DataTrackSchemaId? value, Uint8List buf) {
    if (value == null) {
      buf[0] = 0;
      return 1;
    }
    buf[0] = 1;
    return FfiConverterDataTrackSchemaId.write(
          value,
          Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
        ) +
        1;
  }
}

class FfiConverterOptionalDecryptionProvider {
  static DecryptionProvider? lift(RustBuffer buf) {
    return FfiConverterOptionalDecryptionProvider.read(buf.asUint8List()).value;
  }

  static LiftRetVal<DecryptionProvider?> read(Uint8List buf) {
    if (ByteData.view(buf.buffer, buf.offsetInBytes).getInt8(0) == 0) {
      return LiftRetVal(null, 1);
    }
    final result = FfiConverterCallbackInterfaceDecryptionProvider.read(
      Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
    );
    return LiftRetVal<DecryptionProvider?>(result.value, result.bytesRead + 1);
  }

  static int allocationSize([DecryptionProvider? value]) {
    if (value == null) {
      return 1;
    }
    return FfiConverterCallbackInterfaceDecryptionProvider.allocationSize(
          value,
        ) +
        1;
  }

  static RustBuffer lower(DecryptionProvider? value) {
    if (value == null) {
      return toRustBuffer(Uint8List.fromList([0]));
    }
    final length = FfiConverterOptionalDecryptionProvider.allocationSize(value);
    final buf = Uint8List(length);
    FfiConverterOptionalDecryptionProvider.write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(DecryptionProvider? value, Uint8List buf) {
    if (value == null) {
      buf[0] = 0;
      return 1;
    }
    buf[0] = 1;
    return FfiConverterCallbackInterfaceDecryptionProvider.write(
          value,
          Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
        ) +
        1;
  }
}

class FfiConverterOptionalDuration {
  static Duration? lift(RustBuffer buf) {
    return FfiConverterOptionalDuration.read(buf.asUint8List()).value;
  }

  static LiftRetVal<Duration?> read(Uint8List buf) {
    if (ByteData.view(buf.buffer, buf.offsetInBytes).getInt8(0) == 0) {
      return LiftRetVal(null, 1);
    }
    final result = FfiConverterDuration.read(
      Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
    );
    return LiftRetVal<Duration?>(result.value, result.bytesRead + 1);
  }

  static int allocationSize([Duration? value]) {
    if (value == null) {
      return 1;
    }
    return FfiConverterDuration.allocationSize(value) + 1;
  }

  static RustBuffer lower(Duration? value) {
    if (value == null) {
      return toRustBuffer(Uint8List.fromList([0]));
    }
    final length = FfiConverterOptionalDuration.allocationSize(value);
    final buf = Uint8List(length);
    FfiConverterOptionalDuration.write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(Duration? value, Uint8List buf) {
    if (value == null) {
      buf[0] = 0;
      return 1;
    }
    buf[0] = 1;
    return FfiConverterDuration.write(
          value,
          Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
        ) +
        1;
  }
}

class FfiConverterOptionalEncryptionProvider {
  static EncryptionProvider? lift(RustBuffer buf) {
    return FfiConverterOptionalEncryptionProvider.read(buf.asUint8List()).value;
  }

  static LiftRetVal<EncryptionProvider?> read(Uint8List buf) {
    if (ByteData.view(buf.buffer, buf.offsetInBytes).getInt8(0) == 0) {
      return LiftRetVal(null, 1);
    }
    final result = FfiConverterCallbackInterfaceEncryptionProvider.read(
      Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
    );
    return LiftRetVal<EncryptionProvider?>(result.value, result.bytesRead + 1);
  }

  static int allocationSize([EncryptionProvider? value]) {
    if (value == null) {
      return 1;
    }
    return FfiConverterCallbackInterfaceEncryptionProvider.allocationSize(
          value,
        ) +
        1;
  }

  static RustBuffer lower(EncryptionProvider? value) {
    if (value == null) {
      return toRustBuffer(Uint8List.fromList([0]));
    }
    final length = FfiConverterOptionalEncryptionProvider.allocationSize(value);
    final buf = Uint8List(length);
    FfiConverterOptionalEncryptionProvider.write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(EncryptionProvider? value, Uint8List buf) {
    if (value == null) {
      buf[0] = 0;
      return 1;
    }
    buf[0] = 1;
    return FfiConverterCallbackInterfaceEncryptionProvider.write(
          value,
          Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
        ) +
        1;
  }
}

class FfiConverterOptionalInferenceGrants {
  static InferenceGrants? lift(RustBuffer buf) {
    return FfiConverterOptionalInferenceGrants.read(buf.asUint8List()).value;
  }

  static LiftRetVal<InferenceGrants?> read(Uint8List buf) {
    if (ByteData.view(buf.buffer, buf.offsetInBytes).getInt8(0) == 0) {
      return LiftRetVal(null, 1);
    }
    final result = FfiConverterInferenceGrants.read(
      Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
    );
    return LiftRetVal<InferenceGrants?>(result.value, result.bytesRead + 1);
  }

  static int allocationSize([InferenceGrants? value]) {
    if (value == null) {
      return 1;
    }
    return FfiConverterInferenceGrants.allocationSize(value) + 1;
  }

  static RustBuffer lower(InferenceGrants? value) {
    if (value == null) {
      return toRustBuffer(Uint8List.fromList([0]));
    }
    final length = FfiConverterOptionalInferenceGrants.allocationSize(value);
    final buf = Uint8List(length);
    FfiConverterOptionalInferenceGrants.write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(InferenceGrants? value, Uint8List buf) {
    if (value == null) {
      buf[0] = 0;
      return 1;
    }
    buf[0] = 1;
    return FfiConverterInferenceGrants.write(
          value,
          Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
        ) +
        1;
  }
}

class FfiConverterOptionalInt32 {
  static int? lift(RustBuffer buf) {
    return FfiConverterOptionalInt32.read(buf.asUint8List()).value;
  }

  static LiftRetVal<int?> read(Uint8List buf) {
    if (ByteData.view(buf.buffer, buf.offsetInBytes).getInt8(0) == 0) {
      return LiftRetVal(null, 1);
    }
    final result = FfiConverterInt32.read(
      Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
    );
    return LiftRetVal<int?>(result.value, result.bytesRead + 1);
  }

  static int allocationSize([int? value]) {
    if (value == null) {
      return 1;
    }
    return FfiConverterInt32.allocationSize(value) + 1;
  }

  static RustBuffer lower(int? value) {
    if (value == null) {
      return toRustBuffer(Uint8List.fromList([0]));
    }
    final length = FfiConverterOptionalInt32.allocationSize(value);
    final buf = Uint8List(length);
    FfiConverterOptionalInt32.write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(int? value, Uint8List buf) {
    if (value == null) {
      buf[0] = 0;
      return 1;
    }
    buf[0] = 1;
    return FfiConverterInt32.write(
          value,
          Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
        ) +
        1;
  }
}

class FfiConverterOptionalLogForwardEntry {
  static LogForwardEntry? lift(RustBuffer buf) {
    return FfiConverterOptionalLogForwardEntry.read(buf.asUint8List()).value;
  }

  static LiftRetVal<LogForwardEntry?> read(Uint8List buf) {
    if (ByteData.view(buf.buffer, buf.offsetInBytes).getInt8(0) == 0) {
      return LiftRetVal(null, 1);
    }
    final result = FfiConverterLogForwardEntry.read(
      Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
    );
    return LiftRetVal<LogForwardEntry?>(result.value, result.bytesRead + 1);
  }

  static int allocationSize([LogForwardEntry? value]) {
    if (value == null) {
      return 1;
    }
    return FfiConverterLogForwardEntry.allocationSize(value) + 1;
  }

  static RustBuffer lower(LogForwardEntry? value) {
    if (value == null) {
      return toRustBuffer(Uint8List.fromList([0]));
    }
    final length = FfiConverterOptionalLogForwardEntry.allocationSize(value);
    final buf = Uint8List(length);
    FfiConverterOptionalLogForwardEntry.write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(LogForwardEntry? value, Uint8List buf) {
    if (value == null) {
      buf[0] = 0;
      return 1;
    }
    buf[0] = 1;
    return FfiConverterLogForwardEntry.write(
          value,
          Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
        ) +
        1;
  }
}

class FfiConverterOptionalMapStringToString {
  static Map<String, String>? lift(RustBuffer buf) {
    return FfiConverterOptionalMapStringToString.read(buf.asUint8List()).value;
  }

  static LiftRetVal<Map<String, String>?> read(Uint8List buf) {
    if (ByteData.view(buf.buffer, buf.offsetInBytes).getInt8(0) == 0) {
      return LiftRetVal(null, 1);
    }
    final result = FfiConverterMapStringToString.read(
      Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
    );
    return LiftRetVal<Map<String, String>?>(result.value, result.bytesRead + 1);
  }

  static int allocationSize([Map<String, String>? value]) {
    if (value == null) {
      return 1;
    }
    return FfiConverterMapStringToString.allocationSize(value) + 1;
  }

  static RustBuffer lower(Map<String, String>? value) {
    if (value == null) {
      return toRustBuffer(Uint8List.fromList([0]));
    }
    final length = FfiConverterOptionalMapStringToString.allocationSize(value);
    final buf = Uint8List(length);
    FfiConverterOptionalMapStringToString.write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(Map<String, String>? value, Uint8List buf) {
    if (value == null) {
      buf[0] = 0;
      return 1;
    }
    buf[0] = 1;
    return FfiConverterMapStringToString.write(
          value,
          Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
        ) +
        1;
  }
}

class FfiConverterOptionalObservabilityGrants {
  static ObservabilityGrants? lift(RustBuffer buf) {
    return FfiConverterOptionalObservabilityGrants.read(buf.asUint8List())
        .value;
  }

  static LiftRetVal<ObservabilityGrants?> read(Uint8List buf) {
    if (ByteData.view(buf.buffer, buf.offsetInBytes).getInt8(0) == 0) {
      return LiftRetVal(null, 1);
    }
    final result = FfiConverterObservabilityGrants.read(
      Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
    );
    return LiftRetVal<ObservabilityGrants?>(result.value, result.bytesRead + 1);
  }

  static int allocationSize([ObservabilityGrants? value]) {
    if (value == null) {
      return 1;
    }
    return FfiConverterObservabilityGrants.allocationSize(value) + 1;
  }

  static RustBuffer lower(ObservabilityGrants? value) {
    if (value == null) {
      return toRustBuffer(Uint8List.fromList([0]));
    }
    final length = FfiConverterOptionalObservabilityGrants.allocationSize(
      value,
    );
    final buf = Uint8List(length);
    FfiConverterOptionalObservabilityGrants.write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(ObservabilityGrants? value, Uint8List buf) {
    if (value == null) {
      buf[0] = 0;
      return 1;
    }
    buf[0] = 1;
    return FfiConverterObservabilityGrants.write(
          value,
          Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
        ) +
        1;
  }
}

class FfiConverterOptionalOpenedStream {
  static OpenedStream? lift(RustBuffer buf) {
    return FfiConverterOptionalOpenedStream.read(buf.asUint8List()).value;
  }

  static LiftRetVal<OpenedStream?> read(Uint8List buf) {
    if (ByteData.view(buf.buffer, buf.offsetInBytes).getInt8(0) == 0) {
      return LiftRetVal(null, 1);
    }
    final result = FfiConverterOpenedStream.read(
      Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
    );
    return LiftRetVal<OpenedStream?>(result.value, result.bytesRead + 1);
  }

  static int allocationSize([OpenedStream? value]) {
    if (value == null) {
      return 1;
    }
    return FfiConverterOpenedStream.allocationSize(value) + 1;
  }

  static RustBuffer lower(OpenedStream? value) {
    if (value == null) {
      return toRustBuffer(Uint8List.fromList([0]));
    }
    final length = FfiConverterOptionalOpenedStream.allocationSize(value);
    final buf = Uint8List(length);
    FfiConverterOptionalOpenedStream.write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(OpenedStream? value, Uint8List buf) {
    if (value == null) {
      buf[0] = 0;
      return 1;
    }
    buf[0] = 1;
    return FfiConverterOpenedStream.write(
          value,
          Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
        ) +
        1;
  }
}

class FfiConverterOptionalOperationType {
  static OperationType? lift(RustBuffer buf) {
    return FfiConverterOptionalOperationType.read(buf.asUint8List()).value;
  }

  static LiftRetVal<OperationType?> read(Uint8List buf) {
    if (ByteData.view(buf.buffer, buf.offsetInBytes).getInt8(0) == 0) {
      return LiftRetVal(null, 1);
    }
    final result = FfiConverterOperationType.read(
      Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
    );
    return LiftRetVal<OperationType?>(result.value, result.bytesRead + 1);
  }

  static int allocationSize([OperationType? value]) {
    if (value == null) {
      return 1;
    }
    return FfiConverterOperationType.allocationSize(value) + 1;
  }

  static RustBuffer lower(OperationType? value) {
    if (value == null) {
      return toRustBuffer(Uint8List.fromList([0]));
    }
    final length = FfiConverterOptionalOperationType.allocationSize(value);
    final buf = Uint8List(length);
    FfiConverterOptionalOperationType.write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(OperationType? value, Uint8List buf) {
    if (value == null) {
      buf[0] = 0;
      return 1;
    }
    buf[0] = 1;
    return FfiConverterOperationType.write(
          value,
          Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
        ) +
        1;
  }
}

class FfiConverterOptionalOutgoingPacketBatch {
  static OutgoingPacketBatch? lift(RustBuffer buf) {
    return FfiConverterOptionalOutgoingPacketBatch.read(buf.asUint8List())
        .value;
  }

  static LiftRetVal<OutgoingPacketBatch?> read(Uint8List buf) {
    if (ByteData.view(buf.buffer, buf.offsetInBytes).getInt8(0) == 0) {
      return LiftRetVal(null, 1);
    }
    final result = FfiConverterOutgoingPacketBatch.read(
      Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
    );
    return LiftRetVal<OutgoingPacketBatch?>(result.value, result.bytesRead + 1);
  }

  static int allocationSize([OutgoingPacketBatch? value]) {
    if (value == null) {
      return 1;
    }
    return FfiConverterOutgoingPacketBatch.allocationSize(value) + 1;
  }

  static RustBuffer lower(OutgoingPacketBatch? value) {
    if (value == null) {
      return toRustBuffer(Uint8List.fromList([0]));
    }
    final length = FfiConverterOptionalOutgoingPacketBatch.allocationSize(
      value,
    );
    final buf = Uint8List(length);
    FfiConverterOptionalOutgoingPacketBatch.write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(OutgoingPacketBatch? value, Uint8List buf) {
    if (value == null) {
      buf[0] = 0;
      return 1;
    }
    buf[0] = 1;
    return FfiConverterOutgoingPacketBatch.write(
          value,
          Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
        ) +
        1;
  }
}

class FfiConverterOptionalPendingExport {
  static PendingExport? lift(RustBuffer buf) {
    return FfiConverterOptionalPendingExport.read(buf.asUint8List()).value;
  }

  static LiftRetVal<PendingExport?> read(Uint8List buf) {
    if (ByteData.view(buf.buffer, buf.offsetInBytes).getInt8(0) == 0) {
      return LiftRetVal(null, 1);
    }
    final result = FfiConverterPendingExport.read(
      Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
    );
    return LiftRetVal<PendingExport?>(result.value, result.bytesRead + 1);
  }

  static int allocationSize([PendingExport? value]) {
    if (value == null) {
      return 1;
    }
    return FfiConverterPendingExport.allocationSize(value) + 1;
  }

  static RustBuffer lower(PendingExport? value) {
    if (value == null) {
      return toRustBuffer(Uint8List.fromList([0]));
    }
    final length = FfiConverterOptionalPendingExport.allocationSize(value);
    final buf = Uint8List(length);
    FfiConverterOptionalPendingExport.write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(PendingExport? value, Uint8List buf) {
    if (value == null) {
      buf[0] = 0;
      return 1;
    }
    buf[0] = 1;
    return FfiConverterPendingExport.write(
          value,
          Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
        ) +
        1;
  }
}

class FfiConverterOptionalRoomConfiguration {
  static RoomConfiguration? lift(RustBuffer buf) {
    return FfiConverterOptionalRoomConfiguration.read(buf.asUint8List()).value;
  }

  static LiftRetVal<RoomConfiguration?> read(Uint8List buf) {
    if (ByteData.view(buf.buffer, buf.offsetInBytes).getInt8(0) == 0) {
      return LiftRetVal(null, 1);
    }
    final result = FfiConverterRoomConfiguration.read(
      Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
    );
    return LiftRetVal<RoomConfiguration?>(result.value, result.bytesRead + 1);
  }

  static int allocationSize([RoomConfiguration? value]) {
    if (value == null) {
      return 1;
    }
    return FfiConverterRoomConfiguration.allocationSize(value) + 1;
  }

  static RustBuffer lower(RoomConfiguration? value) {
    if (value == null) {
      return toRustBuffer(Uint8List.fromList([0]));
    }
    final length = FfiConverterOptionalRoomConfiguration.allocationSize(value);
    final buf = Uint8List(length);
    FfiConverterOptionalRoomConfiguration.write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(RoomConfiguration? value, Uint8List buf) {
    if (value == null) {
      buf[0] = 0;
      return 1;
    }
    buf[0] = 1;
    return FfiConverterRoomConfiguration.write(
          value,
          Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
        ) +
        1;
  }
}

class FfiConverterOptionalSIPGrants {
  static SipGrants? lift(RustBuffer buf) {
    return FfiConverterOptionalSIPGrants.read(buf.asUint8List()).value;
  }

  static LiftRetVal<SipGrants?> read(Uint8List buf) {
    if (ByteData.view(buf.buffer, buf.offsetInBytes).getInt8(0) == 0) {
      return LiftRetVal(null, 1);
    }
    final result = FfiConverterSIPGrants.read(
      Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
    );
    return LiftRetVal<SipGrants?>(result.value, result.bytesRead + 1);
  }

  static int allocationSize([SipGrants? value]) {
    if (value == null) {
      return 1;
    }
    return FfiConverterSIPGrants.allocationSize(value) + 1;
  }

  static RustBuffer lower(SipGrants? value) {
    if (value == null) {
      return toRustBuffer(Uint8List.fromList([0]));
    }
    final length = FfiConverterOptionalSIPGrants.allocationSize(value);
    final buf = Uint8List(length);
    FfiConverterOptionalSIPGrants.write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(SipGrants? value, Uint8List buf) {
    if (value == null) {
      buf[0] = 0;
      return 1;
    }
    buf[0] = 1;
    return FfiConverterSIPGrants.write(
          value,
          Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
        ) +
        1;
  }
}

class FfiConverterOptionalSequenceClientCapability {
  static List<ClientCapability>? lift(RustBuffer buf) {
    return FfiConverterOptionalSequenceClientCapability.read(buf.asUint8List())
        .value;
  }

  static LiftRetVal<List<ClientCapability>?> read(Uint8List buf) {
    if (ByteData.view(buf.buffer, buf.offsetInBytes).getInt8(0) == 0) {
      return LiftRetVal(null, 1);
    }
    final result = FfiConverterSequenceClientCapability.read(
      Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
    );
    return LiftRetVal<List<ClientCapability>?>(
      result.value,
      result.bytesRead + 1,
    );
  }

  static int allocationSize([List<ClientCapability>? value]) {
    if (value == null) {
      return 1;
    }
    return FfiConverterSequenceClientCapability.allocationSize(value) + 1;
  }

  static RustBuffer lower(List<ClientCapability>? value) {
    if (value == null) {
      return toRustBuffer(Uint8List.fromList([0]));
    }
    final length = FfiConverterOptionalSequenceClientCapability.allocationSize(
      value,
    );
    final buf = Uint8List(length);
    FfiConverterOptionalSequenceClientCapability.write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(List<ClientCapability>? value, Uint8List buf) {
    if (value == null) {
      buf[0] = 0;
      return 1;
    }
    buf[0] = 1;
    return FfiConverterSequenceClientCapability.write(
          value,
          Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
        ) +
        1;
  }
}

class FfiConverterOptionalSignalEvent {
  static SignalEvent? lift(RustBuffer buf) {
    return FfiConverterOptionalSignalEvent.read(buf.asUint8List()).value;
  }

  static LiftRetVal<SignalEvent?> read(Uint8List buf) {
    if (ByteData.view(buf.buffer, buf.offsetInBytes).getInt8(0) == 0) {
      return LiftRetVal(null, 1);
    }
    final result = FfiConverterSignalEvent.read(
      Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
    );
    return LiftRetVal<SignalEvent?>(result.value, result.bytesRead + 1);
  }

  static int allocationSize([SignalEvent? value]) {
    if (value == null) {
      return 1;
    }
    return FfiConverterSignalEvent.allocationSize(value) + 1;
  }

  static RustBuffer lower(SignalEvent? value) {
    if (value == null) {
      return toRustBuffer(Uint8List.fromList([0]));
    }
    final length = FfiConverterOptionalSignalEvent.allocationSize(value);
    final buf = Uint8List(length);
    FfiConverterOptionalSignalEvent.write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(SignalEvent? value, Uint8List buf) {
    if (value == null) {
      buf[0] = 0;
      return 1;
    }
    buf[0] = 1;
    return FfiConverterSignalEvent.write(
          value,
          Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
        ) +
        1;
  }
}

class FfiConverterOptionalStreamProgress {
  static StreamProgress? lift(RustBuffer buf) {
    return FfiConverterOptionalStreamProgress.read(buf.asUint8List()).value;
  }

  static LiftRetVal<StreamProgress?> read(Uint8List buf) {
    if (ByteData.view(buf.buffer, buf.offsetInBytes).getInt8(0) == 0) {
      return LiftRetVal(null, 1);
    }
    final result = FfiConverterStreamProgress.read(
      Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
    );
    return LiftRetVal<StreamProgress?>(result.value, result.bytesRead + 1);
  }

  static int allocationSize([StreamProgress? value]) {
    if (value == null) {
      return 1;
    }
    return FfiConverterStreamProgress.allocationSize(value) + 1;
  }

  static RustBuffer lower(StreamProgress? value) {
    if (value == null) {
      return toRustBuffer(Uint8List.fromList([0]));
    }
    final length = FfiConverterOptionalStreamProgress.allocationSize(value);
    final buf = Uint8List(length);
    FfiConverterOptionalStreamProgress.write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(StreamProgress? value, Uint8List buf) {
    if (value == null) {
      buf[0] = 0;
      return 1;
    }
    buf[0] = 1;
    return FfiConverterStreamProgress.write(
          value,
          Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
        ) +
        1;
  }
}

class FfiConverterOptionalStreamProgressDelegate {
  static StreamProgressDelegate? lift(RustBuffer buf) {
    return FfiConverterOptionalStreamProgressDelegate.read(buf.asUint8List())
        .value;
  }

  static LiftRetVal<StreamProgressDelegate?> read(Uint8List buf) {
    if (ByteData.view(buf.buffer, buf.offsetInBytes).getInt8(0) == 0) {
      return LiftRetVal(null, 1);
    }
    final result = FfiConverterCallbackInterfaceStreamProgressDelegate.read(
      Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
    );
    return LiftRetVal<StreamProgressDelegate?>(
      result.value,
      result.bytesRead + 1,
    );
  }

  static int allocationSize([StreamProgressDelegate? value]) {
    if (value == null) {
      return 1;
    }
    return FfiConverterCallbackInterfaceStreamProgressDelegate.allocationSize(
          value,
        ) +
        1;
  }

  static RustBuffer lower(StreamProgressDelegate? value) {
    if (value == null) {
      return toRustBuffer(Uint8List.fromList([0]));
    }
    final length = FfiConverterOptionalStreamProgressDelegate.allocationSize(
      value,
    );
    final buf = Uint8List(length);
    FfiConverterOptionalStreamProgressDelegate.write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(StreamProgressDelegate? value, Uint8List buf) {
    if (value == null) {
      buf[0] = 0;
      return 1;
    }
    buf[0] = 1;
    return FfiConverterCallbackInterfaceStreamProgressDelegate.write(
          value,
          Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
        ) +
        1;
  }
}

class FfiConverterOptionalString {
  static String? lift(RustBuffer buf) {
    return FfiConverterOptionalString.read(buf.asUint8List()).value;
  }

  static LiftRetVal<String?> read(Uint8List buf) {
    if (ByteData.view(buf.buffer, buf.offsetInBytes).getInt8(0) == 0) {
      return LiftRetVal(null, 1);
    }
    final result = FfiConverterString.read(
      Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
    );
    return LiftRetVal<String?>(result.value, result.bytesRead + 1);
  }

  static int allocationSize([String? value]) {
    if (value == null) {
      return 1;
    }
    return FfiConverterString.allocationSize(value) + 1;
  }

  static RustBuffer lower(String? value) {
    if (value == null) {
      return toRustBuffer(Uint8List.fromList([0]));
    }
    final length = FfiConverterOptionalString.allocationSize(value);
    final buf = Uint8List(length);
    FfiConverterOptionalString.write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(String? value, Uint8List buf) {
    if (value == null) {
      buf[0] = 0;
      return 1;
    }
    buf[0] = 1;
    return FfiConverterString.write(
          value,
          Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
        ) +
        1;
  }
}

class FfiConverterOptionalTelemetryScope {
  static TelemetryScope? lift(RustBuffer buf) {
    return FfiConverterOptionalTelemetryScope.read(buf.asUint8List()).value;
  }

  static LiftRetVal<TelemetryScope?> read(Uint8List buf) {
    if (ByteData.view(buf.buffer, buf.offsetInBytes).getInt8(0) == 0) {
      return LiftRetVal(null, 1);
    }
    final result = FfiConverterTelemetryScope.read(
      Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
    );
    return LiftRetVal<TelemetryScope?>(result.value, result.bytesRead + 1);
  }

  static int allocationSize([TelemetryScope? value]) {
    if (value == null) {
      return 1;
    }
    return FfiConverterTelemetryScope.allocationSize(value) + 1;
  }

  static RustBuffer lower(TelemetryScope? value) {
    if (value == null) {
      return toRustBuffer(Uint8List.fromList([0]));
    }
    final length = FfiConverterOptionalTelemetryScope.allocationSize(value);
    final buf = Uint8List(length);
    FfiConverterOptionalTelemetryScope.write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(TelemetryScope? value, Uint8List buf) {
    if (value == null) {
      buf[0] = 0;
      return 1;
    }
    buf[0] = 1;
    return FfiConverterTelemetryScope.write(
          value,
          Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
        ) +
        1;
  }
}

class FfiConverterOptionalTelemetrySpan {
  static TelemetrySpan? lift(RustBuffer buf) {
    return FfiConverterOptionalTelemetrySpan.read(buf.asUint8List()).value;
  }

  static LiftRetVal<TelemetrySpan?> read(Uint8List buf) {
    if (ByteData.view(buf.buffer, buf.offsetInBytes).getInt8(0) == 0) {
      return LiftRetVal(null, 1);
    }
    final result = FfiConverterTelemetrySpan.read(
      Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
    );
    return LiftRetVal<TelemetrySpan?>(result.value, result.bytesRead + 1);
  }

  static int allocationSize([TelemetrySpan? value]) {
    if (value == null) {
      return 1;
    }
    return FfiConverterTelemetrySpan.allocationSize(value) + 1;
  }

  static RustBuffer lower(TelemetrySpan? value) {
    if (value == null) {
      return toRustBuffer(Uint8List.fromList([0]));
    }
    final length = FfiConverterOptionalTelemetrySpan.allocationSize(value);
    final buf = Uint8List(length);
    FfiConverterOptionalTelemetrySpan.write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(TelemetrySpan? value, Uint8List buf) {
    if (value == null) {
      buf[0] = 0;
      return 1;
    }
    buf[0] = 1;
    return FfiConverterTelemetrySpan.write(
          value,
          Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
        ) +
        1;
  }
}

class FfiConverterOptionalTelemetryStats {
  static TelemetryStats? lift(RustBuffer buf) {
    return FfiConverterOptionalTelemetryStats.read(buf.asUint8List()).value;
  }

  static LiftRetVal<TelemetryStats?> read(Uint8List buf) {
    if (ByteData.view(buf.buffer, buf.offsetInBytes).getInt8(0) == 0) {
      return LiftRetVal(null, 1);
    }
    final result = FfiConverterTelemetryStats.read(
      Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
    );
    return LiftRetVal<TelemetryStats?>(result.value, result.bytesRead + 1);
  }

  static int allocationSize([TelemetryStats? value]) {
    if (value == null) {
      return 1;
    }
    return FfiConverterTelemetryStats.allocationSize(value) + 1;
  }

  static RustBuffer lower(TelemetryStats? value) {
    if (value == null) {
      return toRustBuffer(Uint8List.fromList([0]));
    }
    final length = FfiConverterOptionalTelemetryStats.allocationSize(value);
    final buf = Uint8List(length);
    FfiConverterOptionalTelemetryStats.write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(TelemetryStats? value, Uint8List buf) {
    if (value == null) {
      buf[0] = 0;
      return 1;
    }
    buf[0] = 1;
    return FfiConverterTelemetryStats.write(
          value,
          Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
        ) +
        1;
  }
}

class FfiConverterOptionalTelemetryTransport {
  static TelemetryTransport? lift(RustBuffer buf) {
    return FfiConverterOptionalTelemetryTransport.read(buf.asUint8List()).value;
  }

  static LiftRetVal<TelemetryTransport?> read(Uint8List buf) {
    if (ByteData.view(buf.buffer, buf.offsetInBytes).getInt8(0) == 0) {
      return LiftRetVal(null, 1);
    }
    final result = FfiConverterCallbackInterfaceTelemetryTransport.read(
      Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
    );
    return LiftRetVal<TelemetryTransport?>(result.value, result.bytesRead + 1);
  }

  static int allocationSize([TelemetryTransport? value]) {
    if (value == null) {
      return 1;
    }
    return FfiConverterCallbackInterfaceTelemetryTransport.allocationSize(
          value,
        ) +
        1;
  }

  static RustBuffer lower(TelemetryTransport? value) {
    if (value == null) {
      return toRustBuffer(Uint8List.fromList([0]));
    }
    final length = FfiConverterOptionalTelemetryTransport.allocationSize(value);
    final buf = Uint8List(length);
    FfiConverterOptionalTelemetryTransport.write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(TelemetryTransport? value, Uint8List buf) {
    if (value == null) {
      buf[0] = 0;
      return 1;
    }
    buf[0] = 1;
    return FfiConverterCallbackInterfaceTelemetryTransport.write(
          value,
          Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
        ) +
        1;
  }
}

class FfiConverterOptionalTextStreamReader {
  static TextStreamReader? lift(RustBuffer buf) {
    return FfiConverterOptionalTextStreamReader.read(buf.asUint8List()).value;
  }

  static LiftRetVal<TextStreamReader?> read(Uint8List buf) {
    if (ByteData.view(buf.buffer, buf.offsetInBytes).getInt8(0) == 0) {
      return LiftRetVal(null, 1);
    }
    final result = FfiConverterTextStreamReader.read(
      Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
    );
    return LiftRetVal<TextStreamReader?>(result.value, result.bytesRead + 1);
  }

  static int allocationSize([TextStreamReader? value]) {
    if (value == null) {
      return 1;
    }
    return FfiConverterTextStreamReader.allocationSize(value) + 1;
  }

  static RustBuffer lower(TextStreamReader? value) {
    if (value == null) {
      return toRustBuffer(Uint8List.fromList([0]));
    }
    final length = FfiConverterOptionalTextStreamReader.allocationSize(value);
    final buf = Uint8List(length);
    FfiConverterOptionalTextStreamReader.write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(TextStreamReader? value, Uint8List buf) {
    if (value == null) {
      buf[0] = 0;
      return 1;
    }
    buf[0] = 1;
    return FfiConverterTextStreamReader.write(
          value,
          Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
        ) +
        1;
  }
}

class FfiConverterOptionalTraceContext {
  static TraceContext? lift(RustBuffer buf) {
    return FfiConverterOptionalTraceContext.read(buf.asUint8List()).value;
  }

  static LiftRetVal<TraceContext?> read(Uint8List buf) {
    if (ByteData.view(buf.buffer, buf.offsetInBytes).getInt8(0) == 0) {
      return LiftRetVal(null, 1);
    }
    final result = FfiConverterTraceContext.read(
      Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
    );
    return LiftRetVal<TraceContext?>(result.value, result.bytesRead + 1);
  }

  static int allocationSize([TraceContext? value]) {
    if (value == null) {
      return 1;
    }
    return FfiConverterTraceContext.allocationSize(value) + 1;
  }

  static RustBuffer lower(TraceContext? value) {
    if (value == null) {
      return toRustBuffer(Uint8List.fromList([0]));
    }
    final length = FfiConverterOptionalTraceContext.allocationSize(value);
    final buf = Uint8List(length);
    FfiConverterOptionalTraceContext.write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(TraceContext? value, Uint8List buf) {
    if (value == null) {
      buf[0] = 0;
      return 1;
    }
    buf[0] = 1;
    return FfiConverterTraceContext.write(
          value,
          Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
        ) +
        1;
  }
}

class FfiConverterOptionalUInt32 {
  static int? lift(RustBuffer buf) {
    return FfiConverterOptionalUInt32.read(buf.asUint8List()).value;
  }

  static LiftRetVal<int?> read(Uint8List buf) {
    if (ByteData.view(buf.buffer, buf.offsetInBytes).getInt8(0) == 0) {
      return LiftRetVal(null, 1);
    }
    final result = FfiConverterUInt32.read(
      Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
    );
    return LiftRetVal<int?>(result.value, result.bytesRead + 1);
  }

  static int allocationSize([int? value]) {
    if (value == null) {
      return 1;
    }
    return FfiConverterUInt32.allocationSize(value) + 1;
  }

  static RustBuffer lower(int? value) {
    if (value == null) {
      return toRustBuffer(Uint8List.fromList([0]));
    }
    final length = FfiConverterOptionalUInt32.allocationSize(value);
    final buf = Uint8List(length);
    FfiConverterOptionalUInt32.write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(int? value, Uint8List buf) {
    if (value == null) {
      buf[0] = 0;
      return 1;
    }
    buf[0] = 1;
    return FfiConverterUInt32.write(
          value,
          Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
        ) +
        1;
  }
}

class FfiConverterOptionalUInt64 {
  static int? lift(RustBuffer buf) {
    return FfiConverterOptionalUInt64.read(buf.asUint8List()).value;
  }

  static LiftRetVal<int?> read(Uint8List buf) {
    if (ByteData.view(buf.buffer, buf.offsetInBytes).getInt8(0) == 0) {
      return LiftRetVal(null, 1);
    }
    final result = FfiConverterUInt64.read(
      Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
    );
    return LiftRetVal<int?>(result.value, result.bytesRead + 1);
  }

  static int allocationSize([int? value]) {
    if (value == null) {
      return 1;
    }
    return FfiConverterUInt64.allocationSize(value) + 1;
  }

  static RustBuffer lower(int? value) {
    if (value == null) {
      return toRustBuffer(Uint8List.fromList([0]));
    }
    final length = FfiConverterOptionalUInt64.allocationSize(value);
    final buf = Uint8List(length);
    FfiConverterOptionalUInt64.write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(int? value, Uint8List buf) {
    if (value == null) {
      buf[0] = 0;
      return 1;
    }
    buf[0] = 1;
    return FfiConverterUInt64.write(
          value,
          Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
        ) +
        1;
  }
}

class FfiConverterOptionalUint8List {
  static Uint8List? lift(RustBuffer buf) {
    return FfiConverterOptionalUint8List.read(buf.asUint8List()).value;
  }

  static LiftRetVal<Uint8List?> read(Uint8List buf) {
    if (ByteData.view(buf.buffer, buf.offsetInBytes).getInt8(0) == 0) {
      return LiftRetVal(null, 1);
    }
    final result = FfiConverterUint8List.read(
      Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
    );
    return LiftRetVal<Uint8List?>(result.value, result.bytesRead + 1);
  }

  static int allocationSize([Uint8List? value]) {
    if (value == null) {
      return 1;
    }
    return FfiConverterUint8List.allocationSize(value) + 1;
  }

  static RustBuffer lower(Uint8List? value) {
    if (value == null) {
      return toRustBuffer(Uint8List.fromList([0]));
    }
    final length = FfiConverterOptionalUint8List.allocationSize(value);
    final buf = Uint8List(length);
    FfiConverterOptionalUint8List.write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(Uint8List? value, Uint8List buf) {
    if (value == null) {
      buf[0] = 0;
      return 1;
    }
    buf[0] = 1;
    return FfiConverterUint8List.write(
          value,
          Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
        ) +
        1;
  }
}

class FfiConverterOptionalVideoGrants {
  static VideoGrants? lift(RustBuffer buf) {
    return FfiConverterOptionalVideoGrants.read(buf.asUint8List()).value;
  }

  static LiftRetVal<VideoGrants?> read(Uint8List buf) {
    if (ByteData.view(buf.buffer, buf.offsetInBytes).getInt8(0) == 0) {
      return LiftRetVal(null, 1);
    }
    final result = FfiConverterVideoGrants.read(
      Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
    );
    return LiftRetVal<VideoGrants?>(result.value, result.bytesRead + 1);
  }

  static int allocationSize([VideoGrants? value]) {
    if (value == null) {
      return 1;
    }
    return FfiConverterVideoGrants.allocationSize(value) + 1;
  }

  static RustBuffer lower(VideoGrants? value) {
    if (value == null) {
      return toRustBuffer(Uint8List.fromList([0]));
    }
    final length = FfiConverterOptionalVideoGrants.allocationSize(value);
    final buf = Uint8List(length);
    FfiConverterOptionalVideoGrants.write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(VideoGrants? value, Uint8List buf) {
    if (value == null) {
      buf[0] = 0;
      return 1;
    }
    buf[0] = 1;
    return FfiConverterVideoGrants.write(
          value,
          Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
        ) +
        1;
  }
}

class FfiConverterSequenceBytes {
  static List<Bytes> lift(RustBuffer buf) {
    return FfiConverterSequenceBytes.read(buf.asUint8List()).value;
  }

  static LiftRetVal<List<Bytes>> read(Uint8List buf) {
    List<Bytes> res = [];
    final length = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    int offset = buf.offsetInBytes + 4;
    for (var i = 0; i < length; i++) {
      final ret = FfiConverterBytes.read(Uint8List.view(buf.buffer, offset));
      offset += ret.bytesRead;
      res.add(ret.value);
    }
    return LiftRetVal(res, offset - buf.offsetInBytes);
  }

  static int write(List<Bytes> value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, value.length);
    int offset = buf.offsetInBytes + 4;
    for (var i = 0; i < value.length; i++) {
      offset += FfiConverterBytes.write(
        value[i],
        Uint8List.view(buf.buffer, offset),
      );
    }
    return offset - buf.offsetInBytes;
  }

  static int allocationSize(List<Bytes> value) {
    return value
            .map((l) => FfiConverterBytes.allocationSize(l))
            .fold(0, (a, b) => a + b) +
        4;
  }

  static RustBuffer lower(List<Bytes> value) {
    final buf = Uint8List(allocationSize(value));
    write(value, buf);
    return toRustBuffer(buf);
  }
}

class FfiConverterSequenceClientCapability {
  static List<ClientCapability> lift(RustBuffer buf) {
    return FfiConverterSequenceClientCapability.read(buf.asUint8List()).value;
  }

  static LiftRetVal<List<ClientCapability>> read(Uint8List buf) {
    List<ClientCapability> res = [];
    final length = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    int offset = buf.offsetInBytes + 4;
    for (var i = 0; i < length; i++) {
      final ret = FfiConverterClientCapability.read(
        Uint8List.view(buf.buffer, offset),
      );
      offset += ret.bytesRead;
      res.add(ret.value);
    }
    return LiftRetVal(res, offset - buf.offsetInBytes);
  }

  static int write(List<ClientCapability> value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, value.length);
    int offset = buf.offsetInBytes + 4;
    for (var i = 0; i < value.length; i++) {
      offset += FfiConverterClientCapability.write(
        value[i],
        Uint8List.view(buf.buffer, offset),
      );
    }
    return offset - buf.offsetInBytes;
  }

  static int allocationSize(List<ClientCapability> value) {
    return value
            .map((l) => FfiConverterClientCapability.allocationSize(l))
            .fold(0, (a, b) => a + b) +
        4;
  }

  static RustBuffer lower(List<ClientCapability> value) {
    final buf = Uint8List(allocationSize(value));
    write(value, buf);
    return toRustBuffer(buf);
  }
}

class FfiConverterSequenceRoomAgentDispatch {
  static List<RoomAgentDispatch> lift(RustBuffer buf) {
    return FfiConverterSequenceRoomAgentDispatch.read(buf.asUint8List()).value;
  }

  static LiftRetVal<List<RoomAgentDispatch>> read(Uint8List buf) {
    List<RoomAgentDispatch> res = [];
    final length = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    int offset = buf.offsetInBytes + 4;
    for (var i = 0; i < length; i++) {
      final ret = FfiConverterRoomAgentDispatch.read(
        Uint8List.view(buf.buffer, offset),
      );
      offset += ret.bytesRead;
      res.add(ret.value);
    }
    return LiftRetVal(res, offset - buf.offsetInBytes);
  }

  static int write(List<RoomAgentDispatch> value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, value.length);
    int offset = buf.offsetInBytes + 4;
    for (var i = 0; i < value.length; i++) {
      offset += FfiConverterRoomAgentDispatch.write(
        value[i],
        Uint8List.view(buf.buffer, offset),
      );
    }
    return offset - buf.offsetInBytes;
  }

  static int allocationSize(List<RoomAgentDispatch> value) {
    return value
            .map((l) => FfiConverterRoomAgentDispatch.allocationSize(l))
            .fold(0, (a, b) => a + b) +
        4;
  }

  static RustBuffer lower(List<RoomAgentDispatch> value) {
    final buf = Uint8List(allocationSize(value));
    write(value, buf);
    return toRustBuffer(buf);
  }
}

class FfiConverterSequenceRtcStat {
  static List<RtcStat> lift(RustBuffer buf) {
    return FfiConverterSequenceRtcStat.read(buf.asUint8List()).value;
  }

  static LiftRetVal<List<RtcStat>> read(Uint8List buf) {
    List<RtcStat> res = [];
    final length = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    int offset = buf.offsetInBytes + 4;
    for (var i = 0; i < length; i++) {
      final ret = FfiConverterRtcStat.read(Uint8List.view(buf.buffer, offset));
      offset += ret.bytesRead;
      res.add(ret.value);
    }
    return LiftRetVal(res, offset - buf.offsetInBytes);
  }

  static int write(List<RtcStat> value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, value.length);
    int offset = buf.offsetInBytes + 4;
    for (var i = 0; i < value.length; i++) {
      offset += FfiConverterRtcStat.write(
        value[i],
        Uint8List.view(buf.buffer, offset),
      );
    }
    return offset - buf.offsetInBytes;
  }

  static int allocationSize(List<RtcStat> value) {
    return value
            .map((l) => FfiConverterRtcStat.allocationSize(l))
            .fold(0, (a, b) => a + b) +
        4;
  }

  static RustBuffer lower(List<RtcStat> value) {
    final buf = Uint8List(allocationSize(value));
    write(value, buf);
    return toRustBuffer(buf);
  }
}

class FfiConverterSequenceString {
  static List<String> lift(RustBuffer buf) {
    return FfiConverterSequenceString.read(buf.asUint8List()).value;
  }

  static LiftRetVal<List<String>> read(Uint8List buf) {
    List<String> res = [];
    final length = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    int offset = buf.offsetInBytes + 4;
    for (var i = 0; i < length; i++) {
      final ret = FfiConverterString.read(Uint8List.view(buf.buffer, offset));
      offset += ret.bytesRead;
      res.add(ret.value);
    }
    return LiftRetVal(res, offset - buf.offsetInBytes);
  }

  static int write(List<String> value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, value.length);
    int offset = buf.offsetInBytes + 4;
    for (var i = 0; i < value.length; i++) {
      offset += FfiConverterString.write(
        value[i],
        Uint8List.view(buf.buffer, offset),
      );
    }
    return offset - buf.offsetInBytes;
  }

  static int allocationSize(List<String> value) {
    return value
            .map((l) => FfiConverterString.allocationSize(l))
            .fold(0, (a, b) => a + b) +
        4;
  }

  static RustBuffer lower(List<String> value) {
    final buf = Uint8List(allocationSize(value));
    write(value, buf);
    return toRustBuffer(buf);
  }
}

class FfiConverterSequenceTelemetryInstrument {
  static List<TelemetryInstrument> lift(RustBuffer buf) {
    return FfiConverterSequenceTelemetryInstrument.read(buf.asUint8List())
        .value;
  }

  static LiftRetVal<List<TelemetryInstrument>> read(Uint8List buf) {
    List<TelemetryInstrument> res = [];
    final length = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    int offset = buf.offsetInBytes + 4;
    for (var i = 0; i < length; i++) {
      final ret = FfiConverterCallbackInterfaceTelemetryInstrument.read(
        Uint8List.view(buf.buffer, offset),
      );
      offset += ret.bytesRead;
      res.add(ret.value);
    }
    return LiftRetVal(res, offset - buf.offsetInBytes);
  }

  static int write(List<TelemetryInstrument> value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, value.length);
    int offset = buf.offsetInBytes + 4;
    for (var i = 0; i < value.length; i++) {
      offset += FfiConverterCallbackInterfaceTelemetryInstrument.write(
        value[i],
        Uint8List.view(buf.buffer, offset),
      );
    }
    return offset - buf.offsetInBytes;
  }

  static int allocationSize(List<TelemetryInstrument> value) {
    return value
            .map(
              (l) =>
                  FfiConverterCallbackInterfaceTelemetryInstrument.allocationSize(
                    l,
                  ),
            )
            .fold(0, (a, b) => a + b) +
        4;
  }

  static RustBuffer lower(List<TelemetryInstrument> value) {
    final buf = Uint8List(allocationSize(value));
    write(value, buf);
    return toRustBuffer(buf);
  }
}

class FfiConverterUInt16 {
  static int lift(int value) => value;
  static LiftRetVal<int> read(Uint8List buf) {
    return LiftRetVal(buf.buffer.asByteData(buf.offsetInBytes).getUint16(0), 2);
  }

  static int lower(int value) {
    if (value < 0 || value > 65535) {
      throw ArgumentError("Value out of range for u16: " + value.toString());
    }
    return value;
  }

  static int allocationSize([int value = 0]) {
    return 2;
  }

  static int write(int value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setUint16(0, lower(value));
    return 2;
  }
}

class FfiConverterUInt32 {
  static int lift(int value) => value;
  static LiftRetVal<int> read(Uint8List buf) {
    return LiftRetVal(buf.buffer.asByteData(buf.offsetInBytes).getUint32(0), 4);
  }

  static int lower(int value) {
    if (value < 0 || value > 4294967295) {
      throw ArgumentError("Value out of range for u32: " + value.toString());
    }
    return value;
  }

  static int allocationSize([int value = 0]) {
    return 4;
  }

  static int write(int value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setUint32(0, lower(value));
    return 4;
  }
}

class FfiConverterUInt64 {
  static int lift(int value) => value;
  static LiftRetVal<int> read(Uint8List buf) {
    return LiftRetVal(buf.buffer.asByteData(buf.offsetInBytes).getUint64(0), 8);
  }

  static int lower(int value) {
    if (value < 0) {
      throw ArgumentError("Value out of range for u64: " + value.toString());
    }
    return value;
  }

  static int allocationSize([int value = 0]) {
    return 8;
  }

  static int write(int value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setUint64(0, lower(value));
    return 8;
  }
}

class FfiConverterUint8List {
  static Uint8List lift(RustBuffer value) {
    return FfiConverterUint8List.read(value.asUint8List()).value;
  }

  static LiftRetVal<Uint8List> read(Uint8List buf) {
    final length = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    final bytes = Uint8List.fromList(
      Uint8List.view(buf.buffer, buf.offsetInBytes + 4, length),
    );
    return LiftRetVal(bytes, length + 4);
  }

  static RustBuffer lower(Uint8List value) {
    final buf = Uint8List(allocationSize(value));
    write(value, buf);
    return toRustBuffer(buf);
  }

  static int allocationSize([Uint8List? value]) {
    if (value == null) {
      return 4;
    }
    return 4 + value.length;
  }

  static int write(Uint8List value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, value.length);
    buf.setRange(4, 4 + value.length, value);
    return 4 + value.length;
  }
}

const _uniffiAssetId = "package:livekit_ffi/uniffi:livekit_ffi";
String buildVersion() {
  return rustCallWithLifter(
    (status) => uniffi_livekit_ffi_fn_func_build_version(status),
    FfiConverterString.lift,
    null,
  );
}

Claims tokenClaimsFromUnverified({required String token}) {
  return rustCallWithLifter(
    (status) => uniffi_livekit_ffi_fn_func_token_claims_from_unverified(
      FfiConverterString.lower(token),
      status,
    ),
    FfiConverterClaims.lift,
    accessTokenExceptionErrorHandler,
  );
}

String tokenGenerate({
  required TokenOptions options,
  required ApiCredentials? credentials,
}) {
  return rustCallWithLifter(
    (status) => uniffi_livekit_ffi_fn_func_token_generate(
      FfiConverterTokenOptions.lower(options),
      FfiConverterOptionalApiCredentials.lower(credentials),
      status,
    ),
    FfiConverterString.lift,
    accessTokenExceptionErrorHandler,
  );
}

Claims tokenVerify({
  required String token,
  required ApiCredentials? credentials,
}) {
  return rustCallWithLifter(
    (status) => uniffi_livekit_ffi_fn_func_token_verify(
      FfiConverterString.lower(token),
      FfiConverterOptionalApiCredentials.lower(credentials),
      status,
    ),
    FfiConverterClaims.lift,
    accessTokenExceptionErrorHandler,
  );
}

PolledIncomingDataStreamManager polledIncomingDataStreamManager({
  required int? maxPayloadByteLength,
}) {
  return rustCallWithLifter(
    (status) => uniffi_livekit_ffi_fn_func_polled_incoming_data_stream_manager(
      FfiConverterOptionalUInt64.lower(maxPayloadByteLength),
      status,
    ),
    FfiConverterPolledIncomingDataStreamManager.lift,
    null,
  );
}

PolledOutgoingDataStreamManager polledOutgoingDataStreamManager({
  required RemoteParticipantRegistryDelegate registry,
}) {
  return rustCallWithLifter(
    (status) => uniffi_livekit_ffi_fn_func_polled_outgoing_data_stream_manager(
      FfiConverterCallbackInterfaceRemoteParticipantRegistryDelegate.lower(
        registry,
      ),
      status,
    ),
    FfiConverterPolledOutgoingDataStreamManager.lift,
    null,
  );
}

void logForwardBootstrap({required LogForwardFilter level}) {
  return rustCall((status) {
    uniffi_livekit_ffi_fn_func_log_forward_bootstrap(
      FfiConverterLogForwardFilter.lower(level),
      status,
    );
  }, null);
}

Future<LogForwardEntry?> logForwardReceive() {
  return uniffiRustCallAsync(
    () => uniffi_livekit_ffi_fn_func_log_forward_receive(),
    ffi_livekit_ffi_rust_future_poll_rust_buffer,
    ffi_livekit_ffi_rust_future_complete_rust_buffer,
    ffi_livekit_ffi_rust_future_free_rust_buffer,
    FfiConverterOptionalLogForwardEntry.lift,
    null,
  );
}

Future<SignalSessionConnected> connectSignalSession({
  required String url,
  required String token,
  required SignalOptions options,
  required Uint8List? publisherOffer,
}) {
  return uniffiRustCallAsync(
    () => uniffi_livekit_ffi_fn_func_connect_signal_session(
      FfiConverterString.lower(url),
      FfiConverterString.lower(token),
      FfiConverterSignalOptions.lower(options),
      FfiConverterOptionalUint8List.lower(publisherOffer),
    ),
    ffi_livekit_ffi_rust_future_poll_rust_buffer,
    ffi_livekit_ffi_rust_future_complete_rust_buffer,
    ffi_livekit_ffi_rust_future_free_rust_buffer,
    FfiConverterSignalSessionConnected.lift,
    signalExceptionErrorHandler,
  );
}

void telemetryConfigure({
  required TelemetryConfig config,
  required TelemetryTransport? transport,
  required List<TelemetryInstrument> instruments,
}) {
  return rustCall((status) {
    uniffi_livekit_ffi_fn_func_telemetry_configure(
      FfiConverterTelemetryConfig.lower(config),
      FfiConverterOptionalTelemetryTransport.lower(transport),
      FfiConverterSequenceTelemetryInstrument.lower(instruments),
      status,
    );
  }, telemetryExceptionErrorHandler);
}

TelemetryExportQueue telemetryConfigurePulled({
  required TelemetryConfig config,
  required List<TelemetryInstrument> instruments,
}) {
  return rustCallWithLifter(
    (status) => uniffi_livekit_ffi_fn_func_telemetry_configure_pulled(
      FfiConverterTelemetryConfig.lower(config),
      FfiConverterSequenceTelemetryInstrument.lower(instruments),
      status,
    ),
    FfiConverterTelemetryExportQueue.lift,
    telemetryExceptionErrorHandler,
  );
}

void telemetryDeviceEvent({required DeviceEvent event}) {
  return rustCall((status) {
    uniffi_livekit_ffi_fn_func_telemetry_device_event(
      FfiConverterDeviceEvent.lower(event),
      status,
    );
  }, null);
}

String telemetryDiagnostics() {
  return rustCallWithLifter(
    (status) => uniffi_livekit_ffi_fn_func_telemetry_diagnostics(status),
    FfiConverterString.lift,
    null,
  );
}

void telemetryDisable() {
  return rustCall((status) {
    uniffi_livekit_ffi_fn_func_telemetry_disable(status);
  }, null);
}

DisconnectReason telemetryDisconnectReason({required int proto}) {
  return rustCallWithLifter(
    (status) => uniffi_livekit_ffi_fn_func_telemetry_disconnect_reason(
      FfiConverterInt32.lower(proto),
      status,
    ),
    FfiConverterDisconnectReason.lift,
    null,
  );
}

void telemetryEmit({required TelemetryEvent event}) {
  return rustCall((status) {
    uniffi_livekit_ffi_fn_func_telemetry_emit(
      FfiConverterTelemetryEvent.lower(event),
      status,
    );
  }, null);
}

Future<void> telemetryFlush() {
  return uniffiRustCallAsync(
    () => uniffi_livekit_ffi_fn_func_telemetry_flush(),
    ffi_livekit_ffi_rust_future_poll_void,
    ffi_livekit_ffi_rust_future_complete_void,
    ffi_livekit_ffi_rust_future_free_void,
    (_) {},
    null,
  );
}

bool telemetryIsDisabled() {
  return rustCallWithLifter(
    (status) => uniffi_livekit_ffi_fn_func_telemetry_is_disabled(status),
    FfiConverterBool.lift,
    null,
  );
}

void telemetryLog({required LogRecord record}) {
  return rustCall((status) {
    uniffi_livekit_ffi_fn_func_telemetry_log(
      FfiConverterLogRecord.lower(record),
      status,
    );
  }, null);
}

TelemetryReconnectReason telemetryReconnectReason({required int proto}) {
  return rustCallWithLifter(
    (status) => uniffi_livekit_ffi_fn_func_telemetry_reconnect_reason(
      FfiConverterInt32.lower(proto),
      status,
    ),
    FfiConverterTelemetryReconnectReason.lift,
    null,
  );
}

TelemetryScope? telemetryScope() {
  return rustCallWithLifter(
    (status) => uniffi_livekit_ffi_fn_func_telemetry_scope(status),
    FfiConverterOptionalTelemetryScope.lift,
    null,
  );
}

void telemetrySetAttribute({
  required String key,
  required AttributeValue? value,
}) {
  return rustCall((status) {
    uniffi_livekit_ffi_fn_func_telemetry_set_attribute(
      FfiConverterString.lower(key),
      FfiConverterOptionalAttributeValue.lower(value),
      status,
    );
  }, null);
}

void telemetrySetDeviceState({required DeviceState state}) {
  return rustCall((status) {
    uniffi_livekit_ffi_fn_func_telemetry_set_device_state(
      FfiConverterDeviceState.lower(state),
      status,
    );
  }, null);
}

Future<void> telemetryShutdown() {
  return uniffiRustCallAsync(
    () => uniffi_livekit_ffi_fn_func_telemetry_shutdown(),
    ffi_livekit_ffi_rust_future_poll_void,
    ffi_livekit_ffi_rust_future_complete_void,
    ffi_livekit_ffi_rust_future_free_void,
    (_) {},
    null,
  );
}

TelemetryStats? telemetryStats() {
  return rustCallWithLifter(
    (status) => uniffi_livekit_ffi_fn_func_telemetry_stats(status),
    FfiConverterOptionalTelemetryStats.lift,
    null,
  );
}

@Native<Pointer<Void> Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void> uniffi_livekit_ffi_fn_clone_bytestreamreader(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_free_bytestreamreader(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_method_bytestreamreader_close(
  Pointer<Void> ptr,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<RustBuffer Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external RustBuffer uniffi_livekit_ffi_fn_method_bytestreamreader_info(
  Pointer<Void> ptr,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Pointer<Void> Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external Pointer<Void> uniffi_livekit_ffi_fn_method_bytestreamreader_next(
  Pointer<Void> ptr,
);

@Native<Pointer<Void> Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external Pointer<Void>
uniffi_livekit_ffi_fn_method_bytestreamreader_next_progress(Pointer<Void> ptr);

@Native<Pointer<Void> Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external Pointer<Void> uniffi_livekit_ffi_fn_method_bytestreamreader_read_all(
  Pointer<Void> ptr,
);

@Native<Pointer<Void> Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void> uniffi_livekit_ffi_fn_clone_incomingdatastreammanager(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_free_incomingdatastreammanager(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<
  Pointer<Void> Function(Pointer<Void>, RustBuffer, Pointer<RustCallStatus>)
>(assetId: _uniffiAssetId)
external Pointer<Void>
uniffi_livekit_ffi_fn_constructor_incomingdatastreammanager_new(
  Pointer<Void> delegate,
  RustBuffer max_payload_byte_length,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void
uniffi_livekit_ffi_fn_method_incomingdatastreammanager_abort_all_streams(
  Pointer<Void> ptr,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, RustBuffer, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void
uniffi_livekit_ffi_fn_method_incomingdatastreammanager_abort_streams_from(
  Pointer<Void> ptr,
  RustBuffer identity,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<
  Void Function(Pointer<Void>, RustBuffer, RustBuffer, Pointer<RustCallStatus>)
>(assetId: _uniffiAssetId)
external void
uniffi_livekit_ffi_fn_method_incomingdatastreammanager_handle_packet_received(
  Pointer<Void> ptr,
  RustBuffer packet,
  RustBuffer encryption_type,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Pointer<Void> Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external Pointer<Void>
uniffi_livekit_ffi_fn_method_incomingdatastreammanager_open_stream_count(
  Pointer<Void> ptr,
);

@Native<Pointer<Void> Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void>
uniffi_livekit_ffi_fn_clone_incomingdatastreammanagerdelegate(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_free_incomingdatastreammanagerdelegate(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<
  Void Function(
    Pointer<UniffiVTableCallbackInterfaceIncomingDataStreamManagerDelegate>,
  )
>(assetId: _uniffiAssetId)
external void
uniffi_livekit_ffi_fn_init_callback_vtable_incomingdatastreammanagerdelegate(
  Pointer<UniffiVTableCallbackInterfaceIncomingDataStreamManagerDelegate>
  vtable,
);

@Native<
  Void Function(
    Pointer<Void>,
    Pointer<Void>,
    RustBuffer,
    Pointer<RustCallStatus>,
  )
>(assetId: _uniffiAssetId)
external void
uniffi_livekit_ffi_fn_method_incomingdatastreammanagerdelegate_on_byte_stream_opened(
  Pointer<Void> ptr,
  Pointer<Void> reader,
  RustBuffer identity,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<
  Void Function(
    Pointer<Void>,
    Pointer<Void>,
    RustBuffer,
    Pointer<RustCallStatus>,
  )
>(assetId: _uniffiAssetId)
external void
uniffi_livekit_ffi_fn_method_incomingdatastreammanagerdelegate_on_text_stream_opened(
  Pointer<Void> ptr,
  Pointer<Void> reader,
  RustBuffer identity,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<
  Void Function(Pointer<Void>, RustBuffer, RustBuffer, Pointer<RustCallStatus>)
>(assetId: _uniffiAssetId)
external void
uniffi_livekit_ffi_fn_method_incomingdatastreammanagerdelegate_on_stream_closed(
  Pointer<Void> ptr,
  RustBuffer stream_id,
  RustBuffer identity,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Pointer<Void> Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void> uniffi_livekit_ffi_fn_clone_textstreamreader(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_free_textstreamreader(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_method_textstreamreader_close(
  Pointer<Void> ptr,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<RustBuffer Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external RustBuffer uniffi_livekit_ffi_fn_method_textstreamreader_info(
  Pointer<Void> ptr,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Pointer<Void> Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external Pointer<Void> uniffi_livekit_ffi_fn_method_textstreamreader_next(
  Pointer<Void> ptr,
);

@Native<Pointer<Void> Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external Pointer<Void>
uniffi_livekit_ffi_fn_method_textstreamreader_next_progress(Pointer<Void> ptr);

@Native<Pointer<Void> Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external Pointer<Void> uniffi_livekit_ffi_fn_method_textstreamreader_read_all(
  Pointer<Void> ptr,
);

@Native<Pointer<Void> Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void> uniffi_livekit_ffi_fn_clone_bytestreamwriter(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_free_bytestreamwriter(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Pointer<Void> Function(Pointer<Void>, RustBuffer, RustBuffer)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void> uniffi_livekit_ffi_fn_method_bytestreamwriter_close(
  Pointer<Void> ptr,
  RustBuffer reason,
  RustBuffer attributes,
);

@Native<Pointer<Void> Function(Pointer<Void>, RustBuffer)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void>
uniffi_livekit_ffi_fn_method_bytestreamwriter_close_with_reason(
  Pointer<Void> ptr,
  RustBuffer reason,
);

@Native<RustBuffer Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external RustBuffer uniffi_livekit_ffi_fn_method_bytestreamwriter_info(
  Pointer<Void> ptr,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Pointer<Void> Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external Pointer<Void> uniffi_livekit_ffi_fn_method_bytestreamwriter_is_open(
  Pointer<Void> ptr,
);

@Native<Pointer<Void> Function(Pointer<Void>, RustBuffer)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void> uniffi_livekit_ffi_fn_method_bytestreamwriter_write(
  Pointer<Void> ptr,
  RustBuffer data,
);

@Native<Pointer<Void> Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void> uniffi_livekit_ffi_fn_clone_outgoingdatastreammanager(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_free_outgoingdatastreammanager(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<
  Pointer<Void> Function(Pointer<Void>, Pointer<Void>, Pointer<RustCallStatus>)
>(assetId: _uniffiAssetId)
external Pointer<Void>
uniffi_livekit_ffi_fn_constructor_outgoingdatastreammanager_new(
  Pointer<Void> delegate,
  Pointer<Void> registry,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Pointer<Void> Function(Pointer<Void>, RustBuffer, RustBuffer)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void>
uniffi_livekit_ffi_fn_method_outgoingdatastreammanager_send_bytes(
  Pointer<Void> ptr,
  RustBuffer data,
  RustBuffer options,
);

@Native<Pointer<Void> Function(Pointer<Void>, RustBuffer, RustBuffer)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void>
uniffi_livekit_ffi_fn_method_outgoingdatastreammanager_send_file(
  Pointer<Void> ptr,
  RustBuffer path,
  RustBuffer options,
);

@Native<Pointer<Void> Function(Pointer<Void>, RustBuffer, RustBuffer)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void>
uniffi_livekit_ffi_fn_method_outgoingdatastreammanager_send_text(
  Pointer<Void> ptr,
  RustBuffer text,
  RustBuffer options,
);

@Native<Pointer<Void> Function(Pointer<Void>, RustBuffer)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void>
uniffi_livekit_ffi_fn_method_outgoingdatastreammanager_stream_bytes(
  Pointer<Void> ptr,
  RustBuffer options,
);

@Native<Pointer<Void> Function(Pointer<Void>, RustBuffer)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void>
uniffi_livekit_ffi_fn_method_outgoingdatastreammanager_stream_text(
  Pointer<Void> ptr,
  RustBuffer options,
);

@Native<Pointer<Void> Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void>
uniffi_livekit_ffi_fn_clone_outgoingdatastreammanagerdelegate(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_free_outgoingdatastreammanagerdelegate(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<
  Void Function(
    Pointer<UniffiVTableCallbackInterfaceOutgoingDataStreamManagerDelegate>,
  )
>(assetId: _uniffiAssetId)
external void
uniffi_livekit_ffi_fn_init_callback_vtable_outgoingdatastreammanagerdelegate(
  Pointer<UniffiVTableCallbackInterfaceOutgoingDataStreamManagerDelegate>
  vtable,
);

@Native<Pointer<Void> Function(Pointer<Void>, RustBuffer)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void>
uniffi_livekit_ffi_fn_method_outgoingdatastreammanagerdelegate_on_packets_available(
  Pointer<Void> ptr,
  RustBuffer packets,
);

@Native<Pointer<Void> Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void>
uniffi_livekit_ffi_fn_clone_remoteparticipantregistrydelegate(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_free_remoteparticipantregistrydelegate(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<
  Void Function(
    Pointer<UniffiVTableCallbackInterfaceRemoteParticipantRegistryDelegate>,
  )
>(assetId: _uniffiAssetId)
external void
uniffi_livekit_ffi_fn_init_callback_vtable_remoteparticipantregistrydelegate(
  Pointer<UniffiVTableCallbackInterfaceRemoteParticipantRegistryDelegate>
  vtable,
);

@Native<Int32 Function(Pointer<Void>, RustBuffer, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external int
uniffi_livekit_ffi_fn_method_remoteparticipantregistrydelegate_remote_client_protocol(
  Pointer<Void> ptr,
  RustBuffer identity,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<
  RustBuffer Function(Pointer<Void>, RustBuffer, Pointer<RustCallStatus>)
>(assetId: _uniffiAssetId)
external RustBuffer
uniffi_livekit_ffi_fn_method_remoteparticipantregistrydelegate_remote_capabilities(
  Pointer<Void> ptr,
  RustBuffer identity,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<RustBuffer Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external RustBuffer
uniffi_livekit_ffi_fn_method_remoteparticipantregistrydelegate_remote_identities(
  Pointer<Void> ptr,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Pointer<Void> Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void> uniffi_livekit_ffi_fn_clone_streamprogressdelegate(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_free_streamprogressdelegate(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<
  Void Function(Pointer<UniffiVTableCallbackInterfaceStreamProgressDelegate>)
>(assetId: _uniffiAssetId)
external void uniffi_livekit_ffi_fn_init_callback_vtable_streamprogressdelegate(
  Pointer<UniffiVTableCallbackInterfaceStreamProgressDelegate> vtable,
);

@Native<Void Function(Pointer<Void>, RustBuffer, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_method_streamprogressdelegate_on_progress(
  Pointer<Void> ptr,
  RustBuffer progress,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Pointer<Void> Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void> uniffi_livekit_ffi_fn_clone_textstreamwriter(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_free_textstreamwriter(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Pointer<Void> Function(Pointer<Void>, RustBuffer, RustBuffer)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void> uniffi_livekit_ffi_fn_method_textstreamwriter_close(
  Pointer<Void> ptr,
  RustBuffer reason,
  RustBuffer attributes,
);

@Native<Pointer<Void> Function(Pointer<Void>, RustBuffer)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void>
uniffi_livekit_ffi_fn_method_textstreamwriter_close_with_reason(
  Pointer<Void> ptr,
  RustBuffer reason,
);

@Native<RustBuffer Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external RustBuffer uniffi_livekit_ffi_fn_method_textstreamwriter_info(
  Pointer<Void> ptr,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Pointer<Void> Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external Pointer<Void> uniffi_livekit_ffi_fn_method_textstreamwriter_is_open(
  Pointer<Void> ptr,
);

@Native<Pointer<Void> Function(Pointer<Void>, RustBuffer)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void> uniffi_livekit_ffi_fn_method_textstreamwriter_write(
  Pointer<Void> ptr,
  RustBuffer text,
);

@Native<Pointer<Void> Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void> uniffi_livekit_ffi_fn_clone_incomingstreamqueue(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_free_incomingstreamqueue(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_method_incomingstreamqueue_close(
  Pointer<Void> ptr,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Pointer<Void> Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external Pointer<Void>
uniffi_livekit_ffi_fn_method_incomingstreamqueue_next_closed_stream(
  Pointer<Void> ptr,
);

@Native<Pointer<Void> Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external Pointer<Void>
uniffi_livekit_ffi_fn_method_incomingstreamqueue_next_opened_stream(
  Pointer<Void> ptr,
);

@Native<Pointer<Void> Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void> uniffi_livekit_ffi_fn_clone_outgoingbatchack(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_free_outgoingbatchack(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_method_outgoingbatchack_complete(
  Pointer<Void> ptr,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, RustBuffer, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_method_outgoingbatchack_fail(
  Pointer<Void> ptr,
  RustBuffer reason,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Pointer<Void> Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void> uniffi_livekit_ffi_fn_clone_outgoingpacketqueue(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_free_outgoingpacketqueue(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_method_outgoingpacketqueue_close(
  Pointer<Void> ptr,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Pointer<Void> Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external Pointer<Void>
uniffi_livekit_ffi_fn_method_outgoingpacketqueue_next_batch(Pointer<Void> ptr);

@Native<Pointer<Void> Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void> uniffi_livekit_ffi_fn_clone_localdatatrackmanager(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_free_localdatatrackmanager(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<
  Pointer<Void> Function(Pointer<Void>, RustBuffer, Pointer<RustCallStatus>)
>(assetId: _uniffiAssetId)
external Pointer<Void>
uniffi_livekit_ffi_fn_constructor_localdatatrackmanager_new(
  Pointer<Void> delegate,
  RustBuffer encryption_provider,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, RustBuffer, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void
uniffi_livekit_ffi_fn_method_localdatatrackmanager_handle_sfu_publish_response(
  Pointer<Void> ptr,
  RustBuffer res,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, RustBuffer, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void
uniffi_livekit_ffi_fn_method_localdatatrackmanager_handle_sfu_request_response(
  Pointer<Void> ptr,
  RustBuffer res,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Pointer<Void> Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external Pointer<Void>
uniffi_livekit_ffi_fn_method_localdatatrackmanager_publish_responses_for_sync_state(
  Pointer<Void> ptr,
);

@Native<Pointer<Void> Function(Pointer<Void>, RustBuffer)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void>
uniffi_livekit_ffi_fn_method_localdatatrackmanager_publish_track(
  Pointer<Void> ptr,
  RustBuffer options,
);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void
uniffi_livekit_ffi_fn_method_localdatatrackmanager_republish_tracks(
  Pointer<Void> ptr,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Pointer<Void> Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void>
uniffi_livekit_ffi_fn_clone_localdatatrackmanagerdelegate(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_free_localdatatrackmanagerdelegate(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<
  Void Function(
    Pointer<UniffiVTableCallbackInterfaceLocalDataTrackManagerDelegate>,
  )
>(assetId: _uniffiAssetId)
external void
uniffi_livekit_ffi_fn_init_callback_vtable_localdatatrackmanagerdelegate(
  Pointer<UniffiVTableCallbackInterfaceLocalDataTrackManagerDelegate> vtable,
);

@Native<Void Function(Pointer<Void>, RustBuffer, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void
uniffi_livekit_ffi_fn_method_localdatatrackmanagerdelegate_on_signal_request(
  Pointer<Void> ptr,
  RustBuffer request,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, RustBuffer, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void
uniffi_livekit_ffi_fn_method_localdatatrackmanagerdelegate_on_packets_available(
  Pointer<Void> ptr,
  RustBuffer packets,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Pointer<Void> Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void> uniffi_livekit_ffi_fn_clone_remotedatatrackmanager(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_free_remotedatatrackmanager(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<
  Pointer<Void> Function(Pointer<Void>, RustBuffer, Pointer<RustCallStatus>)
>(assetId: _uniffiAssetId)
external Pointer<Void>
uniffi_livekit_ffi_fn_constructor_remotedatatrackmanager_new(
  Pointer<Void> delegate,
  RustBuffer decryption_provider,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, RustBuffer, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void
uniffi_livekit_ffi_fn_method_remotedatatrackmanager_handle_packet_received(
  Pointer<Void> ptr,
  RustBuffer packet,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, RustBuffer, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void
uniffi_livekit_ffi_fn_method_remotedatatrackmanager_handle_sfu_join_response(
  Pointer<Void> ptr,
  RustBuffer res,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<
  Void Function(Pointer<Void>, RustBuffer, RustBuffer, Pointer<RustCallStatus>)
>(assetId: _uniffiAssetId)
external void
uniffi_livekit_ffi_fn_method_remotedatatrackmanager_handle_sfu_participant_update(
  Pointer<Void> ptr,
  RustBuffer res,
  RustBuffer local_participant_identity,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, RustBuffer, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void
uniffi_livekit_ffi_fn_method_remotedatatrackmanager_handle_subscriber_handles(
  Pointer<Void> ptr,
  RustBuffer res,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void
uniffi_livekit_ffi_fn_method_remotedatatrackmanager_resend_subscription_updates(
  Pointer<Void> ptr,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Pointer<Void> Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void>
uniffi_livekit_ffi_fn_clone_remotedatatrackmanagerdelegate(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_free_remotedatatrackmanagerdelegate(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<
  Void Function(
    Pointer<UniffiVTableCallbackInterfaceRemoteDataTrackManagerDelegate>,
  )
>(assetId: _uniffiAssetId)
external void
uniffi_livekit_ffi_fn_init_callback_vtable_remotedatatrackmanagerdelegate(
  Pointer<UniffiVTableCallbackInterfaceRemoteDataTrackManagerDelegate> vtable,
);

@Native<Void Function(Pointer<Void>, RustBuffer, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void
uniffi_livekit_ffi_fn_method_remotedatatrackmanagerdelegate_on_signal_request(
  Pointer<Void> ptr,
  RustBuffer request,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void
uniffi_livekit_ffi_fn_method_remotedatatrackmanagerdelegate_on_track_published(
  Pointer<Void> ptr,
  Pointer<Void> track,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, RustBuffer, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void
uniffi_livekit_ffi_fn_method_remotedatatrackmanagerdelegate_on_track_unpublished(
  Pointer<Void> ptr,
  RustBuffer sid,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Pointer<Void> Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void> uniffi_livekit_ffi_fn_clone_signaleventqueue(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_free_signaleventqueue(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Pointer<Void> Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external Pointer<Void> uniffi_livekit_ffi_fn_method_signaleventqueue_next_event(
  Pointer<Void> ptr,
);

@Native<Pointer<Void> Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void> uniffi_livekit_ffi_fn_clone_signalsession(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_free_signalsession(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Pointer<Void> Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external Pointer<Void> uniffi_livekit_ffi_fn_method_signalsession_close(
  Pointer<Void> ptr,
);

@Native<Pointer<Void> Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external Pointer<Void> uniffi_livekit_ffi_fn_method_signalsession_is_connected(
  Pointer<Void> ptr,
);

@Native<Int8 Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external int
uniffi_livekit_ffi_fn_method_signalsession_is_single_pc_mode_active(
  Pointer<Void> ptr,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Uint32 Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external int uniffi_livekit_ffi_fn_method_signalsession_next_request_id(
  Pointer<Void> ptr,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Pointer<Void> Function(Pointer<Void>, RustBuffer)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void> uniffi_livekit_ffi_fn_method_signalsession_restart(
  Pointer<Void> ptr,
  RustBuffer reason,
);

@Native<Pointer<Void> Function(Pointer<Void>, RustBuffer)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void> uniffi_livekit_ffi_fn_method_signalsession_send(
  Pointer<Void> ptr,
  RustBuffer request,
);

@Native<Pointer<Void> Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external Pointer<Void>
uniffi_livekit_ffi_fn_method_signalsession_set_reconnected(Pointer<Void> ptr);

@Native<RustBuffer Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external RustBuffer uniffi_livekit_ffi_fn_method_signalsession_token(
  Pointer<Void> ptr,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Pointer<Void> Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void> uniffi_livekit_ffi_fn_clone_telemetryexportqueue(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_free_telemetryexportqueue(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<
  Void Function(Pointer<Void>, Uint64, RustBuffer, Pointer<RustCallStatus>)
>(assetId: _uniffiAssetId)
external void uniffi_livekit_ffi_fn_method_telemetryexportqueue_complete(
  Pointer<Void> ptr,
  int id,
  RustBuffer response,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<
  Void Function(Pointer<Void>, Uint64, RustBuffer, Pointer<RustCallStatus>)
>(assetId: _uniffiAssetId)
external void uniffi_livekit_ffi_fn_method_telemetryexportqueue_fail(
  Pointer<Void> ptr,
  int id,
  RustBuffer error,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_method_telemetryexportqueue_finish(
  Pointer<Void> ptr,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Pointer<Void> Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external Pointer<Void> uniffi_livekit_ffi_fn_method_telemetryexportqueue_next(
  Pointer<Void> ptr,
);

@Native<RustBuffer Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external RustBuffer uniffi_livekit_ffi_fn_method_telemetryexportqueue_try_next(
  Pointer<Void> ptr,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Pointer<Void> Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void> uniffi_livekit_ffi_fn_clone_telemetryscope(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_free_telemetryscope(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, RustBuffer, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_method_telemetryscope_disconnected(
  Pointer<Void> ptr,
  RustBuffer reason,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, RustBuffer, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_method_telemetryscope_emit(
  Pointer<Void> ptr,
  RustBuffer event,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<
  Void Function(Pointer<Void>, RustBuffer, RustBuffer, Pointer<RustCallStatus>)
>(assetId: _uniffiAssetId)
external void uniffi_livekit_ffi_fn_method_telemetryscope_emit_custom(
  Pointer<Void> ptr,
  RustBuffer name,
  RustBuffer attributes,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<
  Void Function(Pointer<Void>, RustBuffer, RustBuffer, Pointer<RustCallStatus>)
>(assetId: _uniffiAssetId)
external void uniffi_livekit_ffi_fn_method_telemetryscope_emit_custom_typed(
  Pointer<Void> ptr,
  RustBuffer name,
  RustBuffer attributes,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, RustBuffer, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_method_telemetryscope_log(
  Pointer<Void> ptr,
  RustBuffer record,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<
  Void Function(
    Pointer<Void>,
    RustBuffer,
    RustBuffer,
    RustBuffer,
    Pointer<RustCallStatus>,
  )
>(assetId: _uniffiAssetId)
external void uniffi_livekit_ffi_fn_method_telemetryscope_record_peer_stats(
  Pointer<Void> ptr,
  RustBuffer report,
  RustBuffer tracks,
  RustBuffer timestamp_ns,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<
  Void Function(
    Pointer<Void>,
    RustBuffer,
    RustBuffer,
    RustBuffer,
    RustBuffer,
    RustBuffer,
    Pointer<RustCallStatus>,
  )
>(assetId: _uniffiAssetId)
external void uniffi_livekit_ffi_fn_method_telemetryscope_record_stats_report(
  Pointer<Void> ptr,
  RustBuffer track_id,
  RustBuffer kind,
  RustBuffer direction,
  RustBuffer report,
  RustBuffer timestamp_ns,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<
  Void Function(Pointer<Void>, RustBuffer, RustBuffer, Pointer<RustCallStatus>)
>(assetId: _uniffiAssetId)
external void uniffi_livekit_ffi_fn_method_telemetryscope_set_attribute(
  Pointer<Void> ptr,
  RustBuffer key,
  RustBuffer value,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<
  Void Function(Pointer<Void>, RustBuffer, RustBuffer, Pointer<RustCallStatus>)
>(assetId: _uniffiAssetId)
external void uniffi_livekit_ffi_fn_method_telemetryscope_set_attribute_typed(
  Pointer<Void> ptr,
  RustBuffer key,
  RustBuffer value,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, RustBuffer, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_method_telemetryscope_set_room(
  Pointer<Void> ptr,
  RustBuffer room,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<
  Void Function(Pointer<Void>, RustBuffer, RustBuffer, Pointer<RustCallStatus>)
>(assetId: _uniffiAssetId)
external void uniffi_livekit_ffi_fn_method_telemetryscope_set_server(
  Pointer<Void> ptr,
  RustBuffer url,
  RustBuffer token,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<
  Pointer<Void> Function(
    Pointer<Void>,
    RustBuffer,
    RustBuffer,
    Pointer<RustCallStatus>,
  )
>(assetId: _uniffiAssetId)
external Pointer<Void> uniffi_livekit_ffi_fn_method_telemetryscope_start(
  Pointer<Void> ptr,
  RustBuffer name,
  RustBuffer parent,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Uint64 Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external int uniffi_livekit_ffi_fn_method_telemetryscope_stats_poll_interval_ms(
  Pointer<Void> ptr,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<
  Void Function(Pointer<Void>, RustBuffer, RustBuffer, Pointer<RustCallStatus>)
>(assetId: _uniffiAssetId)
external void uniffi_livekit_ffi_fn_method_telemetryscope_subscribe_failed(
  Pointer<Void> ptr,
  RustBuffer sid,
  RustBuffer error_type,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, RustBuffer, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_method_telemetryscope_subscribe_started(
  Pointer<Void> ptr,
  RustBuffer track,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, RustBuffer, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_method_telemetryscope_subscribed(
  Pointer<Void> ptr,
  RustBuffer track,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<RustBuffer Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external RustBuffer uniffi_livekit_ffi_fn_method_telemetryscope_trace_id(
  Pointer<Void> ptr,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, RustBuffer, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_method_telemetryscope_track_ended(
  Pointer<Void> ptr,
  RustBuffer sid,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Pointer<Void> Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void> uniffi_livekit_ffi_fn_clone_telemetryspan(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_free_telemetryspan(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_method_telemetryspan_cancel(
  Pointer<Void> ptr,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<RustBuffer Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external RustBuffer uniffi_livekit_ffi_fn_method_telemetryspan_context(
  Pointer<Void> ptr,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<RustBuffer Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external RustBuffer uniffi_livekit_ffi_fn_method_telemetryspan_describe(
  Pointer<Void> ptr,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<
  Void Function(Pointer<Void>, RustBuffer, RustBuffer, Pointer<RustCallStatus>)
>(assetId: _uniffiAssetId)
external void uniffi_livekit_ffi_fn_method_telemetryspan_end(
  Pointer<Void> ptr,
  RustBuffer outcome,
  RustBuffer error,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, RustBuffer, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_method_telemetryspan_fail(
  Pointer<Void> ptr,
  RustBuffer error,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Int8 Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external int uniffi_livekit_ffi_fn_method_telemetryspan_is_ended(
  Pointer<Void> ptr,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<
  Void Function(Pointer<Void>, RustBuffer, RustBuffer, Pointer<RustCallStatus>)
>(assetId: _uniffiAssetId)
external void uniffi_livekit_ffi_fn_method_telemetryspan_set_attribute(
  Pointer<Void> ptr,
  RustBuffer key,
  RustBuffer value,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, RustBuffer, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_method_telemetryspan_set_track(
  Pointer<Void> ptr,
  RustBuffer track,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, RustBuffer, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_method_telemetryspan_step(
  Pointer<Void> ptr,
  RustBuffer step,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Double Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external double uniffi_livekit_ffi_fn_method_telemetryspan_total_secs(
  Pointer<Void> ptr,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Pointer<Void> Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void> uniffi_livekit_ffi_fn_clone_localdatatrack(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_free_localdatatrack(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<RustBuffer Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external RustBuffer uniffi_livekit_ffi_fn_method_localdatatrack_info(
  Pointer<Void> ptr,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Int8 Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external int uniffi_livekit_ffi_fn_method_localdatatrack_is_published(
  Pointer<Void> ptr,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, RustBuffer, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_method_localdatatrack_try_push(
  Pointer<Void> ptr,
  RustBuffer frame,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_method_localdatatrack_unpublish(
  Pointer<Void> ptr,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Pointer<Void> Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external Pointer<Void>
uniffi_livekit_ffi_fn_method_localdatatrack_wait_for_unpublish(
  Pointer<Void> ptr,
);

@Native<Pointer<Void> Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void> uniffi_livekit_ffi_fn_clone_datatrackstream(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_free_datatrackstream(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_method_datatrackstream_close(
  Pointer<Void> ptr,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Pointer<Void> Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external Pointer<Void> uniffi_livekit_ffi_fn_method_datatrackstream_next(
  Pointer<Void> ptr,
);

@Native<Pointer<Void> Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void> uniffi_livekit_ffi_fn_clone_remotedatatrack(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_free_remotedatatrack(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<RustBuffer Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external RustBuffer uniffi_livekit_ffi_fn_method_remotedatatrack_info(
  Pointer<Void> ptr,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Int8 Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external int uniffi_livekit_ffi_fn_method_remotedatatrack_is_published(
  Pointer<Void> ptr,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<RustBuffer Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external RustBuffer
uniffi_livekit_ffi_fn_method_remotedatatrack_publisher_identity(
  Pointer<Void> ptr,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, RustBuffer, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_method_remotedatatrack_set_pipeline_options(
  Pointer<Void> ptr,
  RustBuffer options,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Pointer<Void> Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external Pointer<Void> uniffi_livekit_ffi_fn_method_remotedatatrack_subscribe(
  Pointer<Void> ptr,
);

@Native<Pointer<Void> Function(Pointer<Void>, RustBuffer)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void>
uniffi_livekit_ffi_fn_method_remotedatatrack_subscribe_with_options(
  Pointer<Void> ptr,
  RustBuffer options,
);

@Native<Pointer<Void> Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external Pointer<Void>
uniffi_livekit_ffi_fn_method_remotedatatrack_wait_for_unpublish(
  Pointer<Void> ptr,
);

@Native<RustBuffer Function(Pointer<RustCallStatus>)>(assetId: _uniffiAssetId)
external RustBuffer uniffi_livekit_ffi_fn_func_build_version(
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<RustBuffer Function(RustBuffer, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external RustBuffer uniffi_livekit_ffi_fn_func_token_claims_from_unverified(
  RustBuffer token,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<RustBuffer Function(RustBuffer, RustBuffer, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external RustBuffer uniffi_livekit_ffi_fn_func_token_generate(
  RustBuffer options,
  RustBuffer credentials,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<RustBuffer Function(RustBuffer, RustBuffer, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external RustBuffer uniffi_livekit_ffi_fn_func_token_verify(
  RustBuffer token,
  RustBuffer credentials,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<RustBuffer Function(RustBuffer, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external RustBuffer
uniffi_livekit_ffi_fn_func_polled_incoming_data_stream_manager(
  RustBuffer max_payload_byte_length,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<RustBuffer Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external RustBuffer
uniffi_livekit_ffi_fn_func_polled_outgoing_data_stream_manager(
  Pointer<Void> registry,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(RustBuffer, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_func_log_forward_bootstrap(
  RustBuffer level,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Pointer<Void> Function()>(assetId: _uniffiAssetId)
external Pointer<Void> uniffi_livekit_ffi_fn_func_log_forward_receive();

@Native<Pointer<Void> Function(RustBuffer, RustBuffer, RustBuffer, RustBuffer)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void> uniffi_livekit_ffi_fn_func_connect_signal_session(
  RustBuffer url,
  RustBuffer token,
  RustBuffer options,
  RustBuffer publisher_offer,
);

@Native<
  Void Function(RustBuffer, RustBuffer, RustBuffer, Pointer<RustCallStatus>)
>(assetId: _uniffiAssetId)
external void uniffi_livekit_ffi_fn_func_telemetry_configure(
  RustBuffer config,
  RustBuffer transport,
  RustBuffer instruments,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<
  Pointer<Void> Function(RustBuffer, RustBuffer, Pointer<RustCallStatus>)
>(assetId: _uniffiAssetId)
external Pointer<Void> uniffi_livekit_ffi_fn_func_telemetry_configure_pulled(
  RustBuffer config,
  RustBuffer instruments,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(RustBuffer, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_func_telemetry_device_event(
  RustBuffer event,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<RustBuffer Function(Pointer<RustCallStatus>)>(assetId: _uniffiAssetId)
external RustBuffer uniffi_livekit_ffi_fn_func_telemetry_diagnostics(
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<RustCallStatus>)>(assetId: _uniffiAssetId)
external void uniffi_livekit_ffi_fn_func_telemetry_disable(
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<RustBuffer Function(Int32, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external RustBuffer uniffi_livekit_ffi_fn_func_telemetry_disconnect_reason(
  int proto,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(RustBuffer, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_func_telemetry_emit(
  RustBuffer event,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Pointer<Void> Function()>(assetId: _uniffiAssetId)
external Pointer<Void> uniffi_livekit_ffi_fn_func_telemetry_flush();

@Native<Int8 Function(Pointer<RustCallStatus>)>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_fn_func_telemetry_is_disabled(
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(RustBuffer, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_func_telemetry_log(
  RustBuffer record,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<RustBuffer Function(Int32, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external RustBuffer uniffi_livekit_ffi_fn_func_telemetry_reconnect_reason(
  int proto,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<RustBuffer Function(Pointer<RustCallStatus>)>(assetId: _uniffiAssetId)
external RustBuffer uniffi_livekit_ffi_fn_func_telemetry_scope(
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(RustBuffer, RustBuffer, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_func_telemetry_set_attribute(
  RustBuffer key,
  RustBuffer value,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(RustBuffer, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_ffi_fn_func_telemetry_set_device_state(
  RustBuffer state,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Pointer<Void> Function()>(assetId: _uniffiAssetId)
external Pointer<Void> uniffi_livekit_ffi_fn_func_telemetry_shutdown();

@Native<RustBuffer Function(Pointer<RustCallStatus>)>(assetId: _uniffiAssetId)
external RustBuffer uniffi_livekit_ffi_fn_func_telemetry_stats(
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<
  Void Function(
    Pointer<Void>,
    Pointer<NativeFunction<UniffiRustFutureContinuationCallback>>,
    Pointer<Void>,
  )
>(assetId: _uniffiAssetId)
external void ffi_livekit_ffi_rust_future_poll_u8(
  Pointer<Void> handle,
  Pointer<NativeFunction<UniffiRustFutureContinuationCallback>> callback,
  Pointer<Void> callback_data,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_ffi_rust_future_cancel_u8(Pointer<Void> handle);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_ffi_rust_future_free_u8(Pointer<Void> handle);

@Native<Uint8 Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external int ffi_livekit_ffi_rust_future_complete_u8(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<
  Void Function(
    Pointer<Void>,
    Pointer<NativeFunction<UniffiRustFutureContinuationCallback>>,
    Pointer<Void>,
  )
>(assetId: _uniffiAssetId)
external void ffi_livekit_ffi_rust_future_poll_i8(
  Pointer<Void> handle,
  Pointer<NativeFunction<UniffiRustFutureContinuationCallback>> callback,
  Pointer<Void> callback_data,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_ffi_rust_future_cancel_i8(Pointer<Void> handle);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_ffi_rust_future_free_i8(Pointer<Void> handle);

@Native<Int8 Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external int ffi_livekit_ffi_rust_future_complete_i8(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<
  Void Function(
    Pointer<Void>,
    Pointer<NativeFunction<UniffiRustFutureContinuationCallback>>,
    Pointer<Void>,
  )
>(assetId: _uniffiAssetId)
external void ffi_livekit_ffi_rust_future_poll_u16(
  Pointer<Void> handle,
  Pointer<NativeFunction<UniffiRustFutureContinuationCallback>> callback,
  Pointer<Void> callback_data,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_ffi_rust_future_cancel_u16(Pointer<Void> handle);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_ffi_rust_future_free_u16(Pointer<Void> handle);

@Native<Uint16 Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external int ffi_livekit_ffi_rust_future_complete_u16(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<
  Void Function(
    Pointer<Void>,
    Pointer<NativeFunction<UniffiRustFutureContinuationCallback>>,
    Pointer<Void>,
  )
>(assetId: _uniffiAssetId)
external void ffi_livekit_ffi_rust_future_poll_i16(
  Pointer<Void> handle,
  Pointer<NativeFunction<UniffiRustFutureContinuationCallback>> callback,
  Pointer<Void> callback_data,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_ffi_rust_future_cancel_i16(Pointer<Void> handle);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_ffi_rust_future_free_i16(Pointer<Void> handle);

@Native<Int16 Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external int ffi_livekit_ffi_rust_future_complete_i16(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<
  Void Function(
    Pointer<Void>,
    Pointer<NativeFunction<UniffiRustFutureContinuationCallback>>,
    Pointer<Void>,
  )
>(assetId: _uniffiAssetId)
external void ffi_livekit_ffi_rust_future_poll_u32(
  Pointer<Void> handle,
  Pointer<NativeFunction<UniffiRustFutureContinuationCallback>> callback,
  Pointer<Void> callback_data,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_ffi_rust_future_cancel_u32(Pointer<Void> handle);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_ffi_rust_future_free_u32(Pointer<Void> handle);

@Native<Uint32 Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external int ffi_livekit_ffi_rust_future_complete_u32(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<
  Void Function(
    Pointer<Void>,
    Pointer<NativeFunction<UniffiRustFutureContinuationCallback>>,
    Pointer<Void>,
  )
>(assetId: _uniffiAssetId)
external void ffi_livekit_ffi_rust_future_poll_i32(
  Pointer<Void> handle,
  Pointer<NativeFunction<UniffiRustFutureContinuationCallback>> callback,
  Pointer<Void> callback_data,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_ffi_rust_future_cancel_i32(Pointer<Void> handle);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_ffi_rust_future_free_i32(Pointer<Void> handle);

@Native<Int32 Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external int ffi_livekit_ffi_rust_future_complete_i32(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<
  Void Function(
    Pointer<Void>,
    Pointer<NativeFunction<UniffiRustFutureContinuationCallback>>,
    Pointer<Void>,
  )
>(assetId: _uniffiAssetId)
external void ffi_livekit_ffi_rust_future_poll_u64(
  Pointer<Void> handle,
  Pointer<NativeFunction<UniffiRustFutureContinuationCallback>> callback,
  Pointer<Void> callback_data,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_ffi_rust_future_cancel_u64(Pointer<Void> handle);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_ffi_rust_future_free_u64(Pointer<Void> handle);

@Native<Uint64 Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external int ffi_livekit_ffi_rust_future_complete_u64(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<
  Void Function(
    Pointer<Void>,
    Pointer<NativeFunction<UniffiRustFutureContinuationCallback>>,
    Pointer<Void>,
  )
>(assetId: _uniffiAssetId)
external void ffi_livekit_ffi_rust_future_poll_i64(
  Pointer<Void> handle,
  Pointer<NativeFunction<UniffiRustFutureContinuationCallback>> callback,
  Pointer<Void> callback_data,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_ffi_rust_future_cancel_i64(Pointer<Void> handle);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_ffi_rust_future_free_i64(Pointer<Void> handle);

@Native<Int64 Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external int ffi_livekit_ffi_rust_future_complete_i64(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<
  Void Function(
    Pointer<Void>,
    Pointer<NativeFunction<UniffiRustFutureContinuationCallback>>,
    Pointer<Void>,
  )
>(assetId: _uniffiAssetId)
external void ffi_livekit_ffi_rust_future_poll_f32(
  Pointer<Void> handle,
  Pointer<NativeFunction<UniffiRustFutureContinuationCallback>> callback,
  Pointer<Void> callback_data,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_ffi_rust_future_cancel_f32(Pointer<Void> handle);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_ffi_rust_future_free_f32(Pointer<Void> handle);

@Native<Float Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external double ffi_livekit_ffi_rust_future_complete_f32(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<
  Void Function(
    Pointer<Void>,
    Pointer<NativeFunction<UniffiRustFutureContinuationCallback>>,
    Pointer<Void>,
  )
>(assetId: _uniffiAssetId)
external void ffi_livekit_ffi_rust_future_poll_f64(
  Pointer<Void> handle,
  Pointer<NativeFunction<UniffiRustFutureContinuationCallback>> callback,
  Pointer<Void> callback_data,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_ffi_rust_future_cancel_f64(Pointer<Void> handle);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_ffi_rust_future_free_f64(Pointer<Void> handle);

@Native<Double Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external double ffi_livekit_ffi_rust_future_complete_f64(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<
  Void Function(
    Pointer<Void>,
    Pointer<NativeFunction<UniffiRustFutureContinuationCallback>>,
    Pointer<Void>,
  )
>(assetId: _uniffiAssetId)
external void ffi_livekit_ffi_rust_future_poll_rust_buffer(
  Pointer<Void> handle,
  Pointer<NativeFunction<UniffiRustFutureContinuationCallback>> callback,
  Pointer<Void> callback_data,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_ffi_rust_future_cancel_rust_buffer(
  Pointer<Void> handle,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_ffi_rust_future_free_rust_buffer(
  Pointer<Void> handle,
);

@Native<RustBuffer Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external RustBuffer ffi_livekit_ffi_rust_future_complete_rust_buffer(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<
  Void Function(
    Pointer<Void>,
    Pointer<NativeFunction<UniffiRustFutureContinuationCallback>>,
    Pointer<Void>,
  )
>(assetId: _uniffiAssetId)
external void ffi_livekit_ffi_rust_future_poll_void(
  Pointer<Void> handle,
  Pointer<NativeFunction<UniffiRustFutureContinuationCallback>> callback,
  Pointer<Void> callback_data,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_ffi_rust_future_cancel_void(Pointer<Void> handle);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_ffi_rust_future_free_void(Pointer<Void> handle);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void ffi_livekit_ffi_rust_future_complete_void(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_func_build_version();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_func_token_claims_from_unverified();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_func_token_generate();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_func_token_verify();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_func_polled_incoming_data_stream_manager();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_func_polled_outgoing_data_stream_manager();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_func_log_forward_bootstrap();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_func_log_forward_receive();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_func_connect_signal_session();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_func_telemetry_configure();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_func_telemetry_configure_pulled();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_func_telemetry_device_event();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_func_telemetry_diagnostics();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_func_telemetry_disable();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_func_telemetry_disconnect_reason();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_func_telemetry_emit();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_func_telemetry_flush();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_func_telemetry_is_disabled();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_func_telemetry_log();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_func_telemetry_reconnect_reason();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_func_telemetry_scope();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_func_telemetry_set_attribute();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_func_telemetry_set_device_state();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_func_telemetry_shutdown();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_func_telemetry_stats();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_bytestreamreader_close();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_bytestreamreader_info();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_bytestreamreader_next();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_bytestreamreader_next_progress();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_bytestreamreader_read_all();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_incomingdatastreammanager_abort_all_streams();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_incomingdatastreammanager_abort_streams_from();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_incomingdatastreammanager_handle_packet_received();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_incomingdatastreammanager_open_stream_count();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_incomingdatastreammanagerdelegate_on_byte_stream_opened();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_incomingdatastreammanagerdelegate_on_text_stream_opened();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_incomingdatastreammanagerdelegate_on_stream_closed();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_textstreamreader_close();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_textstreamreader_info();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_textstreamreader_next();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_textstreamreader_next_progress();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_textstreamreader_read_all();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_bytestreamwriter_close();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_bytestreamwriter_close_with_reason();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_bytestreamwriter_info();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_bytestreamwriter_is_open();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_bytestreamwriter_write();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_outgoingdatastreammanager_send_bytes();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_outgoingdatastreammanager_send_file();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_outgoingdatastreammanager_send_text();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_outgoingdatastreammanager_stream_bytes();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_outgoingdatastreammanager_stream_text();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_outgoingdatastreammanagerdelegate_on_packets_available();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_remoteparticipantregistrydelegate_remote_client_protocol();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_remoteparticipantregistrydelegate_remote_capabilities();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_remoteparticipantregistrydelegate_remote_identities();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_streamprogressdelegate_on_progress();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_textstreamwriter_close();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_textstreamwriter_close_with_reason();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_textstreamwriter_info();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_textstreamwriter_is_open();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_textstreamwriter_write();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_incomingstreamqueue_close();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_incomingstreamqueue_next_closed_stream();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_incomingstreamqueue_next_opened_stream();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_outgoingbatchack_complete();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_outgoingbatchack_fail();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_outgoingpacketqueue_close();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_outgoingpacketqueue_next_batch();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_localdatatrackmanager_handle_sfu_publish_response();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_localdatatrackmanager_handle_sfu_request_response();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_localdatatrackmanager_publish_responses_for_sync_state();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_localdatatrackmanager_publish_track();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_localdatatrackmanager_republish_tracks();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_localdatatrackmanagerdelegate_on_signal_request();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_localdatatrackmanagerdelegate_on_packets_available();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_remotedatatrackmanager_handle_packet_received();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_remotedatatrackmanager_handle_sfu_join_response();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_remotedatatrackmanager_handle_sfu_participant_update();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_remotedatatrackmanager_handle_subscriber_handles();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_remotedatatrackmanager_resend_subscription_updates();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_remotedatatrackmanagerdelegate_on_signal_request();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_remotedatatrackmanagerdelegate_on_track_published();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_remotedatatrackmanagerdelegate_on_track_unpublished();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_signaleventqueue_next_event();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_signalsession_close();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_signalsession_is_connected();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_signalsession_is_single_pc_mode_active();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_signalsession_next_request_id();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_signalsession_restart();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_signalsession_send();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_signalsession_set_reconnected();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_signalsession_token();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_telemetryexportqueue_complete();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_telemetryexportqueue_fail();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_telemetryexportqueue_finish();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_telemetryexportqueue_next();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_telemetryexportqueue_try_next();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_telemetryscope_disconnected();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_telemetryscope_emit();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_telemetryscope_emit_custom();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_telemetryscope_emit_custom_typed();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_telemetryscope_log();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_telemetryscope_record_peer_stats();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_telemetryscope_record_stats_report();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_telemetryscope_set_attribute();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_telemetryscope_set_attribute_typed();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_telemetryscope_set_room();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_telemetryscope_set_server();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_telemetryscope_start();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_telemetryscope_stats_poll_interval_ms();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_telemetryscope_subscribe_failed();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_telemetryscope_subscribe_started();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_telemetryscope_subscribed();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_telemetryscope_trace_id();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_telemetryscope_track_ended();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_telemetryspan_cancel();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_telemetryspan_context();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_telemetryspan_describe();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_telemetryspan_end();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_telemetryspan_fail();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_telemetryspan_is_ended();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_telemetryspan_set_attribute();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_telemetryspan_set_track();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_telemetryspan_step();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_telemetryspan_total_secs();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_localdatatrack_info();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_localdatatrack_is_published();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_localdatatrack_try_push();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_localdatatrack_unpublish();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_localdatatrack_wait_for_unpublish();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_datatrackstream_close();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_datatrackstream_next();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_remotedatatrack_info();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_remotedatatrack_is_published();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_remotedatatrack_publisher_identity();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_remotedatatrack_set_pipeline_options();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_ffi_checksum_method_remotedatatrack_subscribe();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_remotedatatrack_subscribe_with_options();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_method_remotedatatrack_wait_for_unpublish();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_constructor_incomingdatastreammanager_new();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_constructor_outgoingdatastreammanager_new();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_constructor_localdatatrackmanager_new();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_ffi_checksum_constructor_remotedatatrackmanager_new();

@Native<Uint32 Function()>(assetId: _uniffiAssetId)
external int ffi_livekit_ffi_uniffi_contract_version();

void _checkApiVersion() {
  final bindingsVersion = 30;
  final scaffoldingVersion = ffi_livekit_ffi_uniffi_contract_version();
  if (bindingsVersion != scaffoldingVersion) {
    throw UniffiInternalError.panicked(
      "UniFFI contract version mismatch: bindings version \$bindingsVersion, scaffolding version \$scaffoldingVersion",
    );
  }
}

void _checkApiChecksums() {
  if (uniffi_livekit_ffi_checksum_func_build_version() != 47150) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_func_token_claims_from_unverified() !=
      15713) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_func_token_generate() != 17847) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_func_token_verify() != 46552) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_func_polled_incoming_data_stream_manager() !=
      17254) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_func_polled_outgoing_data_stream_manager() !=
      31857) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_func_log_forward_bootstrap() != 61245) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_func_log_forward_receive() != 7577) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_func_connect_signal_session() != 41195) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_func_telemetry_configure() != 41119) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_func_telemetry_configure_pulled() != 17591) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_func_telemetry_device_event() != 33721) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_func_telemetry_diagnostics() != 46360) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_func_telemetry_disable() != 30376) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_func_telemetry_disconnect_reason() != 15772) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_func_telemetry_emit() != 63210) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_func_telemetry_flush() != 929) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_func_telemetry_is_disabled() != 40492) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_func_telemetry_log() != 384) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_func_telemetry_reconnect_reason() != 25237) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_func_telemetry_scope() != 15360) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_func_telemetry_set_attribute() != 2407) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_func_telemetry_set_device_state() != 22387) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_func_telemetry_shutdown() != 7250) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_func_telemetry_stats() != 37490) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_bytestreamreader_close() != 35013) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_bytestreamreader_info() != 36998) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_bytestreamreader_next() != 17127) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_bytestreamreader_next_progress() !=
      50770) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_bytestreamreader_read_all() != 38480) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_incomingdatastreammanager_abort_all_streams() !=
      4371) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_incomingdatastreammanager_abort_streams_from() !=
      38161) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_incomingdatastreammanager_handle_packet_received() !=
      1794) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_incomingdatastreammanager_open_stream_count() !=
      9566) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_incomingdatastreammanagerdelegate_on_byte_stream_opened() !=
      9266) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_incomingdatastreammanagerdelegate_on_text_stream_opened() !=
      63363) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_incomingdatastreammanagerdelegate_on_stream_closed() !=
      16465) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_textstreamreader_close() != 2590) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_textstreamreader_info() != 3060) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_textstreamreader_next() != 53122) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_textstreamreader_next_progress() !=
      21672) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_textstreamreader_read_all() != 50865) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_bytestreamwriter_close() != 30568) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_bytestreamwriter_close_with_reason() !=
      31420) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_bytestreamwriter_info() != 44503) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_bytestreamwriter_is_open() != 15595) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_bytestreamwriter_write() != 54056) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_outgoingdatastreammanager_send_bytes() !=
      62457) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_outgoingdatastreammanager_send_file() !=
      8076) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_outgoingdatastreammanager_send_text() !=
      50626) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_outgoingdatastreammanager_stream_bytes() !=
      9777) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_outgoingdatastreammanager_stream_text() !=
      54773) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_outgoingdatastreammanagerdelegate_on_packets_available() !=
      15169) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_remoteparticipantregistrydelegate_remote_client_protocol() !=
      46239) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_remoteparticipantregistrydelegate_remote_capabilities() !=
      30170) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_remoteparticipantregistrydelegate_remote_identities() !=
      9949) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_streamprogressdelegate_on_progress() !=
      36437) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_textstreamwriter_close() != 49905) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_textstreamwriter_close_with_reason() !=
      39956) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_textstreamwriter_info() != 4252) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_textstreamwriter_is_open() != 58242) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_textstreamwriter_write() != 40008) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_incomingstreamqueue_close() != 9253) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_incomingstreamqueue_next_closed_stream() !=
      44106) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_incomingstreamqueue_next_opened_stream() !=
      34186) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_outgoingbatchack_complete() != 64568) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_outgoingbatchack_fail() != 12570) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_outgoingpacketqueue_close() != 45512) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_outgoingpacketqueue_next_batch() !=
      36839) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_localdatatrackmanager_handle_sfu_publish_response() !=
      39545) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_localdatatrackmanager_handle_sfu_request_response() !=
      52450) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_localdatatrackmanager_publish_responses_for_sync_state() !=
      16282) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_localdatatrackmanager_publish_track() !=
      62478) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_localdatatrackmanager_republish_tracks() !=
      40404) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_localdatatrackmanagerdelegate_on_signal_request() !=
      37851) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_localdatatrackmanagerdelegate_on_packets_available() !=
      55631) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_remotedatatrackmanager_handle_packet_received() !=
      29166) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_remotedatatrackmanager_handle_sfu_join_response() !=
      8551) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_remotedatatrackmanager_handle_sfu_participant_update() !=
      18907) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_remotedatatrackmanager_handle_subscriber_handles() !=
      59608) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_remotedatatrackmanager_resend_subscription_updates() !=
      40975) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_remotedatatrackmanagerdelegate_on_signal_request() !=
      20111) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_remotedatatrackmanagerdelegate_on_track_published() !=
      3956) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_remotedatatrackmanagerdelegate_on_track_unpublished() !=
      35485) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_signaleventqueue_next_event() !=
      5226) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_signalsession_close() != 55622) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_signalsession_is_connected() !=
      44000) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_signalsession_is_single_pc_mode_active() !=
      45751) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_signalsession_next_request_id() !=
      22887) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_signalsession_restart() != 37851) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_signalsession_send() != 18594) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_signalsession_set_reconnected() !=
      48044) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_signalsession_token() != 61772) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_telemetryexportqueue_complete() !=
      29969) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_telemetryexportqueue_fail() != 60767) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_telemetryexportqueue_finish() !=
      27908) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_telemetryexportqueue_next() != 63764) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_telemetryexportqueue_try_next() !=
      27050) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_telemetryscope_disconnected() !=
      41241) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_telemetryscope_emit() != 11531) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_telemetryscope_emit_custom() !=
      47267) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_telemetryscope_emit_custom_typed() !=
      16037) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_telemetryscope_log() != 19346) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_telemetryscope_record_peer_stats() !=
      19222) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_telemetryscope_record_stats_report() !=
      14068) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_telemetryscope_set_attribute() !=
      51038) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_telemetryscope_set_attribute_typed() !=
      54870) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_telemetryscope_set_room() != 38539) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_telemetryscope_set_server() != 62144) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_telemetryscope_start() != 39235) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_telemetryscope_stats_poll_interval_ms() !=
      28012) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_telemetryscope_subscribe_failed() !=
      34561) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_telemetryscope_subscribe_started() !=
      45599) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_telemetryscope_subscribed() != 8621) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_telemetryscope_trace_id() != 52068) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_telemetryscope_track_ended() != 2751) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_telemetryspan_cancel() != 38624) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_telemetryspan_context() != 7556) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_telemetryspan_describe() != 26812) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_telemetryspan_end() != 45380) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_telemetryspan_fail() != 48021) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_telemetryspan_is_ended() != 21652) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_telemetryspan_set_attribute() !=
      17489) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_telemetryspan_set_track() != 32279) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_telemetryspan_step() != 6797) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_telemetryspan_total_secs() != 27252) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_localdatatrack_info() != 63835) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_localdatatrack_is_published() !=
      64013) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_localdatatrack_try_push() != 33109) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_localdatatrack_unpublish() != 60358) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_localdatatrack_wait_for_unpublish() !=
      19943) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_datatrackstream_close() != 7243) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_datatrackstream_next() != 3503) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_remotedatatrack_info() != 40956) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_remotedatatrack_is_published() !=
      15025) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_remotedatatrack_publisher_identity() !=
      64796) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_remotedatatrack_set_pipeline_options() !=
      8653) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_remotedatatrack_subscribe() != 26519) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_remotedatatrack_subscribe_with_options() !=
      4478) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_method_remotedatatrack_wait_for_unpublish() !=
      12294) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_constructor_incomingdatastreammanager_new() !=
      34777) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_constructor_outgoingdatastreammanager_new() !=
      38588) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_constructor_localdatatrackmanager_new() !=
      18586) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_ffi_checksum_constructor_remotedatatrackmanager_new() !=
      47795) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
}

void ensureInitialized() {
  _checkApiVersion();
  _checkApiChecksums();
}

@Deprecated("Use ensureInitialized instead")
void initialize() {
  ensureInitialized();
}
