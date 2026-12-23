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

class DeviceState {
  final ThermalState thermal;
  final bool? lowPowerMode;
  final AppState appState;
  final MemoryPressure memory;
  final NetworkType network;
  final bool networkExpensive;
  final bool networkConstrained;
  final int? batteryLevel;
  final bool batteryCharging;
  DeviceState({
    required this.thermal,
    this.lowPowerMode = null,
    required this.appState,
    required this.memory,
    required this.network,
    this.networkExpensive = false,
    this.networkConstrained = false,
    this.batteryLevel = null,
    this.batteryCharging = false,
  });
}

class FfiConverterDeviceState {
  static DeviceState lift(RustBuffer buf) {
    return FfiConverterDeviceState.read(buf.asUint8List()).value;
  }

  static LiftRetVal<DeviceState> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final thermal_lifted = FfiConverterThermalState.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final thermal = thermal_lifted.value;
    new_offset += thermal_lifted.bytesRead;
    final lowPowerMode_lifted = FfiConverterOptionalBool.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final lowPowerMode = lowPowerMode_lifted.value;
    new_offset += lowPowerMode_lifted.bytesRead;
    final appState_lifted = FfiConverterAppState.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final appState = appState_lifted.value;
    new_offset += appState_lifted.bytesRead;
    final memory_lifted = FfiConverterMemoryPressure.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final memory = memory_lifted.value;
    new_offset += memory_lifted.bytesRead;
    final network_lifted = FfiConverterNetworkType.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final network = network_lifted.value;
    new_offset += network_lifted.bytesRead;
    final networkExpensive_lifted = FfiConverterBool.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final networkExpensive = networkExpensive_lifted.value;
    new_offset += networkExpensive_lifted.bytesRead;
    final networkConstrained_lifted = FfiConverterBool.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final networkConstrained = networkConstrained_lifted.value;
    new_offset += networkConstrained_lifted.bytesRead;
    final batteryLevel_lifted = FfiConverterOptionalUInt32.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final batteryLevel = batteryLevel_lifted.value;
    new_offset += batteryLevel_lifted.bytesRead;
    final batteryCharging_lifted = FfiConverterBool.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final batteryCharging = batteryCharging_lifted.value;
    new_offset += batteryCharging_lifted.bytesRead;
    return LiftRetVal(
      DeviceState(
        thermal: thermal,
        lowPowerMode: lowPowerMode,
        appState: appState,
        memory: memory,
        network: network,
        networkExpensive: networkExpensive,
        networkConstrained: networkConstrained,
        batteryLevel: batteryLevel,
        batteryCharging: batteryCharging,
      ),
      new_offset - buf.offsetInBytes,
    );
  }

  static RustBuffer lower(DeviceState value) {
    final total_length =
        FfiConverterThermalState.allocationSize(value.thermal) +
        FfiConverterOptionalBool.allocationSize(value.lowPowerMode) +
        FfiConverterAppState.allocationSize(value.appState) +
        FfiConverterMemoryPressure.allocationSize(value.memory) +
        FfiConverterNetworkType.allocationSize(value.network) +
        FfiConverterBool.allocationSize(value.networkExpensive) +
        FfiConverterBool.allocationSize(value.networkConstrained) +
        FfiConverterOptionalUInt32.allocationSize(value.batteryLevel) +
        FfiConverterBool.allocationSize(value.batteryCharging) +
        0;
    final buf = Uint8List(total_length);
    write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(DeviceState value, Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    new_offset += FfiConverterThermalState.write(
      value.thermal,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalBool.write(
      value.lowPowerMode,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterAppState.write(
      value.appState,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterMemoryPressure.write(
      value.memory,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterNetworkType.write(
      value.network,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterBool.write(
      value.networkExpensive,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterBool.write(
      value.networkConstrained,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalUInt32.write(
      value.batteryLevel,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterBool.write(
      value.batteryCharging,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset - buf.offsetInBytes;
  }

  static int allocationSize(DeviceState value) {
    return FfiConverterThermalState.allocationSize(value.thermal) +
        FfiConverterOptionalBool.allocationSize(value.lowPowerMode) +
        FfiConverterAppState.allocationSize(value.appState) +
        FfiConverterMemoryPressure.allocationSize(value.memory) +
        FfiConverterNetworkType.allocationSize(value.network) +
        FfiConverterBool.allocationSize(value.networkExpensive) +
        FfiConverterBool.allocationSize(value.networkConstrained) +
        FfiConverterOptionalUInt32.allocationSize(value.batteryLevel) +
        FfiConverterBool.allocationSize(value.batteryCharging) +
        0;
  }
}

class Attribute {
  final String key;
  final AttributeValue value;
  Attribute({required this.key, required this.value});
}

class FfiConverterAttribute {
  static Attribute lift(RustBuffer buf) {
    return FfiConverterAttribute.read(buf.asUint8List()).value;
  }

  static LiftRetVal<Attribute> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final key_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final key = key_lifted.value;
    new_offset += key_lifted.bytesRead;
    final value_lifted = FfiConverterAttributeValue.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final value = value_lifted.value;
    new_offset += value_lifted.bytesRead;
    return LiftRetVal(
      Attribute(key: key, value: value),
      new_offset - buf.offsetInBytes,
    );
  }

  static RustBuffer lower(Attribute value) {
    final total_length =
        FfiConverterString.allocationSize(value.key) +
        FfiConverterAttributeValue.allocationSize(value.value) +
        0;
    final buf = Uint8List(total_length);
    write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(Attribute value, Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    new_offset += FfiConverterString.write(
      value.key,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterAttributeValue.write(
      value.value,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset - buf.offsetInBytes;
  }

  static int allocationSize(Attribute value) {
    return FfiConverterString.allocationSize(value.key) +
        FfiConverterAttributeValue.allocationSize(value.value) +
        0;
  }
}

class LogRecord {
  final Severity severity;
  final LogSource source;
  final String body;
  final String? logger;
  final String? function;
  final String? file;
  final int? line;
  final int? timestampNs;
  final int? spanId;
  LogRecord({
    required this.severity,
    required this.source,
    required this.body,
    this.logger = null,
    this.function = null,
    this.file = null,
    this.line = null,
    this.timestampNs = null,
    this.spanId = null,
  });
}

class FfiConverterLogRecord {
  static LogRecord lift(RustBuffer buf) {
    return FfiConverterLogRecord.read(buf.asUint8List()).value;
  }

  static LiftRetVal<LogRecord> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final severity_lifted = FfiConverterSeverity.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final severity = severity_lifted.value;
    new_offset += severity_lifted.bytesRead;
    final source_lifted = FfiConverterLogSource.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final source = source_lifted.value;
    new_offset += source_lifted.bytesRead;
    final body_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final body = body_lifted.value;
    new_offset += body_lifted.bytesRead;
    final logger_lifted = FfiConverterOptionalString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final logger = logger_lifted.value;
    new_offset += logger_lifted.bytesRead;
    final function_lifted = FfiConverterOptionalString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final function = function_lifted.value;
    new_offset += function_lifted.bytesRead;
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
    final timestampNs_lifted = FfiConverterOptionalUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final timestampNs = timestampNs_lifted.value;
    new_offset += timestampNs_lifted.bytesRead;
    final spanId_lifted = FfiConverterOptionalUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final spanId = spanId_lifted.value;
    new_offset += spanId_lifted.bytesRead;
    return LiftRetVal(
      LogRecord(
        severity: severity,
        source: source,
        body: body,
        logger: logger,
        function: function,
        file: file,
        line: line,
        timestampNs: timestampNs,
        spanId: spanId,
      ),
      new_offset - buf.offsetInBytes,
    );
  }

  static RustBuffer lower(LogRecord value) {
    final total_length =
        FfiConverterSeverity.allocationSize(value.severity) +
        FfiConverterLogSource.allocationSize(value.source) +
        FfiConverterString.allocationSize(value.body) +
        FfiConverterOptionalString.allocationSize(value.logger) +
        FfiConverterOptionalString.allocationSize(value.function) +
        FfiConverterOptionalString.allocationSize(value.file) +
        FfiConverterOptionalUInt32.allocationSize(value.line) +
        FfiConverterOptionalUInt64.allocationSize(value.timestampNs) +
        FfiConverterOptionalUInt64.allocationSize(value.spanId) +
        0;
    final buf = Uint8List(total_length);
    write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(LogRecord value, Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    new_offset += FfiConverterSeverity.write(
      value.severity,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterLogSource.write(
      value.source,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterString.write(
      value.body,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalString.write(
      value.logger,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalString.write(
      value.function,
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
    new_offset += FfiConverterOptionalUInt64.write(
      value.timestampNs,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalUInt64.write(
      value.spanId,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset - buf.offsetInBytes;
  }

  static int allocationSize(LogRecord value) {
    return FfiConverterSeverity.allocationSize(value.severity) +
        FfiConverterLogSource.allocationSize(value.source) +
        FfiConverterString.allocationSize(value.body) +
        FfiConverterOptionalString.allocationSize(value.logger) +
        FfiConverterOptionalString.allocationSize(value.function) +
        FfiConverterOptionalString.allocationSize(value.file) +
        FfiConverterOptionalUInt32.allocationSize(value.line) +
        FfiConverterOptionalUInt64.allocationSize(value.timestampNs) +
        FfiConverterOptionalUInt64.allocationSize(value.spanId) +
        0;
  }
}

class TelemetryEvent {
  final String name;
  final Severity severity;
  final String? body;
  final List<Attribute> attributes;
  final int? timestampNs;
  final int? spanId;
  TelemetryEvent({
    required this.name,
    required this.severity,
    this.body = null,
    required this.attributes,
    this.timestampNs = null,
    this.spanId = null,
  });
}

class FfiConverterTelemetryEvent {
  static TelemetryEvent lift(RustBuffer buf) {
    return FfiConverterTelemetryEvent.read(buf.asUint8List()).value;
  }

  static LiftRetVal<TelemetryEvent> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final name_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final name = name_lifted.value;
    new_offset += name_lifted.bytesRead;
    final severity_lifted = FfiConverterSeverity.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final severity = severity_lifted.value;
    new_offset += severity_lifted.bytesRead;
    final body_lifted = FfiConverterOptionalString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final body = body_lifted.value;
    new_offset += body_lifted.bytesRead;
    final attributes_lifted = FfiConverterSequenceAttribute.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final attributes = attributes_lifted.value;
    new_offset += attributes_lifted.bytesRead;
    final timestampNs_lifted = FfiConverterOptionalUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final timestampNs = timestampNs_lifted.value;
    new_offset += timestampNs_lifted.bytesRead;
    final spanId_lifted = FfiConverterOptionalUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final spanId = spanId_lifted.value;
    new_offset += spanId_lifted.bytesRead;
    return LiftRetVal(
      TelemetryEvent(
        name: name,
        severity: severity,
        body: body,
        attributes: attributes,
        timestampNs: timestampNs,
        spanId: spanId,
      ),
      new_offset - buf.offsetInBytes,
    );
  }

  static RustBuffer lower(TelemetryEvent value) {
    final total_length =
        FfiConverterString.allocationSize(value.name) +
        FfiConverterSeverity.allocationSize(value.severity) +
        FfiConverterOptionalString.allocationSize(value.body) +
        FfiConverterSequenceAttribute.allocationSize(value.attributes) +
        FfiConverterOptionalUInt64.allocationSize(value.timestampNs) +
        FfiConverterOptionalUInt64.allocationSize(value.spanId) +
        0;
    final buf = Uint8List(total_length);
    write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(TelemetryEvent value, Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    new_offset += FfiConverterString.write(
      value.name,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterSeverity.write(
      value.severity,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalString.write(
      value.body,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterSequenceAttribute.write(
      value.attributes,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalUInt64.write(
      value.timestampNs,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalUInt64.write(
      value.spanId,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset - buf.offsetInBytes;
  }

  static int allocationSize(TelemetryEvent value) {
    return FfiConverterString.allocationSize(value.name) +
        FfiConverterSeverity.allocationSize(value.severity) +
        FfiConverterOptionalString.allocationSize(value.body) +
        FfiConverterSequenceAttribute.allocationSize(value.attributes) +
        FfiConverterOptionalUInt64.allocationSize(value.timestampNs) +
        FfiConverterOptionalUInt64.allocationSize(value.spanId) +
        0;
  }
}

class RtcStat {
  final String kind;
  final String id;
  final Map<String, AttributeValue> members;
  RtcStat({required this.kind, required this.id, required this.members});
}

class FfiConverterRtcStat {
  static RtcStat lift(RustBuffer buf) {
    return FfiConverterRtcStat.read(buf.asUint8List()).value;
  }

  static LiftRetVal<RtcStat> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final kind_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final kind = kind_lifted.value;
    new_offset += kind_lifted.bytesRead;
    final id_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final id = id_lifted.value;
    new_offset += id_lifted.bytesRead;
    final members_lifted = FfiConverterMapStringToAttributeValue.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final members = members_lifted.value;
    new_offset += members_lifted.bytesRead;
    return LiftRetVal(
      RtcStat(kind: kind, id: id, members: members),
      new_offset - buf.offsetInBytes,
    );
  }

  static RustBuffer lower(RtcStat value) {
    final total_length =
        FfiConverterString.allocationSize(value.kind) +
        FfiConverterString.allocationSize(value.id) +
        FfiConverterMapStringToAttributeValue.allocationSize(value.members) +
        0;
    final buf = Uint8List(total_length);
    write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(RtcStat value, Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    new_offset += FfiConverterString.write(
      value.kind,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterString.write(
      value.id,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterMapStringToAttributeValue.write(
      value.members,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset - buf.offsetInBytes;
  }

  static int allocationSize(RtcStat value) {
    return FfiConverterString.allocationSize(value.kind) +
        FfiConverterString.allocationSize(value.id) +
        FfiConverterMapStringToAttributeValue.allocationSize(value.members) +
        0;
  }
}

class RtcStatsSample {
  final String trackId;
  final TrackKind kind;
  final StreamDirection direction;
  final String? codec;
  final int? bytes;
  final int? packets;
  final int? packetsLost;
  final int? freezeCount;
  final int? freezesDurationMs;
  final int? concealedSamples;
  final int? concealmentEvents;
  final int? jitterBufferDelayMs;
  final int? jitterBufferEmittedCount;
  final int? qualityLimitationBandwidthMs;
  final int? qualityLimitationCpuMs;
  final int? qualityLimitationOtherMs;
  final int? pauseCount;
  final int? pausesDurationMs;
  final int? silentConcealedSamples;
  final int? interruptionCount;
  final int? interruptionsDurationMs;
  final double? jitterMs;
  final double? rttMs;
  final double? framesPerSecond;
  final double? audioLevel;
  final int? timestampNs;
  final String? layer;
  RtcStatsSample({
    required this.trackId,
    required this.kind,
    required this.direction,
    this.codec = null,
    this.bytes = null,
    this.packets = null,
    this.packetsLost = null,
    this.freezeCount = null,
    this.freezesDurationMs = null,
    this.concealedSamples = null,
    this.concealmentEvents = null,
    this.jitterBufferDelayMs = null,
    this.jitterBufferEmittedCount = null,
    this.qualityLimitationBandwidthMs = null,
    this.qualityLimitationCpuMs = null,
    this.qualityLimitationOtherMs = null,
    this.pauseCount = null,
    this.pausesDurationMs = null,
    this.silentConcealedSamples = null,
    this.interruptionCount = null,
    this.interruptionsDurationMs = null,
    this.jitterMs = null,
    this.rttMs = null,
    this.framesPerSecond = null,
    this.audioLevel = null,
    this.timestampNs = null,
    this.layer = null,
  });
}

class FfiConverterRtcStatsSample {
  static RtcStatsSample lift(RustBuffer buf) {
    return FfiConverterRtcStatsSample.read(buf.asUint8List()).value;
  }

  static LiftRetVal<RtcStatsSample> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final trackId_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final trackId = trackId_lifted.value;
    new_offset += trackId_lifted.bytesRead;
    final kind_lifted = FfiConverterTrackKind.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final kind = kind_lifted.value;
    new_offset += kind_lifted.bytesRead;
    final direction_lifted = FfiConverterStreamDirection.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final direction = direction_lifted.value;
    new_offset += direction_lifted.bytesRead;
    final codec_lifted = FfiConverterOptionalString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final codec = codec_lifted.value;
    new_offset += codec_lifted.bytesRead;
    final bytes_lifted = FfiConverterOptionalUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final bytes = bytes_lifted.value;
    new_offset += bytes_lifted.bytesRead;
    final packets_lifted = FfiConverterOptionalUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final packets = packets_lifted.value;
    new_offset += packets_lifted.bytesRead;
    final packetsLost_lifted = FfiConverterOptionalUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final packetsLost = packetsLost_lifted.value;
    new_offset += packetsLost_lifted.bytesRead;
    final freezeCount_lifted = FfiConverterOptionalUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final freezeCount = freezeCount_lifted.value;
    new_offset += freezeCount_lifted.bytesRead;
    final freezesDurationMs_lifted = FfiConverterOptionalUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final freezesDurationMs = freezesDurationMs_lifted.value;
    new_offset += freezesDurationMs_lifted.bytesRead;
    final concealedSamples_lifted = FfiConverterOptionalUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final concealedSamples = concealedSamples_lifted.value;
    new_offset += concealedSamples_lifted.bytesRead;
    final concealmentEvents_lifted = FfiConverterOptionalUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final concealmentEvents = concealmentEvents_lifted.value;
    new_offset += concealmentEvents_lifted.bytesRead;
    final jitterBufferDelayMs_lifted = FfiConverterOptionalUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final jitterBufferDelayMs = jitterBufferDelayMs_lifted.value;
    new_offset += jitterBufferDelayMs_lifted.bytesRead;
    final jitterBufferEmittedCount_lifted = FfiConverterOptionalUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final jitterBufferEmittedCount = jitterBufferEmittedCount_lifted.value;
    new_offset += jitterBufferEmittedCount_lifted.bytesRead;
    final qualityLimitationBandwidthMs_lifted = FfiConverterOptionalUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final qualityLimitationBandwidthMs =
        qualityLimitationBandwidthMs_lifted.value;
    new_offset += qualityLimitationBandwidthMs_lifted.bytesRead;
    final qualityLimitationCpuMs_lifted = FfiConverterOptionalUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final qualityLimitationCpuMs = qualityLimitationCpuMs_lifted.value;
    new_offset += qualityLimitationCpuMs_lifted.bytesRead;
    final qualityLimitationOtherMs_lifted = FfiConverterOptionalUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final qualityLimitationOtherMs = qualityLimitationOtherMs_lifted.value;
    new_offset += qualityLimitationOtherMs_lifted.bytesRead;
    final pauseCount_lifted = FfiConverterOptionalUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final pauseCount = pauseCount_lifted.value;
    new_offset += pauseCount_lifted.bytesRead;
    final pausesDurationMs_lifted = FfiConverterOptionalUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final pausesDurationMs = pausesDurationMs_lifted.value;
    new_offset += pausesDurationMs_lifted.bytesRead;
    final silentConcealedSamples_lifted = FfiConverterOptionalUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final silentConcealedSamples = silentConcealedSamples_lifted.value;
    new_offset += silentConcealedSamples_lifted.bytesRead;
    final interruptionCount_lifted = FfiConverterOptionalUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final interruptionCount = interruptionCount_lifted.value;
    new_offset += interruptionCount_lifted.bytesRead;
    final interruptionsDurationMs_lifted = FfiConverterOptionalUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final interruptionsDurationMs = interruptionsDurationMs_lifted.value;
    new_offset += interruptionsDurationMs_lifted.bytesRead;
    final jitterMs_lifted = FfiConverterOptionalDouble64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final jitterMs = jitterMs_lifted.value;
    new_offset += jitterMs_lifted.bytesRead;
    final rttMs_lifted = FfiConverterOptionalDouble64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final rttMs = rttMs_lifted.value;
    new_offset += rttMs_lifted.bytesRead;
    final framesPerSecond_lifted = FfiConverterOptionalDouble64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final framesPerSecond = framesPerSecond_lifted.value;
    new_offset += framesPerSecond_lifted.bytesRead;
    final audioLevel_lifted = FfiConverterOptionalDouble64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final audioLevel = audioLevel_lifted.value;
    new_offset += audioLevel_lifted.bytesRead;
    final timestampNs_lifted = FfiConverterOptionalUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final timestampNs = timestampNs_lifted.value;
    new_offset += timestampNs_lifted.bytesRead;
    final layer_lifted = FfiConverterOptionalString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final layer = layer_lifted.value;
    new_offset += layer_lifted.bytesRead;
    return LiftRetVal(
      RtcStatsSample(
        trackId: trackId,
        kind: kind,
        direction: direction,
        codec: codec,
        bytes: bytes,
        packets: packets,
        packetsLost: packetsLost,
        freezeCount: freezeCount,
        freezesDurationMs: freezesDurationMs,
        concealedSamples: concealedSamples,
        concealmentEvents: concealmentEvents,
        jitterBufferDelayMs: jitterBufferDelayMs,
        jitterBufferEmittedCount: jitterBufferEmittedCount,
        qualityLimitationBandwidthMs: qualityLimitationBandwidthMs,
        qualityLimitationCpuMs: qualityLimitationCpuMs,
        qualityLimitationOtherMs: qualityLimitationOtherMs,
        pauseCount: pauseCount,
        pausesDurationMs: pausesDurationMs,
        silentConcealedSamples: silentConcealedSamples,
        interruptionCount: interruptionCount,
        interruptionsDurationMs: interruptionsDurationMs,
        jitterMs: jitterMs,
        rttMs: rttMs,
        framesPerSecond: framesPerSecond,
        audioLevel: audioLevel,
        timestampNs: timestampNs,
        layer: layer,
      ),
      new_offset - buf.offsetInBytes,
    );
  }

  static RustBuffer lower(RtcStatsSample value) {
    final total_length =
        FfiConverterString.allocationSize(value.trackId) +
        FfiConverterTrackKind.allocationSize(value.kind) +
        FfiConverterStreamDirection.allocationSize(value.direction) +
        FfiConverterOptionalString.allocationSize(value.codec) +
        FfiConverterOptionalUInt64.allocationSize(value.bytes) +
        FfiConverterOptionalUInt64.allocationSize(value.packets) +
        FfiConverterOptionalUInt64.allocationSize(value.packetsLost) +
        FfiConverterOptionalUInt64.allocationSize(value.freezeCount) +
        FfiConverterOptionalUInt64.allocationSize(value.freezesDurationMs) +
        FfiConverterOptionalUInt64.allocationSize(value.concealedSamples) +
        FfiConverterOptionalUInt64.allocationSize(value.concealmentEvents) +
        FfiConverterOptionalUInt64.allocationSize(value.jitterBufferDelayMs) +
        FfiConverterOptionalUInt64.allocationSize(
          value.jitterBufferEmittedCount,
        ) +
        FfiConverterOptionalUInt64.allocationSize(
          value.qualityLimitationBandwidthMs,
        ) +
        FfiConverterOptionalUInt64.allocationSize(
          value.qualityLimitationCpuMs,
        ) +
        FfiConverterOptionalUInt64.allocationSize(
          value.qualityLimitationOtherMs,
        ) +
        FfiConverterOptionalUInt64.allocationSize(value.pauseCount) +
        FfiConverterOptionalUInt64.allocationSize(value.pausesDurationMs) +
        FfiConverterOptionalUInt64.allocationSize(
          value.silentConcealedSamples,
        ) +
        FfiConverterOptionalUInt64.allocationSize(value.interruptionCount) +
        FfiConverterOptionalUInt64.allocationSize(
          value.interruptionsDurationMs,
        ) +
        FfiConverterOptionalDouble64.allocationSize(value.jitterMs) +
        FfiConverterOptionalDouble64.allocationSize(value.rttMs) +
        FfiConverterOptionalDouble64.allocationSize(value.framesPerSecond) +
        FfiConverterOptionalDouble64.allocationSize(value.audioLevel) +
        FfiConverterOptionalUInt64.allocationSize(value.timestampNs) +
        FfiConverterOptionalString.allocationSize(value.layer) +
        0;
    final buf = Uint8List(total_length);
    write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(RtcStatsSample value, Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    new_offset += FfiConverterString.write(
      value.trackId,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterTrackKind.write(
      value.kind,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterStreamDirection.write(
      value.direction,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalString.write(
      value.codec,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalUInt64.write(
      value.bytes,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalUInt64.write(
      value.packets,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalUInt64.write(
      value.packetsLost,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalUInt64.write(
      value.freezeCount,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalUInt64.write(
      value.freezesDurationMs,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalUInt64.write(
      value.concealedSamples,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalUInt64.write(
      value.concealmentEvents,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalUInt64.write(
      value.jitterBufferDelayMs,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalUInt64.write(
      value.jitterBufferEmittedCount,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalUInt64.write(
      value.qualityLimitationBandwidthMs,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalUInt64.write(
      value.qualityLimitationCpuMs,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalUInt64.write(
      value.qualityLimitationOtherMs,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalUInt64.write(
      value.pauseCount,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalUInt64.write(
      value.pausesDurationMs,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalUInt64.write(
      value.silentConcealedSamples,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalUInt64.write(
      value.interruptionCount,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalUInt64.write(
      value.interruptionsDurationMs,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalDouble64.write(
      value.jitterMs,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalDouble64.write(
      value.rttMs,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalDouble64.write(
      value.framesPerSecond,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalDouble64.write(
      value.audioLevel,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalUInt64.write(
      value.timestampNs,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalString.write(
      value.layer,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset - buf.offsetInBytes;
  }

  static int allocationSize(RtcStatsSample value) {
    return FfiConverterString.allocationSize(value.trackId) +
        FfiConverterTrackKind.allocationSize(value.kind) +
        FfiConverterStreamDirection.allocationSize(value.direction) +
        FfiConverterOptionalString.allocationSize(value.codec) +
        FfiConverterOptionalUInt64.allocationSize(value.bytes) +
        FfiConverterOptionalUInt64.allocationSize(value.packets) +
        FfiConverterOptionalUInt64.allocationSize(value.packetsLost) +
        FfiConverterOptionalUInt64.allocationSize(value.freezeCount) +
        FfiConverterOptionalUInt64.allocationSize(value.freezesDurationMs) +
        FfiConverterOptionalUInt64.allocationSize(value.concealedSamples) +
        FfiConverterOptionalUInt64.allocationSize(value.concealmentEvents) +
        FfiConverterOptionalUInt64.allocationSize(value.jitterBufferDelayMs) +
        FfiConverterOptionalUInt64.allocationSize(
          value.jitterBufferEmittedCount,
        ) +
        FfiConverterOptionalUInt64.allocationSize(
          value.qualityLimitationBandwidthMs,
        ) +
        FfiConverterOptionalUInt64.allocationSize(
          value.qualityLimitationCpuMs,
        ) +
        FfiConverterOptionalUInt64.allocationSize(
          value.qualityLimitationOtherMs,
        ) +
        FfiConverterOptionalUInt64.allocationSize(value.pauseCount) +
        FfiConverterOptionalUInt64.allocationSize(value.pausesDurationMs) +
        FfiConverterOptionalUInt64.allocationSize(
          value.silentConcealedSamples,
        ) +
        FfiConverterOptionalUInt64.allocationSize(value.interruptionCount) +
        FfiConverterOptionalUInt64.allocationSize(
          value.interruptionsDurationMs,
        ) +
        FfiConverterOptionalDouble64.allocationSize(value.jitterMs) +
        FfiConverterOptionalDouble64.allocationSize(value.rttMs) +
        FfiConverterOptionalDouble64.allocationSize(value.framesPerSecond) +
        FfiConverterOptionalDouble64.allocationSize(value.audioLevel) +
        FfiConverterOptionalUInt64.allocationSize(value.timestampNs) +
        FfiConverterOptionalString.allocationSize(value.layer) +
        0;
  }
}

class RoomIdentity {
  final String? sid;
  final String? name;
  final String? participantSid;
  final String? participantIdentity;
  RoomIdentity({
    this.sid = null,
    this.name = null,
    this.participantSid = null,
    this.participantIdentity = null,
  });
}

class FfiConverterRoomIdentity {
  static RoomIdentity lift(RustBuffer buf) {
    return FfiConverterRoomIdentity.read(buf.asUint8List()).value;
  }

  static LiftRetVal<RoomIdentity> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final sid_lifted = FfiConverterOptionalString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final sid = sid_lifted.value;
    new_offset += sid_lifted.bytesRead;
    final name_lifted = FfiConverterOptionalString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final name = name_lifted.value;
    new_offset += name_lifted.bytesRead;
    final participantSid_lifted = FfiConverterOptionalString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final participantSid = participantSid_lifted.value;
    new_offset += participantSid_lifted.bytesRead;
    final participantIdentity_lifted = FfiConverterOptionalString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final participantIdentity = participantIdentity_lifted.value;
    new_offset += participantIdentity_lifted.bytesRead;
    return LiftRetVal(
      RoomIdentity(
        sid: sid,
        name: name,
        participantSid: participantSid,
        participantIdentity: participantIdentity,
      ),
      new_offset - buf.offsetInBytes,
    );
  }

  static RustBuffer lower(RoomIdentity value) {
    final total_length =
        FfiConverterOptionalString.allocationSize(value.sid) +
        FfiConverterOptionalString.allocationSize(value.name) +
        FfiConverterOptionalString.allocationSize(value.participantSid) +
        FfiConverterOptionalString.allocationSize(value.participantIdentity) +
        0;
    final buf = Uint8List(total_length);
    write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(RoomIdentity value, Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    new_offset += FfiConverterOptionalString.write(
      value.sid,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalString.write(
      value.name,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalString.write(
      value.participantSid,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalString.write(
      value.participantIdentity,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset - buf.offsetInBytes;
  }

  static int allocationSize(RoomIdentity value) {
    return FfiConverterOptionalString.allocationSize(value.sid) +
        FfiConverterOptionalString.allocationSize(value.name) +
        FfiConverterOptionalString.allocationSize(value.participantSid) +
        FfiConverterOptionalString.allocationSize(value.participantIdentity) +
        0;
  }
}

class TelemetryStats {
  final TelemetryStatus status;
  final int dropped;
  final int droppedQueueFull;
  final int droppedCacheError;
  final int droppedCacheFull;
  final int droppedExpired;
  final int droppedCorrupt;
  final int droppedInvalid;
  final int droppedRejected;
  final int droppedOversized;
  final int droppedThrottled;
  final int droppedDisabled;
  final int droppedRateLimited;
  final int droppedPurged;
  final int uploadsSent;
  final int uploadBytes;
  final int uploadFailures;
  final int uploadTimeouts;
  final int uploadsUnauthorized;
  final int holdsCapped;
  final int cacheWriteErrors;
  final int cachedBatches;
  TelemetryStats({
    required this.status,
    required this.dropped,
    required this.droppedQueueFull,
    required this.droppedCacheError,
    required this.droppedCacheFull,
    required this.droppedExpired,
    required this.droppedCorrupt,
    required this.droppedInvalid,
    required this.droppedRejected,
    required this.droppedOversized,
    required this.droppedThrottled,
    required this.droppedDisabled,
    required this.droppedRateLimited,
    required this.droppedPurged,
    required this.uploadsSent,
    required this.uploadBytes,
    required this.uploadFailures,
    required this.uploadTimeouts,
    required this.uploadsUnauthorized,
    required this.holdsCapped,
    required this.cacheWriteErrors,
    required this.cachedBatches,
  });
}

class FfiConverterTelemetryStats {
  static TelemetryStats lift(RustBuffer buf) {
    return FfiConverterTelemetryStats.read(buf.asUint8List()).value;
  }

  static LiftRetVal<TelemetryStats> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final status_lifted = FfiConverterTelemetryStatus.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final status = status_lifted.value;
    new_offset += status_lifted.bytesRead;
    final dropped_lifted = FfiConverterUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final dropped = dropped_lifted.value;
    new_offset += dropped_lifted.bytesRead;
    final droppedQueueFull_lifted = FfiConverterUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final droppedQueueFull = droppedQueueFull_lifted.value;
    new_offset += droppedQueueFull_lifted.bytesRead;
    final droppedCacheError_lifted = FfiConverterUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final droppedCacheError = droppedCacheError_lifted.value;
    new_offset += droppedCacheError_lifted.bytesRead;
    final droppedCacheFull_lifted = FfiConverterUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final droppedCacheFull = droppedCacheFull_lifted.value;
    new_offset += droppedCacheFull_lifted.bytesRead;
    final droppedExpired_lifted = FfiConverterUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final droppedExpired = droppedExpired_lifted.value;
    new_offset += droppedExpired_lifted.bytesRead;
    final droppedCorrupt_lifted = FfiConverterUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final droppedCorrupt = droppedCorrupt_lifted.value;
    new_offset += droppedCorrupt_lifted.bytesRead;
    final droppedInvalid_lifted = FfiConverterUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final droppedInvalid = droppedInvalid_lifted.value;
    new_offset += droppedInvalid_lifted.bytesRead;
    final droppedRejected_lifted = FfiConverterUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final droppedRejected = droppedRejected_lifted.value;
    new_offset += droppedRejected_lifted.bytesRead;
    final droppedOversized_lifted = FfiConverterUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final droppedOversized = droppedOversized_lifted.value;
    new_offset += droppedOversized_lifted.bytesRead;
    final droppedThrottled_lifted = FfiConverterUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final droppedThrottled = droppedThrottled_lifted.value;
    new_offset += droppedThrottled_lifted.bytesRead;
    final droppedDisabled_lifted = FfiConverterUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final droppedDisabled = droppedDisabled_lifted.value;
    new_offset += droppedDisabled_lifted.bytesRead;
    final droppedRateLimited_lifted = FfiConverterUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final droppedRateLimited = droppedRateLimited_lifted.value;
    new_offset += droppedRateLimited_lifted.bytesRead;
    final droppedPurged_lifted = FfiConverterUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final droppedPurged = droppedPurged_lifted.value;
    new_offset += droppedPurged_lifted.bytesRead;
    final uploadsSent_lifted = FfiConverterUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final uploadsSent = uploadsSent_lifted.value;
    new_offset += uploadsSent_lifted.bytesRead;
    final uploadBytes_lifted = FfiConverterUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final uploadBytes = uploadBytes_lifted.value;
    new_offset += uploadBytes_lifted.bytesRead;
    final uploadFailures_lifted = FfiConverterUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final uploadFailures = uploadFailures_lifted.value;
    new_offset += uploadFailures_lifted.bytesRead;
    final uploadTimeouts_lifted = FfiConverterUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final uploadTimeouts = uploadTimeouts_lifted.value;
    new_offset += uploadTimeouts_lifted.bytesRead;
    final uploadsUnauthorized_lifted = FfiConverterUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final uploadsUnauthorized = uploadsUnauthorized_lifted.value;
    new_offset += uploadsUnauthorized_lifted.bytesRead;
    final holdsCapped_lifted = FfiConverterUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final holdsCapped = holdsCapped_lifted.value;
    new_offset += holdsCapped_lifted.bytesRead;
    final cacheWriteErrors_lifted = FfiConverterUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final cacheWriteErrors = cacheWriteErrors_lifted.value;
    new_offset += cacheWriteErrors_lifted.bytesRead;
    final cachedBatches_lifted = FfiConverterUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final cachedBatches = cachedBatches_lifted.value;
    new_offset += cachedBatches_lifted.bytesRead;
    return LiftRetVal(
      TelemetryStats(
        status: status,
        dropped: dropped,
        droppedQueueFull: droppedQueueFull,
        droppedCacheError: droppedCacheError,
        droppedCacheFull: droppedCacheFull,
        droppedExpired: droppedExpired,
        droppedCorrupt: droppedCorrupt,
        droppedInvalid: droppedInvalid,
        droppedRejected: droppedRejected,
        droppedOversized: droppedOversized,
        droppedThrottled: droppedThrottled,
        droppedDisabled: droppedDisabled,
        droppedRateLimited: droppedRateLimited,
        droppedPurged: droppedPurged,
        uploadsSent: uploadsSent,
        uploadBytes: uploadBytes,
        uploadFailures: uploadFailures,
        uploadTimeouts: uploadTimeouts,
        uploadsUnauthorized: uploadsUnauthorized,
        holdsCapped: holdsCapped,
        cacheWriteErrors: cacheWriteErrors,
        cachedBatches: cachedBatches,
      ),
      new_offset - buf.offsetInBytes,
    );
  }

  static RustBuffer lower(TelemetryStats value) {
    final total_length =
        FfiConverterTelemetryStatus.allocationSize(value.status) +
        FfiConverterUInt64.allocationSize(value.dropped) +
        FfiConverterUInt64.allocationSize(value.droppedQueueFull) +
        FfiConverterUInt64.allocationSize(value.droppedCacheError) +
        FfiConverterUInt64.allocationSize(value.droppedCacheFull) +
        FfiConverterUInt64.allocationSize(value.droppedExpired) +
        FfiConverterUInt64.allocationSize(value.droppedCorrupt) +
        FfiConverterUInt64.allocationSize(value.droppedInvalid) +
        FfiConverterUInt64.allocationSize(value.droppedRejected) +
        FfiConverterUInt64.allocationSize(value.droppedOversized) +
        FfiConverterUInt64.allocationSize(value.droppedThrottled) +
        FfiConverterUInt64.allocationSize(value.droppedDisabled) +
        FfiConverterUInt64.allocationSize(value.droppedRateLimited) +
        FfiConverterUInt64.allocationSize(value.droppedPurged) +
        FfiConverterUInt64.allocationSize(value.uploadsSent) +
        FfiConverterUInt64.allocationSize(value.uploadBytes) +
        FfiConverterUInt64.allocationSize(value.uploadFailures) +
        FfiConverterUInt64.allocationSize(value.uploadTimeouts) +
        FfiConverterUInt64.allocationSize(value.uploadsUnauthorized) +
        FfiConverterUInt64.allocationSize(value.holdsCapped) +
        FfiConverterUInt64.allocationSize(value.cacheWriteErrors) +
        FfiConverterUInt64.allocationSize(value.cachedBatches) +
        0;
    final buf = Uint8List(total_length);
    write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(TelemetryStats value, Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    new_offset += FfiConverterTelemetryStatus.write(
      value.status,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterUInt64.write(
      value.dropped,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterUInt64.write(
      value.droppedQueueFull,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterUInt64.write(
      value.droppedCacheError,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterUInt64.write(
      value.droppedCacheFull,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterUInt64.write(
      value.droppedExpired,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterUInt64.write(
      value.droppedCorrupt,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterUInt64.write(
      value.droppedInvalid,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterUInt64.write(
      value.droppedRejected,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterUInt64.write(
      value.droppedOversized,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterUInt64.write(
      value.droppedThrottled,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterUInt64.write(
      value.droppedDisabled,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterUInt64.write(
      value.droppedRateLimited,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterUInt64.write(
      value.droppedPurged,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterUInt64.write(
      value.uploadsSent,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterUInt64.write(
      value.uploadBytes,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterUInt64.write(
      value.uploadFailures,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterUInt64.write(
      value.uploadTimeouts,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterUInt64.write(
      value.uploadsUnauthorized,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterUInt64.write(
      value.holdsCapped,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterUInt64.write(
      value.cacheWriteErrors,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterUInt64.write(
      value.cachedBatches,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset - buf.offsetInBytes;
  }

  static int allocationSize(TelemetryStats value) {
    return FfiConverterTelemetryStatus.allocationSize(value.status) +
        FfiConverterUInt64.allocationSize(value.dropped) +
        FfiConverterUInt64.allocationSize(value.droppedQueueFull) +
        FfiConverterUInt64.allocationSize(value.droppedCacheError) +
        FfiConverterUInt64.allocationSize(value.droppedCacheFull) +
        FfiConverterUInt64.allocationSize(value.droppedExpired) +
        FfiConverterUInt64.allocationSize(value.droppedCorrupt) +
        FfiConverterUInt64.allocationSize(value.droppedInvalid) +
        FfiConverterUInt64.allocationSize(value.droppedRejected) +
        FfiConverterUInt64.allocationSize(value.droppedOversized) +
        FfiConverterUInt64.allocationSize(value.droppedThrottled) +
        FfiConverterUInt64.allocationSize(value.droppedDisabled) +
        FfiConverterUInt64.allocationSize(value.droppedRateLimited) +
        FfiConverterUInt64.allocationSize(value.droppedPurged) +
        FfiConverterUInt64.allocationSize(value.uploadsSent) +
        FfiConverterUInt64.allocationSize(value.uploadBytes) +
        FfiConverterUInt64.allocationSize(value.uploadFailures) +
        FfiConverterUInt64.allocationSize(value.uploadTimeouts) +
        FfiConverterUInt64.allocationSize(value.uploadsUnauthorized) +
        FfiConverterUInt64.allocationSize(value.holdsCapped) +
        FfiConverterUInt64.allocationSize(value.cacheWriteErrors) +
        FfiConverterUInt64.allocationSize(value.cachedBatches) +
        0;
  }
}

class TelemetryConfig {
  final List<Attribute> resource;
  final TelemetryResource? sdk;
  final String? storageDir;
  final int maxCacheBytes;
  final int flushIntervalMs;
  final int maxQueueSize;
  final int maxBatchSize;
  final int exportTimeoutMs;
  final int statsWindowMs;
  final int maxEventsPer10min;
  final int maxBatchesPerUpload;
  final int flushThresholdBytes;
  final int maxBatchBytes;
  final Severity? logSeverity;
  final List<Instrument> disabledInstruments;
  TelemetryConfig({
    this.resource = const [],
    this.sdk = null,
    this.storageDir = null,
    this.maxCacheBytes = 4194304,
    this.flushIntervalMs = 60000,
    this.maxQueueSize = 2048,
    this.maxBatchSize = 512,
    this.exportTimeoutMs = 10000,
    this.statsWindowMs = 60000,
    this.maxEventsPer10min = 300,
    this.maxBatchesPerUpload = 4,
    this.flushThresholdBytes = 262144,
    this.maxBatchBytes = 1048576,
    this.logSeverity = null,
    this.disabledInstruments = const [],
  });
}

class FfiConverterTelemetryConfig {
  static TelemetryConfig lift(RustBuffer buf) {
    return FfiConverterTelemetryConfig.read(buf.asUint8List()).value;
  }

  static LiftRetVal<TelemetryConfig> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final resource_lifted = FfiConverterSequenceAttribute.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final resource = resource_lifted.value;
    new_offset += resource_lifted.bytesRead;
    final sdk_lifted = FfiConverterOptionalTelemetryResource.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final sdk = sdk_lifted.value;
    new_offset += sdk_lifted.bytesRead;
    final storageDir_lifted = FfiConverterOptionalString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final storageDir = storageDir_lifted.value;
    new_offset += storageDir_lifted.bytesRead;
    final maxCacheBytes_lifted = FfiConverterUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final maxCacheBytes = maxCacheBytes_lifted.value;
    new_offset += maxCacheBytes_lifted.bytesRead;
    final flushIntervalMs_lifted = FfiConverterUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final flushIntervalMs = flushIntervalMs_lifted.value;
    new_offset += flushIntervalMs_lifted.bytesRead;
    final maxQueueSize_lifted = FfiConverterUInt32.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final maxQueueSize = maxQueueSize_lifted.value;
    new_offset += maxQueueSize_lifted.bytesRead;
    final maxBatchSize_lifted = FfiConverterUInt32.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final maxBatchSize = maxBatchSize_lifted.value;
    new_offset += maxBatchSize_lifted.bytesRead;
    final exportTimeoutMs_lifted = FfiConverterUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final exportTimeoutMs = exportTimeoutMs_lifted.value;
    new_offset += exportTimeoutMs_lifted.bytesRead;
    final statsWindowMs_lifted = FfiConverterUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final statsWindowMs = statsWindowMs_lifted.value;
    new_offset += statsWindowMs_lifted.bytesRead;
    final maxEventsPer10min_lifted = FfiConverterUInt32.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final maxEventsPer10min = maxEventsPer10min_lifted.value;
    new_offset += maxEventsPer10min_lifted.bytesRead;
    final maxBatchesPerUpload_lifted = FfiConverterUInt32.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final maxBatchesPerUpload = maxBatchesPerUpload_lifted.value;
    new_offset += maxBatchesPerUpload_lifted.bytesRead;
    final flushThresholdBytes_lifted = FfiConverterUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final flushThresholdBytes = flushThresholdBytes_lifted.value;
    new_offset += flushThresholdBytes_lifted.bytesRead;
    final maxBatchBytes_lifted = FfiConverterUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final maxBatchBytes = maxBatchBytes_lifted.value;
    new_offset += maxBatchBytes_lifted.bytesRead;
    final logSeverity_lifted = FfiConverterOptionalSeverity.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final logSeverity = logSeverity_lifted.value;
    new_offset += logSeverity_lifted.bytesRead;
    final disabledInstruments_lifted = FfiConverterSequenceInstrument.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final disabledInstruments = disabledInstruments_lifted.value;
    new_offset += disabledInstruments_lifted.bytesRead;
    return LiftRetVal(
      TelemetryConfig(
        resource: resource,
        sdk: sdk,
        storageDir: storageDir,
        maxCacheBytes: maxCacheBytes,
        flushIntervalMs: flushIntervalMs,
        maxQueueSize: maxQueueSize,
        maxBatchSize: maxBatchSize,
        exportTimeoutMs: exportTimeoutMs,
        statsWindowMs: statsWindowMs,
        maxEventsPer10min: maxEventsPer10min,
        maxBatchesPerUpload: maxBatchesPerUpload,
        flushThresholdBytes: flushThresholdBytes,
        maxBatchBytes: maxBatchBytes,
        logSeverity: logSeverity,
        disabledInstruments: disabledInstruments,
      ),
      new_offset - buf.offsetInBytes,
    );
  }

  static RustBuffer lower(TelemetryConfig value) {
    final total_length =
        FfiConverterSequenceAttribute.allocationSize(value.resource) +
        FfiConverterOptionalTelemetryResource.allocationSize(value.sdk) +
        FfiConverterOptionalString.allocationSize(value.storageDir) +
        FfiConverterUInt64.allocationSize(value.maxCacheBytes) +
        FfiConverterUInt64.allocationSize(value.flushIntervalMs) +
        FfiConverterUInt32.allocationSize(value.maxQueueSize) +
        FfiConverterUInt32.allocationSize(value.maxBatchSize) +
        FfiConverterUInt64.allocationSize(value.exportTimeoutMs) +
        FfiConverterUInt64.allocationSize(value.statsWindowMs) +
        FfiConverterUInt32.allocationSize(value.maxEventsPer10min) +
        FfiConverterUInt32.allocationSize(value.maxBatchesPerUpload) +
        FfiConverterUInt64.allocationSize(value.flushThresholdBytes) +
        FfiConverterUInt64.allocationSize(value.maxBatchBytes) +
        FfiConverterOptionalSeverity.allocationSize(value.logSeverity) +
        FfiConverterSequenceInstrument.allocationSize(
          value.disabledInstruments,
        ) +
        0;
    final buf = Uint8List(total_length);
    write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(TelemetryConfig value, Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    new_offset += FfiConverterSequenceAttribute.write(
      value.resource,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalTelemetryResource.write(
      value.sdk,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalString.write(
      value.storageDir,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterUInt64.write(
      value.maxCacheBytes,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterUInt64.write(
      value.flushIntervalMs,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterUInt32.write(
      value.maxQueueSize,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterUInt32.write(
      value.maxBatchSize,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterUInt64.write(
      value.exportTimeoutMs,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterUInt64.write(
      value.statsWindowMs,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterUInt32.write(
      value.maxEventsPer10min,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterUInt32.write(
      value.maxBatchesPerUpload,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterUInt64.write(
      value.flushThresholdBytes,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterUInt64.write(
      value.maxBatchBytes,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalSeverity.write(
      value.logSeverity,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterSequenceInstrument.write(
      value.disabledInstruments,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset - buf.offsetInBytes;
  }

  static int allocationSize(TelemetryConfig value) {
    return FfiConverterSequenceAttribute.allocationSize(value.resource) +
        FfiConverterOptionalTelemetryResource.allocationSize(value.sdk) +
        FfiConverterOptionalString.allocationSize(value.storageDir) +
        FfiConverterUInt64.allocationSize(value.maxCacheBytes) +
        FfiConverterUInt64.allocationSize(value.flushIntervalMs) +
        FfiConverterUInt32.allocationSize(value.maxQueueSize) +
        FfiConverterUInt32.allocationSize(value.maxBatchSize) +
        FfiConverterUInt64.allocationSize(value.exportTimeoutMs) +
        FfiConverterUInt64.allocationSize(value.statsWindowMs) +
        FfiConverterUInt32.allocationSize(value.maxEventsPer10min) +
        FfiConverterUInt32.allocationSize(value.maxBatchesPerUpload) +
        FfiConverterUInt64.allocationSize(value.flushThresholdBytes) +
        FfiConverterUInt64.allocationSize(value.maxBatchBytes) +
        FfiConverterOptionalSeverity.allocationSize(value.logSeverity) +
        FfiConverterSequenceInstrument.allocationSize(
          value.disabledInstruments,
        ) +
        0;
  }
}

class TelemetryResource {
  final Sdk sdk;
  final String sdkVersion;
  final String osName;
  final String osVersion;
  final String? deviceModel;
  TelemetryResource({
    required this.sdk,
    required this.sdkVersion,
    required this.osName,
    required this.osVersion,
    this.deviceModel = null,
  });
}

class FfiConverterTelemetryResource {
  static TelemetryResource lift(RustBuffer buf) {
    return FfiConverterTelemetryResource.read(buf.asUint8List()).value;
  }

  static LiftRetVal<TelemetryResource> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final sdk_lifted = FfiConverterSdk.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final sdk = sdk_lifted.value;
    new_offset += sdk_lifted.bytesRead;
    final sdkVersion_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final sdkVersion = sdkVersion_lifted.value;
    new_offset += sdkVersion_lifted.bytesRead;
    final osName_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final osName = osName_lifted.value;
    new_offset += osName_lifted.bytesRead;
    final osVersion_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final osVersion = osVersion_lifted.value;
    new_offset += osVersion_lifted.bytesRead;
    final deviceModel_lifted = FfiConverterOptionalString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final deviceModel = deviceModel_lifted.value;
    new_offset += deviceModel_lifted.bytesRead;
    return LiftRetVal(
      TelemetryResource(
        sdk: sdk,
        sdkVersion: sdkVersion,
        osName: osName,
        osVersion: osVersion,
        deviceModel: deviceModel,
      ),
      new_offset - buf.offsetInBytes,
    );
  }

  static RustBuffer lower(TelemetryResource value) {
    final total_length =
        FfiConverterSdk.allocationSize(value.sdk) +
        FfiConverterString.allocationSize(value.sdkVersion) +
        FfiConverterString.allocationSize(value.osName) +
        FfiConverterString.allocationSize(value.osVersion) +
        FfiConverterOptionalString.allocationSize(value.deviceModel) +
        0;
    final buf = Uint8List(total_length);
    write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(TelemetryResource value, Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    new_offset += FfiConverterSdk.write(
      value.sdk,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterString.write(
      value.sdkVersion,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterString.write(
      value.osName,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterString.write(
      value.osVersion,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalString.write(
      value.deviceModel,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset - buf.offsetInBytes;
  }

  static int allocationSize(TelemetryResource value) {
    return FfiConverterSdk.allocationSize(value.sdk) +
        FfiConverterString.allocationSize(value.sdkVersion) +
        FfiConverterString.allocationSize(value.osName) +
        FfiConverterString.allocationSize(value.osVersion) +
        FfiConverterOptionalString.allocationSize(value.deviceModel) +
        0;
  }
}

class SpanTrack {
  final String? sid;
  final TrackKind kind;
  final TrackSource source;
  final String? remoteIdentity;
  SpanTrack({
    this.sid = null,
    required this.kind,
    required this.source,
    this.remoteIdentity = null,
  });
}

class FfiConverterSpanTrack {
  static SpanTrack lift(RustBuffer buf) {
    return FfiConverterSpanTrack.read(buf.asUint8List()).value;
  }

  static LiftRetVal<SpanTrack> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final sid_lifted = FfiConverterOptionalString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final sid = sid_lifted.value;
    new_offset += sid_lifted.bytesRead;
    final kind_lifted = FfiConverterTrackKind.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final kind = kind_lifted.value;
    new_offset += kind_lifted.bytesRead;
    final source_lifted = FfiConverterTrackSource.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final source = source_lifted.value;
    new_offset += source_lifted.bytesRead;
    final remoteIdentity_lifted = FfiConverterOptionalString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final remoteIdentity = remoteIdentity_lifted.value;
    new_offset += remoteIdentity_lifted.bytesRead;
    return LiftRetVal(
      SpanTrack(
        sid: sid,
        kind: kind,
        source: source,
        remoteIdentity: remoteIdentity,
      ),
      new_offset - buf.offsetInBytes,
    );
  }

  static RustBuffer lower(SpanTrack value) {
    final total_length =
        FfiConverterOptionalString.allocationSize(value.sid) +
        FfiConverterTrackKind.allocationSize(value.kind) +
        FfiConverterTrackSource.allocationSize(value.source) +
        FfiConverterOptionalString.allocationSize(value.remoteIdentity) +
        0;
    final buf = Uint8List(total_length);
    write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(SpanTrack value, Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    new_offset += FfiConverterOptionalString.write(
      value.sid,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterTrackKind.write(
      value.kind,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterTrackSource.write(
      value.source,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalString.write(
      value.remoteIdentity,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset - buf.offsetInBytes;
  }

  static int allocationSize(SpanTrack value) {
    return FfiConverterOptionalString.allocationSize(value.sid) +
        FfiConverterTrackKind.allocationSize(value.kind) +
        FfiConverterTrackSource.allocationSize(value.source) +
        FfiConverterOptionalString.allocationSize(value.remoteIdentity) +
        0;
  }
}

class TraceContext {
  final String traceId;
  final int spanId;
  TraceContext({required this.traceId, required this.spanId});
}

class FfiConverterTraceContext {
  static TraceContext lift(RustBuffer buf) {
    return FfiConverterTraceContext.read(buf.asUint8List()).value;
  }

  static LiftRetVal<TraceContext> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final traceId_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final traceId = traceId_lifted.value;
    new_offset += traceId_lifted.bytesRead;
    final spanId_lifted = FfiConverterUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final spanId = spanId_lifted.value;
    new_offset += spanId_lifted.bytesRead;
    return LiftRetVal(
      TraceContext(traceId: traceId, spanId: spanId),
      new_offset - buf.offsetInBytes,
    );
  }

  static RustBuffer lower(TraceContext value) {
    final total_length =
        FfiConverterString.allocationSize(value.traceId) +
        FfiConverterUInt64.allocationSize(value.spanId) +
        0;
    final buf = Uint8List(total_length);
    write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(TraceContext value, Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    new_offset += FfiConverterString.write(
      value.traceId,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterUInt64.write(
      value.spanId,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset - buf.offsetInBytes;
  }

  static int allocationSize(TraceContext value) {
    return FfiConverterString.allocationSize(value.traceId) +
        FfiConverterUInt64.allocationSize(value.spanId) +
        0;
  }
}

class ExportRequest {
  final String url;
  final Map<String, String> headers;
  final Uint8List body;
  ExportRequest({required this.url, required this.headers, required this.body});
}

class FfiConverterExportRequest {
  static ExportRequest lift(RustBuffer buf) {
    return FfiConverterExportRequest.read(buf.asUint8List()).value;
  }

  static LiftRetVal<ExportRequest> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final url_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final url = url_lifted.value;
    new_offset += url_lifted.bytesRead;
    final headers_lifted = FfiConverterMapStringToString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final headers = headers_lifted.value;
    new_offset += headers_lifted.bytesRead;
    final body_lifted = FfiConverterUint8List.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final body = body_lifted.value;
    new_offset += body_lifted.bytesRead;
    return LiftRetVal(
      ExportRequest(url: url, headers: headers, body: body),
      new_offset - buf.offsetInBytes,
    );
  }

  static RustBuffer lower(ExportRequest value) {
    final total_length =
        FfiConverterString.allocationSize(value.url) +
        FfiConverterMapStringToString.allocationSize(value.headers) +
        FfiConverterUint8List.allocationSize(value.body) +
        0;
    final buf = Uint8List(total_length);
    write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(ExportRequest value, Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    new_offset += FfiConverterString.write(
      value.url,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterMapStringToString.write(
      value.headers,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterUint8List.write(
      value.body,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset - buf.offsetInBytes;
  }

  static int allocationSize(ExportRequest value) {
    return FfiConverterString.allocationSize(value.url) +
        FfiConverterMapStringToString.allocationSize(value.headers) +
        FfiConverterUint8List.allocationSize(value.body) +
        0;
  }
}

class ExportResponse {
  final int status;
  final Map<String, String> headers;
  final Uint8List body;
  ExportResponse({
    required this.status,
    required this.headers,
    required this.body,
  });
}

class FfiConverterExportResponse {
  static ExportResponse lift(RustBuffer buf) {
    return FfiConverterExportResponse.read(buf.asUint8List()).value;
  }

  static LiftRetVal<ExportResponse> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final status_lifted = FfiConverterUInt16.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final status = status_lifted.value;
    new_offset += status_lifted.bytesRead;
    final headers_lifted = FfiConverterMapStringToString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final headers = headers_lifted.value;
    new_offset += headers_lifted.bytesRead;
    final body_lifted = FfiConverterUint8List.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final body = body_lifted.value;
    new_offset += body_lifted.bytesRead;
    return LiftRetVal(
      ExportResponse(status: status, headers: headers, body: body),
      new_offset - buf.offsetInBytes,
    );
  }

  static RustBuffer lower(ExportResponse value) {
    final total_length =
        FfiConverterUInt16.allocationSize(value.status) +
        FfiConverterMapStringToString.allocationSize(value.headers) +
        FfiConverterUint8List.allocationSize(value.body) +
        0;
    final buf = Uint8List(total_length);
    write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(ExportResponse value, Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    new_offset += FfiConverterUInt16.write(
      value.status,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterMapStringToString.write(
      value.headers,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterUint8List.write(
      value.body,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset - buf.offsetInBytes;
  }

  static int allocationSize(ExportResponse value) {
    return FfiConverterUInt16.allocationSize(value.status) +
        FfiConverterMapStringToString.allocationSize(value.headers) +
        FfiConverterUint8List.allocationSize(value.body) +
        0;
  }
}

enum AppState { foreground, background }

class FfiConverterAppState {
  static LiftRetVal<AppState> read(Uint8List buf) {
    final index = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    switch (index) {
      case 1:
        return LiftRetVal(AppState.foreground, 4);
      case 2:
        return LiftRetVal(AppState.background, 4);
      default:
        throw UniffiInternalError(
          UniffiInternalError.unexpectedEnumCase,
          "Unable to determine enum variant",
        );
    }
  }

  static AppState lift(RustBuffer buffer) {
    return FfiConverterAppState.read(buffer.asUint8List()).value;
  }

  static RustBuffer lower(AppState input) {
    return toRustBuffer(createUint8ListFromInt(input.index + 1));
  }

  static int allocationSize(AppState _value) {
    return 4;
  }

  static int write(AppState value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, value.index + 1);
    return 4;
  }
}

enum AudioOutput {
  speaker,
  receiver,
  wiredHeadset,
  bluetooth,
  carAudio,
  airPlay,
  hdmi,
  usb,
  other,
}

class FfiConverterAudioOutput {
  static LiftRetVal<AudioOutput> read(Uint8List buf) {
    final index = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    switch (index) {
      case 1:
        return LiftRetVal(AudioOutput.speaker, 4);
      case 2:
        return LiftRetVal(AudioOutput.receiver, 4);
      case 3:
        return LiftRetVal(AudioOutput.wiredHeadset, 4);
      case 4:
        return LiftRetVal(AudioOutput.bluetooth, 4);
      case 5:
        return LiftRetVal(AudioOutput.carAudio, 4);
      case 6:
        return LiftRetVal(AudioOutput.airPlay, 4);
      case 7:
        return LiftRetVal(AudioOutput.hdmi, 4);
      case 8:
        return LiftRetVal(AudioOutput.usb, 4);
      case 9:
        return LiftRetVal(AudioOutput.other, 4);
      default:
        throw UniffiInternalError(
          UniffiInternalError.unexpectedEnumCase,
          "Unable to determine enum variant",
        );
    }
  }

  static AudioOutput lift(RustBuffer buffer) {
    return FfiConverterAudioOutput.read(buffer.asUint8List()).value;
  }

  static RustBuffer lower(AudioOutput input) {
    return toRustBuffer(createUint8ListFromInt(input.index + 1));
  }

  static int allocationSize(AudioOutput _value) {
    return 4;
  }

  static int write(AudioOutput value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, value.index + 1);
    return 4;
  }
}

enum AudioRouteReason {
  newDevice,
  oldDeviceUnavailable,
  categoryChange,
  override,
  wakeFromSleep,
  noSuitableRoute,
  routeConfigurationChange,
  unknown,
}

class FfiConverterAudioRouteReason {
  static LiftRetVal<AudioRouteReason> read(Uint8List buf) {
    final index = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    switch (index) {
      case 1:
        return LiftRetVal(AudioRouteReason.newDevice, 4);
      case 2:
        return LiftRetVal(AudioRouteReason.oldDeviceUnavailable, 4);
      case 3:
        return LiftRetVal(AudioRouteReason.categoryChange, 4);
      case 4:
        return LiftRetVal(AudioRouteReason.override, 4);
      case 5:
        return LiftRetVal(AudioRouteReason.wakeFromSleep, 4);
      case 6:
        return LiftRetVal(AudioRouteReason.noSuitableRoute, 4);
      case 7:
        return LiftRetVal(AudioRouteReason.routeConfigurationChange, 4);
      case 8:
        return LiftRetVal(AudioRouteReason.unknown, 4);
      default:
        throw UniffiInternalError(
          UniffiInternalError.unexpectedEnumCase,
          "Unable to determine enum variant",
        );
    }
  }

  static AudioRouteReason lift(RustBuffer buffer) {
    return FfiConverterAudioRouteReason.read(buffer.asUint8List()).value;
  }

  static RustBuffer lower(AudioRouteReason input) {
    return toRustBuffer(createUint8ListFromInt(input.index + 1));
  }

  static int allocationSize(AudioRouteReason _value) {
    return 4;
  }

  static int write(AudioRouteReason value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, value.index + 1);
    return 4;
  }
}

enum CaptureDevice { camera, microphone, screenShare }

class FfiConverterCaptureDevice {
  static LiftRetVal<CaptureDevice> read(Uint8List buf) {
    final index = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    switch (index) {
      case 1:
        return LiftRetVal(CaptureDevice.camera, 4);
      case 2:
        return LiftRetVal(CaptureDevice.microphone, 4);
      case 3:
        return LiftRetVal(CaptureDevice.screenShare, 4);
      default:
        throw UniffiInternalError(
          UniffiInternalError.unexpectedEnumCase,
          "Unable to determine enum variant",
        );
    }
  }

  static CaptureDevice lift(RustBuffer buffer) {
    return FfiConverterCaptureDevice.read(buffer.asUint8List()).value;
  }

  static RustBuffer lower(CaptureDevice input) {
    return toRustBuffer(createUint8ListFromInt(input.index + 1));
  }

  static int allocationSize(CaptureDevice _value) {
    return 4;
  }

  static int write(CaptureDevice value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, value.index + 1);
    return 4;
  }
}

enum CaptureFailure { permissionDenied, notFound, inUse, disconnected, other }

class FfiConverterCaptureFailure {
  static LiftRetVal<CaptureFailure> read(Uint8List buf) {
    final index = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    switch (index) {
      case 1:
        return LiftRetVal(CaptureFailure.permissionDenied, 4);
      case 2:
        return LiftRetVal(CaptureFailure.notFound, 4);
      case 3:
        return LiftRetVal(CaptureFailure.inUse, 4);
      case 4:
        return LiftRetVal(CaptureFailure.disconnected, 4);
      case 5:
        return LiftRetVal(CaptureFailure.other, 4);
      default:
        throw UniffiInternalError(
          UniffiInternalError.unexpectedEnumCase,
          "Unable to determine enum variant",
        );
    }
  }

  static CaptureFailure lift(RustBuffer buffer) {
    return FfiConverterCaptureFailure.read(buffer.asUint8List()).value;
  }

  static RustBuffer lower(CaptureFailure input) {
    return toRustBuffer(createUint8ListFromInt(input.index + 1));
  }

  static int allocationSize(CaptureFailure _value) {
    return 4;
  }

  static int write(CaptureFailure value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, value.index + 1);
    return 4;
  }
}

abstract class DeviceEvent {
  RustBuffer lower();
  int allocationSize();
  int write(Uint8List buf);
}

class FfiConverterDeviceEvent {
  static DeviceEvent lift(RustBuffer buffer) {
    return FfiConverterDeviceEvent.read(buffer.asUint8List()).value;
  }

  static LiftRetVal<DeviceEvent> read(Uint8List buf) {
    final index = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    final subview = Uint8List.view(buf.buffer, buf.offsetInBytes + 4);
    switch (index) {
      case 1:
        final lifted = AudioRouteChangedDeviceEvent.read(subview);
        return LiftRetVal<DeviceEvent>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 2:
        final lifted = AudioInterruptionDeviceEvent.read(subview);
        return LiftRetVal<DeviceEvent>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 3:
        final lifted = CaptureFailedDeviceEvent.read(subview);
        return LiftRetVal<DeviceEvent>(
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

  static RustBuffer lower(DeviceEvent value) {
    return value.lower();
  }

  static int allocationSize(DeviceEvent value) {
    return value.allocationSize();
  }

  static int write(DeviceEvent value, Uint8List buf) {
    return value.write(buf) - buf.offsetInBytes;
  }
}

class AudioRouteChangedDeviceEvent extends DeviceEvent {
  final List<AudioOutput> outputs;
  final AudioRouteReason reason;
  AudioRouteChangedDeviceEvent({
    required List<AudioOutput> this.outputs,
    required AudioRouteReason this.reason,
  });
  AudioRouteChangedDeviceEvent._(
    List<AudioOutput> this.outputs,
    AudioRouteReason this.reason,
  );
  static LiftRetVal<AudioRouteChangedDeviceEvent> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final outputs_lifted = FfiConverterSequenceAudioOutput.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final outputs = outputs_lifted.value;
    new_offset += outputs_lifted.bytesRead;
    final reason_lifted = FfiConverterAudioRouteReason.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final reason = reason_lifted.value;
    new_offset += reason_lifted.bytesRead;
    return LiftRetVal(
      AudioRouteChangedDeviceEvent._(outputs, reason),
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
    return FfiConverterSequenceAudioOutput.allocationSize(outputs) +
        FfiConverterAudioRouteReason.allocationSize(reason) +
        4;
  }

  @override
  int write(Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, 1);
    int new_offset = buf.offsetInBytes + 4;
    new_offset += FfiConverterSequenceAudioOutput.write(
      outputs,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterAudioRouteReason.write(
      reason,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset;
  }
}

class AudioInterruptionDeviceEvent extends DeviceEvent {
  final bool began;
  AudioInterruptionDeviceEvent(bool this.began);
  AudioInterruptionDeviceEvent._(bool this.began);
  static LiftRetVal<AudioInterruptionDeviceEvent> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final began_lifted = FfiConverterBool.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final began = began_lifted.value;
    new_offset += began_lifted.bytesRead;
    return LiftRetVal(AudioInterruptionDeviceEvent._(began), new_offset);
  }

  @override
  RustBuffer lower() {
    final buf = Uint8List(allocationSize());
    write(buf);
    return toRustBuffer(buf);
  }

  @override
  int allocationSize() {
    return FfiConverterBool.allocationSize(began) + 4;
  }

  @override
  int write(Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, 2);
    int new_offset = buf.offsetInBytes + 4;
    new_offset += FfiConverterBool.write(
      began,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset;
  }
}

class CaptureFailedDeviceEvent extends DeviceEvent {
  final CaptureDevice device;
  final CaptureFailure reason;
  CaptureFailedDeviceEvent({
    required CaptureDevice this.device,
    required CaptureFailure this.reason,
  });
  CaptureFailedDeviceEvent._(
    CaptureDevice this.device,
    CaptureFailure this.reason,
  );
  static LiftRetVal<CaptureFailedDeviceEvent> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final device_lifted = FfiConverterCaptureDevice.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final device = device_lifted.value;
    new_offset += device_lifted.bytesRead;
    final reason_lifted = FfiConverterCaptureFailure.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final reason = reason_lifted.value;
    new_offset += reason_lifted.bytesRead;
    return LiftRetVal(CaptureFailedDeviceEvent._(device, reason), new_offset);
  }

  @override
  RustBuffer lower() {
    final buf = Uint8List(allocationSize());
    write(buf);
    return toRustBuffer(buf);
  }

  @override
  int allocationSize() {
    return FfiConverterCaptureDevice.allocationSize(device) +
        FfiConverterCaptureFailure.allocationSize(reason) +
        4;
  }

  @override
  int write(Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, 3);
    int new_offset = buf.offsetInBytes + 4;
    new_offset += FfiConverterCaptureDevice.write(
      device,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterCaptureFailure.write(
      reason,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset;
  }
}

enum MemoryPressure { normal, warning, critical }

class FfiConverterMemoryPressure {
  static LiftRetVal<MemoryPressure> read(Uint8List buf) {
    final index = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    switch (index) {
      case 1:
        return LiftRetVal(MemoryPressure.normal, 4);
      case 2:
        return LiftRetVal(MemoryPressure.warning, 4);
      case 3:
        return LiftRetVal(MemoryPressure.critical, 4);
      default:
        throw UniffiInternalError(
          UniffiInternalError.unexpectedEnumCase,
          "Unable to determine enum variant",
        );
    }
  }

  static MemoryPressure lift(RustBuffer buffer) {
    return FfiConverterMemoryPressure.read(buffer.asUint8List()).value;
  }

  static RustBuffer lower(MemoryPressure input) {
    return toRustBuffer(createUint8ListFromInt(input.index + 1));
  }

  static int allocationSize(MemoryPressure _value) {
    return 4;
  }

  static int write(MemoryPressure value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, value.index + 1);
    return 4;
  }
}

enum NetworkType {
  unknown,
  wifi,
  cell,
  wired,
  vpn,
  bluetooth,
  other,
  unavailable,
}

class FfiConverterNetworkType {
  static LiftRetVal<NetworkType> read(Uint8List buf) {
    final index = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    switch (index) {
      case 1:
        return LiftRetVal(NetworkType.unknown, 4);
      case 2:
        return LiftRetVal(NetworkType.wifi, 4);
      case 3:
        return LiftRetVal(NetworkType.cell, 4);
      case 4:
        return LiftRetVal(NetworkType.wired, 4);
      case 5:
        return LiftRetVal(NetworkType.vpn, 4);
      case 6:
        return LiftRetVal(NetworkType.bluetooth, 4);
      case 7:
        return LiftRetVal(NetworkType.other, 4);
      case 8:
        return LiftRetVal(NetworkType.unavailable, 4);
      default:
        throw UniffiInternalError(
          UniffiInternalError.unexpectedEnumCase,
          "Unable to determine enum variant",
        );
    }
  }

  static NetworkType lift(RustBuffer buffer) {
    return FfiConverterNetworkType.read(buffer.asUint8List()).value;
  }

  static RustBuffer lower(NetworkType input) {
    return toRustBuffer(createUint8ListFromInt(input.index + 1));
  }

  static int allocationSize(NetworkType _value) {
    return 4;
  }

  static int write(NetworkType value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, value.index + 1);
    return 4;
  }
}

enum ThermalState { unknown, nominal, fair, serious, critical }

class FfiConverterThermalState {
  static LiftRetVal<ThermalState> read(Uint8List buf) {
    final index = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    switch (index) {
      case 1:
        return LiftRetVal(ThermalState.unknown, 4);
      case 2:
        return LiftRetVal(ThermalState.nominal, 4);
      case 3:
        return LiftRetVal(ThermalState.fair, 4);
      case 4:
        return LiftRetVal(ThermalState.serious, 4);
      case 5:
        return LiftRetVal(ThermalState.critical, 4);
      default:
        throw UniffiInternalError(
          UniffiInternalError.unexpectedEnumCase,
          "Unable to determine enum variant",
        );
    }
  }

  static ThermalState lift(RustBuffer buffer) {
    return FfiConverterThermalState.read(buffer.asUint8List()).value;
  }

  static RustBuffer lower(ThermalState input) {
    return toRustBuffer(createUint8ListFromInt(input.index + 1));
  }

  static int allocationSize(ThermalState _value) {
    return 4;
  }

  static int write(ThermalState value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, value.index + 1);
    return 4;
  }
}

abstract class AttributeValue {
  RustBuffer lower();
  int allocationSize();
  int write(Uint8List buf);
}

class FfiConverterAttributeValue {
  static AttributeValue lift(RustBuffer buffer) {
    return FfiConverterAttributeValue.read(buffer.asUint8List()).value;
  }

  static LiftRetVal<AttributeValue> read(Uint8List buf) {
    final index = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    final subview = Uint8List.view(buf.buffer, buf.offsetInBytes + 4);
    switch (index) {
      case 1:
        final lifted = StrAttributeValue.read(subview);
        return LiftRetVal<AttributeValue>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 2:
        final lifted = IntAttributeValue.read(subview);
        return LiftRetVal<AttributeValue>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 3:
        final lifted = DoubleAttributeValue.read(subview);
        return LiftRetVal<AttributeValue>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 4:
        final lifted = BoolAttributeValue.read(subview);
        return LiftRetVal<AttributeValue>(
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

  static RustBuffer lower(AttributeValue value) {
    return value.lower();
  }

  static int allocationSize(AttributeValue value) {
    return value.allocationSize();
  }

  static int write(AttributeValue value, Uint8List buf) {
    return value.write(buf) - buf.offsetInBytes;
  }
}

class StrAttributeValue extends AttributeValue {
  final String v0;
  StrAttributeValue(String this.v0);
  StrAttributeValue._(String this.v0);
  static LiftRetVal<StrAttributeValue> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final v0_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final v0 = v0_lifted.value;
    new_offset += v0_lifted.bytesRead;
    return LiftRetVal(StrAttributeValue._(v0), new_offset);
  }

  @override
  RustBuffer lower() {
    final buf = Uint8List(allocationSize());
    write(buf);
    return toRustBuffer(buf);
  }

  @override
  int allocationSize() {
    return FfiConverterString.allocationSize(v0) + 4;
  }

  @override
  int write(Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, 1);
    int new_offset = buf.offsetInBytes + 4;
    new_offset += FfiConverterString.write(
      v0,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset;
  }
}

class IntAttributeValue extends AttributeValue {
  final int v0;
  IntAttributeValue(int this.v0);
  IntAttributeValue._(int this.v0);
  static LiftRetVal<IntAttributeValue> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final v0_lifted = FfiConverterInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final v0 = v0_lifted.value;
    new_offset += v0_lifted.bytesRead;
    return LiftRetVal(IntAttributeValue._(v0), new_offset);
  }

  @override
  RustBuffer lower() {
    final buf = Uint8List(allocationSize());
    write(buf);
    return toRustBuffer(buf);
  }

  @override
  int allocationSize() {
    return FfiConverterInt64.allocationSize(v0) + 4;
  }

  @override
  int write(Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, 2);
    int new_offset = buf.offsetInBytes + 4;
    new_offset += FfiConverterInt64.write(
      v0,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset;
  }
}

class DoubleAttributeValue extends AttributeValue {
  final double v0;
  DoubleAttributeValue(double this.v0);
  DoubleAttributeValue._(double this.v0);
  static LiftRetVal<DoubleAttributeValue> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final v0_lifted = FfiConverterDouble64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final v0 = v0_lifted.value;
    new_offset += v0_lifted.bytesRead;
    return LiftRetVal(DoubleAttributeValue._(v0), new_offset);
  }

  @override
  RustBuffer lower() {
    final buf = Uint8List(allocationSize());
    write(buf);
    return toRustBuffer(buf);
  }

  @override
  int allocationSize() {
    return FfiConverterDouble64.allocationSize(v0) + 4;
  }

  @override
  int write(Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, 3);
    int new_offset = buf.offsetInBytes + 4;
    new_offset += FfiConverterDouble64.write(
      v0,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset;
  }
}

class BoolAttributeValue extends AttributeValue {
  final bool v0;
  BoolAttributeValue(bool this.v0);
  BoolAttributeValue._(bool this.v0);
  static LiftRetVal<BoolAttributeValue> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final v0_lifted = FfiConverterBool.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final v0 = v0_lifted.value;
    new_offset += v0_lifted.bytesRead;
    return LiftRetVal(BoolAttributeValue._(v0), new_offset);
  }

  @override
  RustBuffer lower() {
    final buf = Uint8List(allocationSize());
    write(buf);
    return toRustBuffer(buf);
  }

  @override
  int allocationSize() {
    return FfiConverterBool.allocationSize(v0) + 4;
  }

  @override
  int write(Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, 4);
    int new_offset = buf.offsetInBytes + 4;
    new_offset += FfiConverterBool.write(
      v0,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset;
  }
}

enum LogSource { sdk, ffi, webRtc }

class FfiConverterLogSource {
  static LiftRetVal<LogSource> read(Uint8List buf) {
    final index = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    switch (index) {
      case 1:
        return LiftRetVal(LogSource.sdk, 4);
      case 2:
        return LiftRetVal(LogSource.ffi, 4);
      case 3:
        return LiftRetVal(LogSource.webRtc, 4);
      default:
        throw UniffiInternalError(
          UniffiInternalError.unexpectedEnumCase,
          "Unable to determine enum variant",
        );
    }
  }

  static LogSource lift(RustBuffer buffer) {
    return FfiConverterLogSource.read(buffer.asUint8List()).value;
  }

  static RustBuffer lower(LogSource input) {
    return toRustBuffer(createUint8ListFromInt(input.index + 1));
  }

  static int allocationSize(LogSource _value) {
    return 4;
  }

  static int write(LogSource value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, value.index + 1);
    return 4;
  }
}

enum Severity { trace, debug, info, warn, error }

class FfiConverterSeverity {
  static LiftRetVal<Severity> read(Uint8List buf) {
    final index = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    switch (index) {
      case 1:
        return LiftRetVal(Severity.trace, 4);
      case 2:
        return LiftRetVal(Severity.debug, 4);
      case 3:
        return LiftRetVal(Severity.info, 4);
      case 4:
        return LiftRetVal(Severity.warn, 4);
      case 5:
        return LiftRetVal(Severity.error, 4);
      default:
        throw UniffiInternalError(
          UniffiInternalError.unexpectedEnumCase,
          "Unable to determine enum variant",
        );
    }
  }

  static Severity lift(RustBuffer buffer) {
    return FfiConverterSeverity.read(buffer.asUint8List()).value;
  }

  static RustBuffer lower(Severity input) {
    return toRustBuffer(createUint8ListFromInt(input.index + 1));
  }

  static int allocationSize(Severity _value) {
    return 4;
  }

  static int write(Severity value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, value.index + 1);
    return 4;
  }
}

enum StreamDirection { inbound, outbound }

class FfiConverterStreamDirection {
  static LiftRetVal<StreamDirection> read(Uint8List buf) {
    final index = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    switch (index) {
      case 1:
        return LiftRetVal(StreamDirection.inbound, 4);
      case 2:
        return LiftRetVal(StreamDirection.outbound, 4);
      default:
        throw UniffiInternalError(
          UniffiInternalError.unexpectedEnumCase,
          "Unable to determine enum variant",
        );
    }
  }

  static StreamDirection lift(RustBuffer buffer) {
    return FfiConverterStreamDirection.read(buffer.asUint8List()).value;
  }

  static RustBuffer lower(StreamDirection input) {
    return toRustBuffer(createUint8ListFromInt(input.index + 1));
  }

  static int allocationSize(StreamDirection _value) {
    return 4;
  }

  static int write(StreamDirection value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, value.index + 1);
    return 4;
  }
}

enum TrackKind { audio, video }

class FfiConverterTrackKind {
  static LiftRetVal<TrackKind> read(Uint8List buf) {
    final index = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    switch (index) {
      case 1:
        return LiftRetVal(TrackKind.audio, 4);
      case 2:
        return LiftRetVal(TrackKind.video, 4);
      default:
        throw UniffiInternalError(
          UniffiInternalError.unexpectedEnumCase,
          "Unable to determine enum variant",
        );
    }
  }

  static TrackKind lift(RustBuffer buffer) {
    return FfiConverterTrackKind.read(buffer.asUint8List()).value;
  }

  static RustBuffer lower(TrackKind input) {
    return toRustBuffer(createUint8ListFromInt(input.index + 1));
  }

  static int allocationSize(TrackKind _value) {
    return 4;
  }

  static int write(TrackKind value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, value.index + 1);
    return 4;
  }
}

enum DisconnectReason {
  unknown,
  clientInitiated,
  duplicateIdentity,
  serverShutdown,
  participantRemoved,
  roomDeleted,
  stateMismatch,
  joinFailure,
  migration,
  signalClose,
  roomClosed,
  userUnavailable,
  userRejected,
  sipTrunkFailure,
  connectionTimeout,
  mediaFailure,
  agentError,
  reconnectFailed,
}

class FfiConverterDisconnectReason {
  static LiftRetVal<DisconnectReason> read(Uint8List buf) {
    final index = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    switch (index) {
      case 1:
        return LiftRetVal(DisconnectReason.unknown, 4);
      case 2:
        return LiftRetVal(DisconnectReason.clientInitiated, 4);
      case 3:
        return LiftRetVal(DisconnectReason.duplicateIdentity, 4);
      case 4:
        return LiftRetVal(DisconnectReason.serverShutdown, 4);
      case 5:
        return LiftRetVal(DisconnectReason.participantRemoved, 4);
      case 6:
        return LiftRetVal(DisconnectReason.roomDeleted, 4);
      case 7:
        return LiftRetVal(DisconnectReason.stateMismatch, 4);
      case 8:
        return LiftRetVal(DisconnectReason.joinFailure, 4);
      case 9:
        return LiftRetVal(DisconnectReason.migration, 4);
      case 10:
        return LiftRetVal(DisconnectReason.signalClose, 4);
      case 11:
        return LiftRetVal(DisconnectReason.roomClosed, 4);
      case 12:
        return LiftRetVal(DisconnectReason.userUnavailable, 4);
      case 13:
        return LiftRetVal(DisconnectReason.userRejected, 4);
      case 14:
        return LiftRetVal(DisconnectReason.sipTrunkFailure, 4);
      case 15:
        return LiftRetVal(DisconnectReason.connectionTimeout, 4);
      case 16:
        return LiftRetVal(DisconnectReason.mediaFailure, 4);
      case 17:
        return LiftRetVal(DisconnectReason.agentError, 4);
      case 18:
        return LiftRetVal(DisconnectReason.reconnectFailed, 4);
      default:
        throw UniffiInternalError(
          UniffiInternalError.unexpectedEnumCase,
          "Unable to determine enum variant",
        );
    }
  }

  static DisconnectReason lift(RustBuffer buffer) {
    return FfiConverterDisconnectReason.read(buffer.asUint8List()).value;
  }

  static RustBuffer lower(DisconnectReason input) {
    return toRustBuffer(createUint8ListFromInt(input.index + 1));
  }

  static int allocationSize(DisconnectReason _value) {
    return 4;
  }

  static int write(DisconnectReason value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, value.index + 1);
    return 4;
  }
}

enum SpanOutcome { ok, error, cancelled }

class FfiConverterSpanOutcome {
  static LiftRetVal<SpanOutcome> read(Uint8List buf) {
    final index = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    switch (index) {
      case 1:
        return LiftRetVal(SpanOutcome.ok, 4);
      case 2:
        return LiftRetVal(SpanOutcome.error, 4);
      case 3:
        return LiftRetVal(SpanOutcome.cancelled, 4);
      default:
        throw UniffiInternalError(
          UniffiInternalError.unexpectedEnumCase,
          "Unable to determine enum variant",
        );
    }
  }

  static SpanOutcome lift(RustBuffer buffer) {
    return FfiConverterSpanOutcome.read(buffer.asUint8List()).value;
  }

  static RustBuffer lower(SpanOutcome input) {
    return toRustBuffer(createUint8ListFromInt(input.index + 1));
  }

  static int allocationSize(SpanOutcome _value) {
    return 4;
  }

  static int write(SpanOutcome value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, value.index + 1);
    return 4;
  }
}

enum TelemetryStatus { ok, held, paused, throttled, waiting, off }

class FfiConverterTelemetryStatus {
  static LiftRetVal<TelemetryStatus> read(Uint8List buf) {
    final index = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    switch (index) {
      case 1:
        return LiftRetVal(TelemetryStatus.ok, 4);
      case 2:
        return LiftRetVal(TelemetryStatus.held, 4);
      case 3:
        return LiftRetVal(TelemetryStatus.paused, 4);
      case 4:
        return LiftRetVal(TelemetryStatus.throttled, 4);
      case 5:
        return LiftRetVal(TelemetryStatus.waiting, 4);
      case 6:
        return LiftRetVal(TelemetryStatus.off, 4);
      default:
        throw UniffiInternalError(
          UniffiInternalError.unexpectedEnumCase,
          "Unable to determine enum variant",
        );
    }
  }

  static TelemetryStatus lift(RustBuffer buffer) {
    return FfiConverterTelemetryStatus.read(buffer.asUint8List()).value;
  }

  static RustBuffer lower(TelemetryStatus input) {
    return toRustBuffer(createUint8ListFromInt(input.index + 1));
  }

  static int allocationSize(TelemetryStatus _value) {
    return 4;
  }

  static int write(TelemetryStatus value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, value.index + 1);
    return 4;
  }
}

enum Instrument { device, logs, rtc, room }

class FfiConverterInstrument {
  static LiftRetVal<Instrument> read(Uint8List buf) {
    final index = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    switch (index) {
      case 1:
        return LiftRetVal(Instrument.device, 4);
      case 2:
        return LiftRetVal(Instrument.logs, 4);
      case 3:
        return LiftRetVal(Instrument.rtc, 4);
      case 4:
        return LiftRetVal(Instrument.room, 4);
      default:
        throw UniffiInternalError(
          UniffiInternalError.unexpectedEnumCase,
          "Unable to determine enum variant",
        );
    }
  }

  static Instrument lift(RustBuffer buffer) {
    return FfiConverterInstrument.read(buffer.asUint8List()).value;
  }

  static RustBuffer lower(Instrument input) {
    return toRustBuffer(createUint8ListFromInt(input.index + 1));
  }

  static int allocationSize(Instrument _value) {
    return 4;
  }

  static int write(Instrument value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, value.index + 1);
    return 4;
  }
}

enum Sdk { swift, android, flutter, reactNative, unity, rust }

class FfiConverterSdk {
  static LiftRetVal<Sdk> read(Uint8List buf) {
    final index = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    switch (index) {
      case 1:
        return LiftRetVal(Sdk.swift, 4);
      case 2:
        return LiftRetVal(Sdk.android, 4);
      case 3:
        return LiftRetVal(Sdk.flutter, 4);
      case 4:
        return LiftRetVal(Sdk.reactNative, 4);
      case 5:
        return LiftRetVal(Sdk.unity, 4);
      case 6:
        return LiftRetVal(Sdk.rust, 4);
      default:
        throw UniffiInternalError(
          UniffiInternalError.unexpectedEnumCase,
          "Unable to determine enum variant",
        );
    }
  }

  static Sdk lift(RustBuffer buffer) {
    return FfiConverterSdk.read(buffer.asUint8List()).value;
  }

  static RustBuffer lower(Sdk input) {
    return toRustBuffer(createUint8ListFromInt(input.index + 1));
  }

  static int allocationSize(Sdk _value) {
    return 4;
  }

  static int write(Sdk value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, value.index + 1);
    return 4;
  }
}

abstract class SpanName {
  RustBuffer lower();
  int allocationSize();
  int write(Uint8List buf);
}

class FfiConverterSpanName {
  static SpanName lift(RustBuffer buffer) {
    return FfiConverterSpanName.read(buffer.asUint8List()).value;
  }

  static LiftRetVal<SpanName> read(Uint8List buf) {
    final index = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    final subview = Uint8List.view(buf.buffer, buf.offsetInBytes + 4);
    switch (index) {
      case 1:
        final lifted = ConnectSpanName.read(subview);
        return LiftRetVal<SpanName>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 2:
        final lifted = ReconnectSpanName.read(subview);
        return LiftRetVal<SpanName>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 3:
        final lifted = PublishSpanName.read(subview);
        return LiftRetVal<SpanName>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 4:
        final lifted = SubscribeSpanName.read(subview);
        return LiftRetVal<SpanName>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 5:
        final lifted = CustomSpanName.read(subview);
        return LiftRetVal<SpanName>(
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

  static RustBuffer lower(SpanName value) {
    return value.lower();
  }

  static int allocationSize(SpanName value) {
    return value.allocationSize();
  }

  static int write(SpanName value, Uint8List buf) {
    return value.write(buf) - buf.offsetInBytes;
  }
}

class ConnectSpanName extends SpanName {
  ConnectSpanName();
  ConnectSpanName._();
  static LiftRetVal<ConnectSpanName> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    return LiftRetVal(ConnectSpanName._(), new_offset);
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
}

class ReconnectSpanName extends SpanName {
  final TelemetryReconnectReason reason;
  ReconnectSpanName(TelemetryReconnectReason this.reason);
  ReconnectSpanName._(TelemetryReconnectReason this.reason);
  static LiftRetVal<ReconnectSpanName> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final reason_lifted = FfiConverterTelemetryReconnectReason.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final reason = reason_lifted.value;
    new_offset += reason_lifted.bytesRead;
    return LiftRetVal(ReconnectSpanName._(reason), new_offset);
  }

  @override
  RustBuffer lower() {
    final buf = Uint8List(allocationSize());
    write(buf);
    return toRustBuffer(buf);
  }

  @override
  int allocationSize() {
    return FfiConverterTelemetryReconnectReason.allocationSize(reason) + 4;
  }

  @override
  int write(Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, 2);
    int new_offset = buf.offsetInBytes + 4;
    new_offset += FfiConverterTelemetryReconnectReason.write(
      reason,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset;
  }
}

class PublishSpanName extends SpanName {
  PublishSpanName();
  PublishSpanName._();
  static LiftRetVal<PublishSpanName> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    return LiftRetVal(PublishSpanName._(), new_offset);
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
}

class SubscribeSpanName extends SpanName {
  SubscribeSpanName();
  SubscribeSpanName._();
  static LiftRetVal<SubscribeSpanName> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    return LiftRetVal(SubscribeSpanName._(), new_offset);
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
}

class CustomSpanName extends SpanName {
  final String name;
  CustomSpanName(String this.name);
  CustomSpanName._(String this.name);
  static LiftRetVal<CustomSpanName> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final name_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final name = name_lifted.value;
    new_offset += name_lifted.bytesRead;
    return LiftRetVal(CustomSpanName._(name), new_offset);
  }

  @override
  RustBuffer lower() {
    final buf = Uint8List(allocationSize());
    write(buf);
    return toRustBuffer(buf);
  }

  @override
  int allocationSize() {
    return FfiConverterString.allocationSize(name) + 4;
  }

  @override
  int write(Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, 5);
    int new_offset = buf.offsetInBytes + 4;
    new_offset += FfiConverterString.write(
      name,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset;
  }
}

abstract class SpanStep {
  RustBuffer lower();
  int allocationSize();
  int write(Uint8List buf);
}

class FfiConverterSpanStep {
  static SpanStep lift(RustBuffer buffer) {
    return FfiConverterSpanStep.read(buffer.asUint8List()).value;
  }

  static LiftRetVal<SpanStep> read(Uint8List buf) {
    final index = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    final subview = Uint8List.view(buf.buffer, buf.offsetInBytes + 4);
    switch (index) {
      case 1:
        final lifted = WsOpenSpanStep.read(subview);
        return LiftRetVal<SpanStep>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 2:
        final lifted = SignalSpanStep.read(subview);
        return LiftRetVal<SpanStep>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 3:
        final lifted = JoinRecvSpanStep.read(subview);
        return LiftRetVal<SpanStep>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 4:
        final lifted = PcCreatedSpanStep.read(subview);
        return LiftRetVal<SpanStep>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 5:
        final lifted = OfferSentSpanStep.read(subview);
        return LiftRetVal<SpanStep>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 6:
        final lifted = AnswerSentSpanStep.read(subview);
        return LiftRetVal<SpanStep>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 7:
        final lifted = EngineSpanStep.read(subview);
        return LiftRetVal<SpanStep>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 8:
        final lifted = PcConnectedSpanStep.read(subview);
        return LiftRetVal<SpanStep>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 9:
        final lifted = RoomConnectedSpanStep.read(subview);
        return LiftRetVal<SpanStep>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 10:
        final lifted = SubscribedSpanStep.read(subview);
        return LiftRetVal<SpanStep>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 11:
        final lifted = FirstMediaSpanStep.read(subview);
        return LiftRetVal<SpanStep>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 12:
        final lifted = AttemptSpanStep.read(subview);
        return LiftRetVal<SpanStep>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 13:
        final lifted = CustomSpanStep.read(subview);
        return LiftRetVal<SpanStep>(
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

  static RustBuffer lower(SpanStep value) {
    return value.lower();
  }

  static int allocationSize(SpanStep value) {
    return value.allocationSize();
  }

  static int write(SpanStep value, Uint8List buf) {
    return value.write(buf) - buf.offsetInBytes;
  }
}

class WsOpenSpanStep extends SpanStep {
  WsOpenSpanStep();
  WsOpenSpanStep._();
  static LiftRetVal<WsOpenSpanStep> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    return LiftRetVal(WsOpenSpanStep._(), new_offset);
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
}

class SignalSpanStep extends SpanStep {
  SignalSpanStep();
  SignalSpanStep._();
  static LiftRetVal<SignalSpanStep> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    return LiftRetVal(SignalSpanStep._(), new_offset);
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
}

class JoinRecvSpanStep extends SpanStep {
  JoinRecvSpanStep();
  JoinRecvSpanStep._();
  static LiftRetVal<JoinRecvSpanStep> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    return LiftRetVal(JoinRecvSpanStep._(), new_offset);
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
}

class PcCreatedSpanStep extends SpanStep {
  PcCreatedSpanStep();
  PcCreatedSpanStep._();
  static LiftRetVal<PcCreatedSpanStep> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    return LiftRetVal(PcCreatedSpanStep._(), new_offset);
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
}

class OfferSentSpanStep extends SpanStep {
  OfferSentSpanStep();
  OfferSentSpanStep._();
  static LiftRetVal<OfferSentSpanStep> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    return LiftRetVal(OfferSentSpanStep._(), new_offset);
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
}

class AnswerSentSpanStep extends SpanStep {
  AnswerSentSpanStep();
  AnswerSentSpanStep._();
  static LiftRetVal<AnswerSentSpanStep> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    return LiftRetVal(AnswerSentSpanStep._(), new_offset);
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
}

class EngineSpanStep extends SpanStep {
  EngineSpanStep();
  EngineSpanStep._();
  static LiftRetVal<EngineSpanStep> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    return LiftRetVal(EngineSpanStep._(), new_offset);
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
}

class PcConnectedSpanStep extends SpanStep {
  PcConnectedSpanStep();
  PcConnectedSpanStep._();
  static LiftRetVal<PcConnectedSpanStep> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    return LiftRetVal(PcConnectedSpanStep._(), new_offset);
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
}

class RoomConnectedSpanStep extends SpanStep {
  RoomConnectedSpanStep();
  RoomConnectedSpanStep._();
  static LiftRetVal<RoomConnectedSpanStep> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    return LiftRetVal(RoomConnectedSpanStep._(), new_offset);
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
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, 9);
    int new_offset = buf.offsetInBytes + 4;
    return new_offset;
  }
}

class SubscribedSpanStep extends SpanStep {
  SubscribedSpanStep();
  SubscribedSpanStep._();
  static LiftRetVal<SubscribedSpanStep> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    return LiftRetVal(SubscribedSpanStep._(), new_offset);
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
}

class FirstMediaSpanStep extends SpanStep {
  FirstMediaSpanStep();
  FirstMediaSpanStep._();
  static LiftRetVal<FirstMediaSpanStep> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    return LiftRetVal(FirstMediaSpanStep._(), new_offset);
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
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, 11);
    int new_offset = buf.offsetInBytes + 4;
    return new_offset;
  }
}

class AttemptSpanStep extends SpanStep {
  final int number;
  final bool full;
  AttemptSpanStep({required int this.number, required bool this.full});
  AttemptSpanStep._(int this.number, bool this.full);
  static LiftRetVal<AttemptSpanStep> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final number_lifted = FfiConverterUInt32.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final number = number_lifted.value;
    new_offset += number_lifted.bytesRead;
    final full_lifted = FfiConverterBool.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final full = full_lifted.value;
    new_offset += full_lifted.bytesRead;
    return LiftRetVal(AttemptSpanStep._(number, full), new_offset);
  }

  @override
  RustBuffer lower() {
    final buf = Uint8List(allocationSize());
    write(buf);
    return toRustBuffer(buf);
  }

  @override
  int allocationSize() {
    return FfiConverterUInt32.allocationSize(number) +
        FfiConverterBool.allocationSize(full) +
        4;
  }

  @override
  int write(Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, 12);
    int new_offset = buf.offsetInBytes + 4;
    new_offset += FfiConverterUInt32.write(
      number,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterBool.write(
      full,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset;
  }
}

class CustomSpanStep extends SpanStep {
  final String name;
  CustomSpanStep(String this.name);
  CustomSpanStep._(String this.name);
  static LiftRetVal<CustomSpanStep> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final name_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final name = name_lifted.value;
    new_offset += name_lifted.bytesRead;
    return LiftRetVal(CustomSpanStep._(name), new_offset);
  }

  @override
  RustBuffer lower() {
    final buf = Uint8List(allocationSize());
    write(buf);
    return toRustBuffer(buf);
  }

  @override
  int allocationSize() {
    return FfiConverterString.allocationSize(name) + 4;
  }

  @override
  int write(Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, 13);
    int new_offset = buf.offsetInBytes + 4;
    new_offset += FfiConverterString.write(
      name,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset;
  }
}

enum TelemetryReconnectReason {
  signalDisconnected,
  publisherFailed,
  subscriberFailed,
  transportFailed,
  switchCandidate,
  networkChanged,
  debug,
  unknown,
}

class FfiConverterTelemetryReconnectReason {
  static LiftRetVal<TelemetryReconnectReason> read(Uint8List buf) {
    final index = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    switch (index) {
      case 1:
        return LiftRetVal(TelemetryReconnectReason.signalDisconnected, 4);
      case 2:
        return LiftRetVal(TelemetryReconnectReason.publisherFailed, 4);
      case 3:
        return LiftRetVal(TelemetryReconnectReason.subscriberFailed, 4);
      case 4:
        return LiftRetVal(TelemetryReconnectReason.transportFailed, 4);
      case 5:
        return LiftRetVal(TelemetryReconnectReason.switchCandidate, 4);
      case 6:
        return LiftRetVal(TelemetryReconnectReason.networkChanged, 4);
      case 7:
        return LiftRetVal(TelemetryReconnectReason.debug, 4);
      case 8:
        return LiftRetVal(TelemetryReconnectReason.unknown, 4);
      default:
        throw UniffiInternalError(
          UniffiInternalError.unexpectedEnumCase,
          "Unable to determine enum variant",
        );
    }
  }

  static TelemetryReconnectReason lift(RustBuffer buffer) {
    return FfiConverterTelemetryReconnectReason.read(buffer.asUint8List())
        .value;
  }

  static RustBuffer lower(TelemetryReconnectReason input) {
    return toRustBuffer(createUint8ListFromInt(input.index + 1));
  }

  static int allocationSize(TelemetryReconnectReason _value) {
    return 4;
  }

  static int write(TelemetryReconnectReason value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, value.index + 1);
    return 4;
  }
}

enum TrackSource { camera, microphone, screenShare, screenShareAudio, unknown }

class FfiConverterTrackSource {
  static LiftRetVal<TrackSource> read(Uint8List buf) {
    final index = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    switch (index) {
      case 1:
        return LiftRetVal(TrackSource.camera, 4);
      case 2:
        return LiftRetVal(TrackSource.microphone, 4);
      case 3:
        return LiftRetVal(TrackSource.screenShare, 4);
      case 4:
        return LiftRetVal(TrackSource.screenShareAudio, 4);
      case 5:
        return LiftRetVal(TrackSource.unknown, 4);
      default:
        throw UniffiInternalError(
          UniffiInternalError.unexpectedEnumCase,
          "Unable to determine enum variant",
        );
    }
  }

  static TrackSource lift(RustBuffer buffer) {
    return FfiConverterTrackSource.read(buffer.asUint8List()).value;
  }

  static RustBuffer lower(TrackSource input) {
    return toRustBuffer(createUint8ListFromInt(input.index + 1));
  }

  static int allocationSize(TrackSource _value) {
    return 4;
  }

  static int write(TrackSource value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, value.index + 1);
    return 4;
  }
}

abstract class ExportException implements Exception {
  RustBuffer lower();
  int allocationSize();
  int write(Uint8List buf);
}

class FfiConverterExportException {
  static ExportException lift(RustBuffer buffer) {
    return FfiConverterExportException.read(buffer.asUint8List()).value;
  }

  static LiftRetVal<ExportException> read(Uint8List buf) {
    final index = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    final subview = Uint8List.view(buf.buffer, buf.offsetInBytes + 4);
    switch (index) {
      case 1:
        final lifted = RetryableExportException.read(subview);
        return LiftRetVal<ExportException>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 2:
        final lifted = RejectedExportException.read(subview);
        return LiftRetVal<ExportException>(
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

  static RustBuffer lower(ExportException value) {
    return value.lower();
  }

  static int allocationSize(ExportException value) {
    return value.allocationSize();
  }

  static int write(ExportException value, Uint8List buf) {
    return value.write(buf) - buf.offsetInBytes;
  }
}

class RetryableExportException extends ExportException {
  final String reason;
  final int? retryAfterMs;
  RetryableExportException({
    required String this.reason,
    required int? this.retryAfterMs,
  });
  RetryableExportException._(String this.reason, int? this.retryAfterMs);
  static LiftRetVal<RetryableExportException> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final reason_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final reason = reason_lifted.value;
    new_offset += reason_lifted.bytesRead;
    final retryAfterMs_lifted = FfiConverterOptionalUInt64.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final retryAfterMs = retryAfterMs_lifted.value;
    new_offset += retryAfterMs_lifted.bytesRead;
    return LiftRetVal(
      RetryableExportException._(reason, retryAfterMs),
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
    return FfiConverterString.allocationSize(reason) +
        FfiConverterOptionalUInt64.allocationSize(retryAfterMs) +
        4;
  }

  @override
  int write(Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, 1);
    int new_offset = buf.offsetInBytes + 4;
    new_offset += FfiConverterString.write(
      reason,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterOptionalUInt64.write(
      retryAfterMs,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset;
  }

  @override
  String toString() {
    return "RetryableExportException($reason, $retryAfterMs)";
  }
}

class RejectedExportException extends ExportException {
  final String reason;
  RejectedExportException(String this.reason);
  RejectedExportException._(String this.reason);
  static LiftRetVal<RejectedExportException> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final reason_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final reason = reason_lifted.value;
    new_offset += reason_lifted.bytesRead;
    return LiftRetVal(RejectedExportException._(reason), new_offset);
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
    return "RejectedExportException($reason)";
  }
}

class ExportExceptionErrorHandler extends UniffiRustCallStatusErrorHandler {
  @override
  Exception lift(RustBuffer errorBuf) {
    return FfiConverterExportException.lift(errorBuf);
  }
}

final ExportExceptionErrorHandler exportExceptionErrorHandler =
    ExportExceptionErrorHandler();

abstract class TelemetryInstrument {
  void start();
  void stop();
}

class FfiConverterCallbackInterfaceTelemetryInstrument {
  static final _handleMap = UniffiHandleMap<TelemetryInstrument>();
  static bool _vtableInitialized = false;
  static TelemetryInstrument lift(Pointer<Void> handle) {
    final rawHandle = handle.address;
    if ((rawHandle & 0x1) == 0) {
      return _TelemetryInstrumentImpl._internal(handle);
    }
    return _handleMap.remove(rawHandle);
  }

  static Pointer<Void> lower(TelemetryInstrument value) {
    if (value is _TelemetryInstrumentImpl) {
      return value.uniffiClonePointer();
    }
    _ensureVTableInitialized();
    final handle = _handleMap.insert(value);
    return Pointer<Void>.fromAddress(handle);
  }

  static void _ensureVTableInitialized() {
    if (!_vtableInitialized) {
      initTelemetryInstrumentVTable();
      _vtableInitialized = true;
    }
  }

  static LiftRetVal<TelemetryInstrument> read(Uint8List buf) {
    final handle = buf.buffer.asByteData(buf.offsetInBytes).getInt64(0);
    final pointer = Pointer<Void>.fromAddress(handle);
    return LiftRetVal(lift(pointer), 8);
  }

  static int write(TelemetryInstrument value, Uint8List buf) {
    final handle = lower(value);
    buf.buffer.asByteData(buf.offsetInBytes).setInt64(0, handle.address);
    return 8;
  }

  static int allocationSize(TelemetryInstrument value) {
    return 8;
  }
}

typedef UniffiCallbackInterfaceTelemetryInstrumentMethod0 = Void Function(
  Uint64,
  Pointer<Void>,
  Pointer<RustCallStatus>,
);
typedef UniffiCallbackInterfaceTelemetryInstrumentMethod0Dart = void Function(
  int,
  Pointer<Void>,
  Pointer<RustCallStatus>,
);
typedef UniffiCallbackInterfaceTelemetryInstrumentMethod1 = Void Function(
  Uint64,
  Pointer<Void>,
  Pointer<RustCallStatus>,
);
typedef UniffiCallbackInterfaceTelemetryInstrumentMethod1Dart = void Function(
  int,
  Pointer<Void>,
  Pointer<RustCallStatus>,
);
typedef UniffiCallbackInterfaceTelemetryInstrumentFree = Void Function(Uint64);
typedef UniffiCallbackInterfaceTelemetryInstrumentFreeDart = void Function(int);
typedef UniffiCallbackInterfaceTelemetryInstrumentClone = Uint64 Function(
  Uint64,
);
typedef UniffiCallbackInterfaceTelemetryInstrumentCloneDart = int Function(int);

final class _TelemetryInstrumentImpl implements TelemetryInstrument {
  _TelemetryInstrumentImpl._internal(this._ptr) {
    _TelemetryInstrumentImplFinalizer.attach(this, _ptr, detach: this);
  }
  static final Finalizer<Pointer<Void>> _TelemetryInstrumentImplFinalizer =
      Finalizer<Pointer<Void>>((ptr) {
        rustCall(
          (status) =>
              uniffi_livekit_telemetry_fn_free_telemetryinstrument(ptr, status),
        );
      });
  final Pointer<Void> _ptr;
  bool _uniffiDisposed = false;
  Pointer<Void> uniffiClonePointer() {
    if (_uniffiDisposed) {
      throw StateError("Cannot use a disposed TelemetryInstrument");
    }
    return rustCall(
      (status) =>
          uniffi_livekit_telemetry_fn_clone_telemetryinstrument(_ptr, status),
    );
  }

  void dispose() {
    if (_uniffiDisposed) {
      return;
    }
    final status = calloc<RustCallStatus>();
    _uniffiDisposed = true;
    _TelemetryInstrumentImplFinalizer.detach(this);
    try {
      uniffi_livekit_telemetry_fn_free_telemetryinstrument(_ptr, status);
      checkCallStatus(NullRustCallStatusErrorHandler(), status);
    } finally {
      calloc.free(status);
    }
  }

  @override
  void start() {
    return rustCall((status) {
      uniffi_livekit_telemetry_fn_method_telemetryinstrument_start(
        uniffiClonePointer(),
        status,
      );
    }, null);
  }

  @override
  void stop() {
    return rustCall((status) {
      uniffi_livekit_telemetry_fn_method_telemetryinstrument_stop(
        uniffiClonePointer(),
        status,
      );
    }, null);
  }
}

final class UniffiVTableCallbackInterfaceTelemetryInstrument extends Struct {
  external Pointer<
    NativeFunction<UniffiCallbackInterfaceTelemetryInstrumentFree>
  >
  uniffiFree;
  external Pointer<
    NativeFunction<UniffiCallbackInterfaceTelemetryInstrumentClone>
  >
  uniffiClone;
  external Pointer<
    NativeFunction<UniffiCallbackInterfaceTelemetryInstrumentMethod0>
  >
  start;
  external Pointer<
    NativeFunction<UniffiCallbackInterfaceTelemetryInstrumentMethod1>
  >
  stop;
}

void telemetryInstrumentStart(
  int uniffiHandle,
  Pointer<Void> outReturn,
  Pointer<RustCallStatus> callStatus,
) {
  final status = callStatus.ref;
  try {
    final obj = FfiConverterCallbackInterfaceTelemetryInstrument._handleMap.get(
      uniffiHandle,
    );
    obj.start();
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

final Pointer<NativeFunction<UniffiCallbackInterfaceTelemetryInstrumentMethod0>>
telemetryInstrumentStartPointer =
    Pointer.fromFunction<UniffiCallbackInterfaceTelemetryInstrumentMethod0>(
      telemetryInstrumentStart,
    );
void telemetryInstrumentStop(
  int uniffiHandle,
  Pointer<Void> outReturn,
  Pointer<RustCallStatus> callStatus,
) {
  final status = callStatus.ref;
  try {
    final obj = FfiConverterCallbackInterfaceTelemetryInstrument._handleMap.get(
      uniffiHandle,
    );
    obj.stop();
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

final Pointer<NativeFunction<UniffiCallbackInterfaceTelemetryInstrumentMethod1>>
telemetryInstrumentStopPointer =
    Pointer.fromFunction<UniffiCallbackInterfaceTelemetryInstrumentMethod1>(
      telemetryInstrumentStop,
    );
void telemetryInstrumentFreeCallback(int handle) {
  try {
    FfiConverterCallbackInterfaceTelemetryInstrument._handleMap.remove(handle);
  } catch (e) {}
}

final Pointer<NativeFunction<UniffiCallbackInterfaceTelemetryInstrumentFree>>
telemetryInstrumentFreePointer =
    Pointer.fromFunction<UniffiCallbackInterfaceTelemetryInstrumentFree>(
      telemetryInstrumentFreeCallback,
    );
int telemetryInstrumentCloneCallback(int handle) {
  try {
    final obj = FfiConverterCallbackInterfaceTelemetryInstrument._handleMap.get(
      handle,
    );
    final newHandle = FfiConverterCallbackInterfaceTelemetryInstrument
        ._handleMap
        .insert(obj);
    return newHandle;
  } catch (e) {
    return 0;
  }
}

final Pointer<NativeFunction<UniffiCallbackInterfaceTelemetryInstrumentClone>>
telemetryInstrumentClonePointer =
    Pointer.fromFunction<UniffiCallbackInterfaceTelemetryInstrumentClone>(
      telemetryInstrumentCloneCallback,
      0,
    );
late final Pointer<UniffiVTableCallbackInterfaceTelemetryInstrument>
telemetryInstrumentVTable;
void initTelemetryInstrumentVTable() {
  if (FfiConverterCallbackInterfaceTelemetryInstrument._vtableInitialized) {
    return;
  }
  telemetryInstrumentVTable =
      calloc<UniffiVTableCallbackInterfaceTelemetryInstrument>();
  telemetryInstrumentVTable.ref.uniffiFree = telemetryInstrumentFreePointer;
  telemetryInstrumentVTable.ref.uniffiClone = telemetryInstrumentClonePointer;
  telemetryInstrumentVTable.ref.start = telemetryInstrumentStartPointer;
  telemetryInstrumentVTable.ref.stop = telemetryInstrumentStopPointer;
  rustCall((status) {
    uniffi_livekit_telemetry_fn_init_callback_vtable_telemetryinstrument(
      telemetryInstrumentVTable,
    );
    checkCallStatus(NullRustCallStatusErrorHandler(), status);
  });
  FfiConverterCallbackInterfaceTelemetryInstrument._vtableInitialized = true;
}

abstract class TelemetryTransport {
  Future<ExportResponse> send(ExportRequest request);
}

class FfiConverterCallbackInterfaceTelemetryTransport {
  static final _handleMap = UniffiHandleMap<TelemetryTransport>();
  static bool _vtableInitialized = false;
  static TelemetryTransport lift(Pointer<Void> handle) {
    final rawHandle = handle.address;
    if ((rawHandle & 0x1) == 0) {
      return _TelemetryTransportImpl._internal(handle);
    }
    return _handleMap.remove(rawHandle);
  }

  static Pointer<Void> lower(TelemetryTransport value) {
    if (value is _TelemetryTransportImpl) {
      return value.uniffiClonePointer();
    }
    _ensureVTableInitialized();
    final handle = _handleMap.insert(value);
    return Pointer<Void>.fromAddress(handle);
  }

  static void _ensureVTableInitialized() {
    if (!_vtableInitialized) {
      initTelemetryTransportVTable();
      _vtableInitialized = true;
    }
  }

  static LiftRetVal<TelemetryTransport> read(Uint8List buf) {
    final handle = buf.buffer.asByteData(buf.offsetInBytes).getInt64(0);
    final pointer = Pointer<Void>.fromAddress(handle);
    return LiftRetVal(lift(pointer), 8);
  }

  static int write(TelemetryTransport value, Uint8List buf) {
    final handle = lower(value);
    buf.buffer.asByteData(buf.offsetInBytes).setInt64(0, handle.address);
    return 8;
  }

  static int allocationSize(TelemetryTransport value) {
    return 8;
  }
}

typedef UniffiForeignFutureCompleteRustBuffer = Void Function(
  Uint64,
  UniffiForeignFutureResultRustBuffer,
);
typedef UniffiForeignFutureCompleteRustBufferDart = void Function(
  int,
  UniffiForeignFutureResultRustBuffer,
);

final class UniffiForeignFutureResultRustBuffer extends Struct {
  external RustBuffer returnValue;
  external RustCallStatus callStatus;
}

typedef UniffiCallbackInterfaceTelemetryTransportMethod0 = Void Function(
  Uint64,
  RustBuffer,
  Pointer<NativeFunction<UniffiForeignFutureCompleteRustBuffer>>,
  Uint64,
  Pointer<UniffiForeignFuture>,
);
typedef UniffiCallbackInterfaceTelemetryTransportMethod0Dart = void Function(
  int,
  RustBuffer,
  Pointer<NativeFunction<UniffiForeignFutureCompleteRustBuffer>>,
  int,
  Pointer<UniffiForeignFuture>,
);
typedef UniffiCallbackInterfaceTelemetryTransportFree = Void Function(Uint64);
typedef UniffiCallbackInterfaceTelemetryTransportFreeDart = void Function(int);
typedef UniffiCallbackInterfaceTelemetryTransportClone = Uint64 Function(
  Uint64,
);
typedef UniffiCallbackInterfaceTelemetryTransportCloneDart = int Function(int);

final class _TelemetryTransportImpl implements TelemetryTransport {
  _TelemetryTransportImpl._internal(this._ptr) {
    _TelemetryTransportImplFinalizer.attach(this, _ptr, detach: this);
  }
  static final Finalizer<Pointer<Void>> _TelemetryTransportImplFinalizer =
      Finalizer<Pointer<Void>>((ptr) {
        rustCall(
          (status) =>
              uniffi_livekit_telemetry_fn_free_telemetrytransport(ptr, status),
        );
      });
  final Pointer<Void> _ptr;
  bool _uniffiDisposed = false;
  Pointer<Void> uniffiClonePointer() {
    if (_uniffiDisposed) {
      throw StateError("Cannot use a disposed TelemetryTransport");
    }
    return rustCall(
      (status) =>
          uniffi_livekit_telemetry_fn_clone_telemetrytransport(_ptr, status),
    );
  }

  void dispose() {
    if (_uniffiDisposed) {
      return;
    }
    final status = calloc<RustCallStatus>();
    _uniffiDisposed = true;
    _TelemetryTransportImplFinalizer.detach(this);
    try {
      uniffi_livekit_telemetry_fn_free_telemetrytransport(_ptr, status);
      checkCallStatus(NullRustCallStatusErrorHandler(), status);
    } finally {
      calloc.free(status);
    }
  }

  @override
  Future<ExportResponse> send(ExportRequest request) {
    return uniffiRustCallAsync(
      () => uniffi_livekit_telemetry_fn_method_telemetrytransport_send(
        uniffiClonePointer(),
        FfiConverterExportRequest.lower(request),
      ),
      ffi_livekit_telemetry_rust_future_poll_rust_buffer,
      ffi_livekit_telemetry_rust_future_complete_rust_buffer,
      ffi_livekit_telemetry_rust_future_free_rust_buffer,
      FfiConverterExportResponse.lift,
      exportExceptionErrorHandler,
    );
  }
}

final class UniffiVTableCallbackInterfaceTelemetryTransport extends Struct {
  external Pointer<
    NativeFunction<UniffiCallbackInterfaceTelemetryTransportFree>
  >
  uniffiFree;
  external Pointer<
    NativeFunction<UniffiCallbackInterfaceTelemetryTransportClone>
  >
  uniffiClone;
  external Pointer<
    NativeFunction<UniffiCallbackInterfaceTelemetryTransportMethod0>
  >
  send;
}

void telemetryTransportSend(
  int uniffiHandle,
  RustBuffer request,
  Pointer<NativeFunction<UniffiForeignFutureCompleteRustBuffer>>
  uniffiFutureCallback,
  int uniffiCallbackData,
  Pointer<UniffiForeignFuture> outReturn,
) {
  try {
    final callback = uniffiFutureCallback
        .asFunction<UniffiForeignFutureCompleteRustBufferDart>();
    final state = UniffiForeignFutureState();
    final handle = uniffiForeignFutureHandleMap.insert(state);
    outReturn.ref.handle = handle;
    outReturn.ref.free = uniffiForeignFutureFreePointer;
    () async {
      var completed = false;
      try {
        final obj = FfiConverterCallbackInterfaceTelemetryTransport._handleMap
            .get(uniffiHandle);
        final arg0 = FfiConverterExportRequest.lift(request);
        final result = await obj.send(arg0);
        if (completed) {
          return;
        }
        final resultStruct =
            Struct.create<UniffiForeignFutureResultRustBuffer>();
        {
          resultStruct.returnValue = FfiConverterExportResponse.lower(result);
          resultStruct.callStatus.code = CALL_SUCCESS;
          completed = true;
          uniffiForeignFutureHandleMap.maybeRemove(handle);
          callback(uniffiCallbackData, resultStruct);
        }
      } catch (e) {
        if (completed) {
          return;
        }
        final resultStruct =
            Struct.create<UniffiForeignFutureResultRustBuffer>();
        {
          resultStruct.callStatus.code = CALL_UNEXPECTED_ERROR;
          try {
            if (e is ExportException) {
              final buffer = FfiConverterExportException.lower(e);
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
    uniffiFreeRustBuffer(request);
  }
}

final Pointer<NativeFunction<UniffiCallbackInterfaceTelemetryTransportMethod0>>
telemetryTransportSendPointer =
    Pointer.fromFunction<UniffiCallbackInterfaceTelemetryTransportMethod0>(
      telemetryTransportSend,
    );
void telemetryTransportFreeCallback(int handle) {
  try {
    FfiConverterCallbackInterfaceTelemetryTransport._handleMap.remove(handle);
  } catch (e) {}
}

final Pointer<NativeFunction<UniffiCallbackInterfaceTelemetryTransportFree>>
telemetryTransportFreePointer =
    Pointer.fromFunction<UniffiCallbackInterfaceTelemetryTransportFree>(
      telemetryTransportFreeCallback,
    );
int telemetryTransportCloneCallback(int handle) {
  try {
    final obj = FfiConverterCallbackInterfaceTelemetryTransport._handleMap.get(
      handle,
    );
    final newHandle = FfiConverterCallbackInterfaceTelemetryTransport._handleMap
        .insert(obj);
    return newHandle;
  } catch (e) {
    return 0;
  }
}

final Pointer<NativeFunction<UniffiCallbackInterfaceTelemetryTransportClone>>
telemetryTransportClonePointer =
    Pointer.fromFunction<UniffiCallbackInterfaceTelemetryTransportClone>(
      telemetryTransportCloneCallback,
      0,
    );
late final Pointer<UniffiVTableCallbackInterfaceTelemetryTransport>
telemetryTransportVTable;
void initTelemetryTransportVTable() {
  if (FfiConverterCallbackInterfaceTelemetryTransport._vtableInitialized) {
    return;
  }
  telemetryTransportVTable =
      calloc<UniffiVTableCallbackInterfaceTelemetryTransport>();
  telemetryTransportVTable.ref.uniffiFree = telemetryTransportFreePointer;
  telemetryTransportVTable.ref.uniffiClone = telemetryTransportClonePointer;
  telemetryTransportVTable.ref.send = telemetryTransportSendPointer;
  rustCall((status) {
    uniffi_livekit_telemetry_fn_init_callback_vtable_telemetrytransport(
      telemetryTransportVTable,
    );
    checkCallStatus(NullRustCallStatusErrorHandler(), status);
  });
  FfiConverterCallbackInterfaceTelemetryTransport._vtableInitialized = true;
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

class FfiConverterOptionalDouble64 {
  static double? lift(RustBuffer buf) {
    return FfiConverterOptionalDouble64.read(buf.asUint8List()).value;
  }

  static LiftRetVal<double?> read(Uint8List buf) {
    if (ByteData.view(buf.buffer, buf.offsetInBytes).getInt8(0) == 0) {
      return LiftRetVal(null, 1);
    }
    final result = FfiConverterDouble64.read(
      Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
    );
    return LiftRetVal<double?>(result.value, result.bytesRead + 1);
  }

  static int allocationSize([double? value]) {
    if (value == null) {
      return 1;
    }
    return FfiConverterDouble64.allocationSize(value) + 1;
  }

  static RustBuffer lower(double? value) {
    if (value == null) {
      return toRustBuffer(Uint8List.fromList([0]));
    }
    final length = FfiConverterOptionalDouble64.allocationSize(value);
    final buf = Uint8List(length);
    FfiConverterOptionalDouble64.write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(double? value, Uint8List buf) {
    if (value == null) {
      buf[0] = 0;
      return 1;
    }
    buf[0] = 1;
    return FfiConverterDouble64.write(
          value,
          Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
        ) +
        1;
  }
}

class FfiConverterOptionalSeverity {
  static Severity? lift(RustBuffer buf) {
    return FfiConverterOptionalSeverity.read(buf.asUint8List()).value;
  }

  static LiftRetVal<Severity?> read(Uint8List buf) {
    if (ByteData.view(buf.buffer, buf.offsetInBytes).getInt8(0) == 0) {
      return LiftRetVal(null, 1);
    }
    final result = FfiConverterSeverity.read(
      Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
    );
    return LiftRetVal<Severity?>(result.value, result.bytesRead + 1);
  }

  static int allocationSize([Severity? value]) {
    if (value == null) {
      return 1;
    }
    return FfiConverterSeverity.allocationSize(value) + 1;
  }

  static RustBuffer lower(Severity? value) {
    if (value == null) {
      return toRustBuffer(Uint8List.fromList([0]));
    }
    final length = FfiConverterOptionalSeverity.allocationSize(value);
    final buf = Uint8List(length);
    FfiConverterOptionalSeverity.write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(Severity? value, Uint8List buf) {
    if (value == null) {
      buf[0] = 0;
      return 1;
    }
    buf[0] = 1;
    return FfiConverterSeverity.write(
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

class FfiConverterOptionalTelemetryResource {
  static TelemetryResource? lift(RustBuffer buf) {
    return FfiConverterOptionalTelemetryResource.read(buf.asUint8List()).value;
  }

  static LiftRetVal<TelemetryResource?> read(Uint8List buf) {
    if (ByteData.view(buf.buffer, buf.offsetInBytes).getInt8(0) == 0) {
      return LiftRetVal(null, 1);
    }
    final result = FfiConverterTelemetryResource.read(
      Uint8List.view(buf.buffer, buf.offsetInBytes + 1),
    );
    return LiftRetVal<TelemetryResource?>(result.value, result.bytesRead + 1);
  }

  static int allocationSize([TelemetryResource? value]) {
    if (value == null) {
      return 1;
    }
    return FfiConverterTelemetryResource.allocationSize(value) + 1;
  }

  static RustBuffer lower(TelemetryResource? value) {
    if (value == null) {
      return toRustBuffer(Uint8List.fromList([0]));
    }
    final length = FfiConverterOptionalTelemetryResource.allocationSize(value);
    final buf = Uint8List(length);
    FfiConverterOptionalTelemetryResource.write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(TelemetryResource? value, Uint8List buf) {
    if (value == null) {
      buf[0] = 0;
      return 1;
    }
    buf[0] = 1;
    return FfiConverterTelemetryResource.write(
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

class FfiConverterSequenceAttribute {
  static List<Attribute> lift(RustBuffer buf) {
    return FfiConverterSequenceAttribute.read(buf.asUint8List()).value;
  }

  static LiftRetVal<List<Attribute>> read(Uint8List buf) {
    List<Attribute> res = [];
    final length = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    int offset = buf.offsetInBytes + 4;
    for (var i = 0; i < length; i++) {
      final ret = FfiConverterAttribute.read(
        Uint8List.view(buf.buffer, offset),
      );
      offset += ret.bytesRead;
      res.add(ret.value);
    }
    return LiftRetVal(res, offset - buf.offsetInBytes);
  }

  static int write(List<Attribute> value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, value.length);
    int offset = buf.offsetInBytes + 4;
    for (var i = 0; i < value.length; i++) {
      offset += FfiConverterAttribute.write(
        value[i],
        Uint8List.view(buf.buffer, offset),
      );
    }
    return offset - buf.offsetInBytes;
  }

  static int allocationSize(List<Attribute> value) {
    return value
            .map((l) => FfiConverterAttribute.allocationSize(l))
            .fold(0, (a, b) => a + b) +
        4;
  }

  static RustBuffer lower(List<Attribute> value) {
    final buf = Uint8List(allocationSize(value));
    write(value, buf);
    return toRustBuffer(buf);
  }
}

class FfiConverterSequenceAudioOutput {
  static List<AudioOutput> lift(RustBuffer buf) {
    return FfiConverterSequenceAudioOutput.read(buf.asUint8List()).value;
  }

  static LiftRetVal<List<AudioOutput>> read(Uint8List buf) {
    List<AudioOutput> res = [];
    final length = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    int offset = buf.offsetInBytes + 4;
    for (var i = 0; i < length; i++) {
      final ret = FfiConverterAudioOutput.read(
        Uint8List.view(buf.buffer, offset),
      );
      offset += ret.bytesRead;
      res.add(ret.value);
    }
    return LiftRetVal(res, offset - buf.offsetInBytes);
  }

  static int write(List<AudioOutput> value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, value.length);
    int offset = buf.offsetInBytes + 4;
    for (var i = 0; i < value.length; i++) {
      offset += FfiConverterAudioOutput.write(
        value[i],
        Uint8List.view(buf.buffer, offset),
      );
    }
    return offset - buf.offsetInBytes;
  }

  static int allocationSize(List<AudioOutput> value) {
    return value
            .map((l) => FfiConverterAudioOutput.allocationSize(l))
            .fold(0, (a, b) => a + b) +
        4;
  }

  static RustBuffer lower(List<AudioOutput> value) {
    final buf = Uint8List(allocationSize(value));
    write(value, buf);
    return toRustBuffer(buf);
  }
}

class FfiConverterSequenceInstrument {
  static List<Instrument> lift(RustBuffer buf) {
    return FfiConverterSequenceInstrument.read(buf.asUint8List()).value;
  }

  static LiftRetVal<List<Instrument>> read(Uint8List buf) {
    List<Instrument> res = [];
    final length = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    int offset = buf.offsetInBytes + 4;
    for (var i = 0; i < length; i++) {
      final ret = FfiConverterInstrument.read(
        Uint8List.view(buf.buffer, offset),
      );
      offset += ret.bytesRead;
      res.add(ret.value);
    }
    return LiftRetVal(res, offset - buf.offsetInBytes);
  }

  static int write(List<Instrument> value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, value.length);
    int offset = buf.offsetInBytes + 4;
    for (var i = 0; i < value.length; i++) {
      offset += FfiConverterInstrument.write(
        value[i],
        Uint8List.view(buf.buffer, offset),
      );
    }
    return offset - buf.offsetInBytes;
  }

  static int allocationSize(List<Instrument> value) {
    return value
            .map((l) => FfiConverterInstrument.allocationSize(l))
            .fold(0, (a, b) => a + b) +
        4;
  }

  static RustBuffer lower(List<Instrument> value) {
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
@Native<Pointer<Void> Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void> uniffi_livekit_telemetry_fn_clone_telemetryinstrument(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_telemetry_fn_free_telemetryinstrument(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<
  Void Function(Pointer<UniffiVTableCallbackInterfaceTelemetryInstrument>)
>(assetId: _uniffiAssetId)
external void
uniffi_livekit_telemetry_fn_init_callback_vtable_telemetryinstrument(
  Pointer<UniffiVTableCallbackInterfaceTelemetryInstrument> vtable,
);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_telemetry_fn_method_telemetryinstrument_start(
  Pointer<Void> ptr,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_telemetry_fn_method_telemetryinstrument_stop(
  Pointer<Void> ptr,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Pointer<Void> Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void> uniffi_livekit_telemetry_fn_clone_telemetrytransport(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_telemetry_fn_free_telemetrytransport(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<
  Void Function(Pointer<UniffiVTableCallbackInterfaceTelemetryTransport>)
>(assetId: _uniffiAssetId)
external void
uniffi_livekit_telemetry_fn_init_callback_vtable_telemetrytransport(
  Pointer<UniffiVTableCallbackInterfaceTelemetryTransport> vtable,
);

@Native<Pointer<Void> Function(Pointer<Void>, RustBuffer)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void>
uniffi_livekit_telemetry_fn_method_telemetrytransport_send(
  Pointer<Void> ptr,
  RustBuffer request,
);

@Native<
  Void Function(
    Pointer<Void>,
    Pointer<NativeFunction<UniffiRustFutureContinuationCallback>>,
    Pointer<Void>,
  )
>(assetId: _uniffiAssetId)
external void ffi_livekit_telemetry_rust_future_poll_u8(
  Pointer<Void> handle,
  Pointer<NativeFunction<UniffiRustFutureContinuationCallback>> callback,
  Pointer<Void> callback_data,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_telemetry_rust_future_cancel_u8(Pointer<Void> handle);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_telemetry_rust_future_free_u8(Pointer<Void> handle);

@Native<Uint8 Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external int ffi_livekit_telemetry_rust_future_complete_u8(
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
external void ffi_livekit_telemetry_rust_future_poll_i8(
  Pointer<Void> handle,
  Pointer<NativeFunction<UniffiRustFutureContinuationCallback>> callback,
  Pointer<Void> callback_data,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_telemetry_rust_future_cancel_i8(Pointer<Void> handle);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_telemetry_rust_future_free_i8(Pointer<Void> handle);

@Native<Int8 Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external int ffi_livekit_telemetry_rust_future_complete_i8(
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
external void ffi_livekit_telemetry_rust_future_poll_u16(
  Pointer<Void> handle,
  Pointer<NativeFunction<UniffiRustFutureContinuationCallback>> callback,
  Pointer<Void> callback_data,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_telemetry_rust_future_cancel_u16(
  Pointer<Void> handle,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_telemetry_rust_future_free_u16(Pointer<Void> handle);

@Native<Uint16 Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external int ffi_livekit_telemetry_rust_future_complete_u16(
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
external void ffi_livekit_telemetry_rust_future_poll_i16(
  Pointer<Void> handle,
  Pointer<NativeFunction<UniffiRustFutureContinuationCallback>> callback,
  Pointer<Void> callback_data,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_telemetry_rust_future_cancel_i16(
  Pointer<Void> handle,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_telemetry_rust_future_free_i16(Pointer<Void> handle);

@Native<Int16 Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external int ffi_livekit_telemetry_rust_future_complete_i16(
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
external void ffi_livekit_telemetry_rust_future_poll_u32(
  Pointer<Void> handle,
  Pointer<NativeFunction<UniffiRustFutureContinuationCallback>> callback,
  Pointer<Void> callback_data,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_telemetry_rust_future_cancel_u32(
  Pointer<Void> handle,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_telemetry_rust_future_free_u32(Pointer<Void> handle);

@Native<Uint32 Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external int ffi_livekit_telemetry_rust_future_complete_u32(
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
external void ffi_livekit_telemetry_rust_future_poll_i32(
  Pointer<Void> handle,
  Pointer<NativeFunction<UniffiRustFutureContinuationCallback>> callback,
  Pointer<Void> callback_data,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_telemetry_rust_future_cancel_i32(
  Pointer<Void> handle,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_telemetry_rust_future_free_i32(Pointer<Void> handle);

@Native<Int32 Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external int ffi_livekit_telemetry_rust_future_complete_i32(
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
external void ffi_livekit_telemetry_rust_future_poll_u64(
  Pointer<Void> handle,
  Pointer<NativeFunction<UniffiRustFutureContinuationCallback>> callback,
  Pointer<Void> callback_data,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_telemetry_rust_future_cancel_u64(
  Pointer<Void> handle,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_telemetry_rust_future_free_u64(Pointer<Void> handle);

@Native<Uint64 Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external int ffi_livekit_telemetry_rust_future_complete_u64(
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
external void ffi_livekit_telemetry_rust_future_poll_i64(
  Pointer<Void> handle,
  Pointer<NativeFunction<UniffiRustFutureContinuationCallback>> callback,
  Pointer<Void> callback_data,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_telemetry_rust_future_cancel_i64(
  Pointer<Void> handle,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_telemetry_rust_future_free_i64(Pointer<Void> handle);

@Native<Int64 Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external int ffi_livekit_telemetry_rust_future_complete_i64(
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
external void ffi_livekit_telemetry_rust_future_poll_f32(
  Pointer<Void> handle,
  Pointer<NativeFunction<UniffiRustFutureContinuationCallback>> callback,
  Pointer<Void> callback_data,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_telemetry_rust_future_cancel_f32(
  Pointer<Void> handle,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_telemetry_rust_future_free_f32(Pointer<Void> handle);

@Native<Float Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external double ffi_livekit_telemetry_rust_future_complete_f32(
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
external void ffi_livekit_telemetry_rust_future_poll_f64(
  Pointer<Void> handle,
  Pointer<NativeFunction<UniffiRustFutureContinuationCallback>> callback,
  Pointer<Void> callback_data,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_telemetry_rust_future_cancel_f64(
  Pointer<Void> handle,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_telemetry_rust_future_free_f64(Pointer<Void> handle);

@Native<Double Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external double ffi_livekit_telemetry_rust_future_complete_f64(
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
external void ffi_livekit_telemetry_rust_future_poll_rust_buffer(
  Pointer<Void> handle,
  Pointer<NativeFunction<UniffiRustFutureContinuationCallback>> callback,
  Pointer<Void> callback_data,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_telemetry_rust_future_cancel_rust_buffer(
  Pointer<Void> handle,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_telemetry_rust_future_free_rust_buffer(
  Pointer<Void> handle,
);

@Native<RustBuffer Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external RustBuffer ffi_livekit_telemetry_rust_future_complete_rust_buffer(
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
external void ffi_livekit_telemetry_rust_future_poll_void(
  Pointer<Void> handle,
  Pointer<NativeFunction<UniffiRustFutureContinuationCallback>> callback,
  Pointer<Void> callback_data,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_telemetry_rust_future_cancel_void(
  Pointer<Void> handle,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_telemetry_rust_future_free_void(Pointer<Void> handle);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void ffi_livekit_telemetry_rust_future_complete_void(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_telemetry_checksum_method_telemetryinstrument_start();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_telemetry_checksum_method_telemetryinstrument_stop();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_telemetry_checksum_method_telemetrytransport_send();

@Native<Uint32 Function()>(assetId: _uniffiAssetId)
external int ffi_livekit_telemetry_uniffi_contract_version();

void _checkApiVersion() {
  final bindingsVersion = 30;
  final scaffoldingVersion = ffi_livekit_telemetry_uniffi_contract_version();
  if (bindingsVersion != scaffoldingVersion) {
    throw UniffiInternalError.panicked(
      "UniFFI contract version mismatch: bindings version \$bindingsVersion, scaffolding version \$scaffoldingVersion",
    );
  }
}

void _checkApiChecksums() {
  if (uniffi_livekit_telemetry_checksum_method_telemetryinstrument_start() !=
      34188) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_telemetry_checksum_method_telemetryinstrument_stop() !=
      2858) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_telemetry_checksum_method_telemetrytransport_send() !=
      10526) {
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
