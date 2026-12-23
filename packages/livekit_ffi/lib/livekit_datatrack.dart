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

class EncryptedPayload {
  final Bytes payload;
  final InitializationVector iv;
  final int keyIndex;
  EncryptedPayload({
    required this.payload,
    required this.iv,
    required this.keyIndex,
  });
}

class FfiConverterEncryptedPayload {
  static EncryptedPayload lift(RustBuffer buf) {
    return FfiConverterEncryptedPayload.read(buf.asUint8List()).value;
  }

  static LiftRetVal<EncryptedPayload> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final payload_lifted = FfiConverterBytes.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final payload = payload_lifted.value;
    new_offset += payload_lifted.bytesRead;
    final iv_lifted = FfiConverterInitializationVector.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final iv = iv_lifted.value;
    new_offset += iv_lifted.bytesRead;
    final keyIndex_lifted = FfiConverterUInt8.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final keyIndex = keyIndex_lifted.value;
    new_offset += keyIndex_lifted.bytesRead;
    return LiftRetVal(
      EncryptedPayload(payload: payload, iv: iv, keyIndex: keyIndex),
      new_offset - buf.offsetInBytes,
    );
  }

  static RustBuffer lower(EncryptedPayload value) {
    final total_length =
        FfiConverterBytes.allocationSize(value.payload) +
        FfiConverterInitializationVector.allocationSize(value.iv) +
        FfiConverterUInt8.allocationSize(value.keyIndex) +
        0;
    final buf = Uint8List(total_length);
    write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(EncryptedPayload value, Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    new_offset += FfiConverterBytes.write(
      value.payload,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterInitializationVector.write(
      value.iv,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterUInt8.write(
      value.keyIndex,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset - buf.offsetInBytes;
  }

  static int allocationSize(EncryptedPayload value) {
    return FfiConverterBytes.allocationSize(value.payload) +
        FfiConverterInitializationVector.allocationSize(value.iv) +
        FfiConverterUInt8.allocationSize(value.keyIndex) +
        0;
  }
}

abstract class DecryptionException implements Exception {
  RustBuffer lower();
  int allocationSize();
  int write(Uint8List buf);
}

class FfiConverterDecryptionException {
  static DecryptionException lift(RustBuffer buffer) {
    return FfiConverterDecryptionException.read(buffer.asUint8List()).value;
  }

  static LiftRetVal<DecryptionException> read(Uint8List buf) {
    final index = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    final subview = Uint8List.view(buf.buffer, buf.offsetInBytes + 4);
    switch (index) {
      case 1:
        final lifted = FailedDecryptionException.read(subview);
        return LiftRetVal<DecryptionException>(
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

  static RustBuffer lower(DecryptionException value) {
    return value.lower();
  }

  static int allocationSize(DecryptionException value) {
    return value.allocationSize();
  }

  static int write(DecryptionException value, Uint8List buf) {
    return value.write(buf) - buf.offsetInBytes;
  }
}

class FailedDecryptionException extends DecryptionException {
  final String reason;
  FailedDecryptionException(String this.reason);
  FailedDecryptionException._(String this.reason);
  static LiftRetVal<FailedDecryptionException> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final reason_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final reason = reason_lifted.value;
    new_offset += reason_lifted.bytesRead;
    return LiftRetVal(FailedDecryptionException._(reason), new_offset);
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
    return "FailedDecryptionException($reason)";
  }
}

class DecryptionExceptionErrorHandler extends UniffiRustCallStatusErrorHandler {
  @override
  Exception lift(RustBuffer errorBuf) {
    return FfiConverterDecryptionException.lift(errorBuf);
  }
}

final DecryptionExceptionErrorHandler decryptionExceptionErrorHandler =
    DecryptionExceptionErrorHandler();

abstract class EncryptionException implements Exception {
  RustBuffer lower();
  int allocationSize();
  int write(Uint8List buf);
}

class FfiConverterEncryptionException {
  static EncryptionException lift(RustBuffer buffer) {
    return FfiConverterEncryptionException.read(buffer.asUint8List()).value;
  }

  static LiftRetVal<EncryptionException> read(Uint8List buf) {
    final index = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    final subview = Uint8List.view(buf.buffer, buf.offsetInBytes + 4);
    switch (index) {
      case 1:
        final lifted = FailedEncryptionException.read(subview);
        return LiftRetVal<EncryptionException>(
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

  static RustBuffer lower(EncryptionException value) {
    return value.lower();
  }

  static int allocationSize(EncryptionException value) {
    return value.allocationSize();
  }

  static int write(EncryptionException value, Uint8List buf) {
    return value.write(buf) - buf.offsetInBytes;
  }
}

class FailedEncryptionException extends EncryptionException {
  final String reason;
  FailedEncryptionException(String this.reason);
  FailedEncryptionException._(String this.reason);
  static LiftRetVal<FailedEncryptionException> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final reason_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final reason = reason_lifted.value;
    new_offset += reason_lifted.bytesRead;
    return LiftRetVal(FailedEncryptionException._(reason), new_offset);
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
    return "FailedEncryptionException($reason)";
  }
}

class EncryptionExceptionErrorHandler extends UniffiRustCallStatusErrorHandler {
  @override
  Exception lift(RustBuffer errorBuf) {
    return FfiConverterEncryptionException.lift(errorBuf);
  }
}

final EncryptionExceptionErrorHandler encryptionExceptionErrorHandler =
    EncryptionExceptionErrorHandler();

enum PublishException implements Exception {
  notAllowed,
  duplicateName,
  invalidName,
  timeout,
  limitReached,
  disconnected,
  invalidSchema,
  internal,
}

class FfiConverterPublishException {
  static LiftRetVal<PublishException> read(Uint8List buf) {
    final index = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    switch (index) {
      case 1:
        return LiftRetVal(PublishException.notAllowed, 4);
      case 2:
        return LiftRetVal(PublishException.duplicateName, 4);
      case 3:
        return LiftRetVal(PublishException.invalidName, 4);
      case 4:
        return LiftRetVal(PublishException.timeout, 4);
      case 5:
        return LiftRetVal(PublishException.limitReached, 4);
      case 6:
        return LiftRetVal(PublishException.disconnected, 4);
      case 7:
        return LiftRetVal(PublishException.invalidSchema, 4);
      case 8:
        return LiftRetVal(PublishException.internal, 4);
      default:
        throw UniffiInternalError(
          UniffiInternalError.unexpectedEnumCase,
          "Unable to determine enum variant",
        );
    }
  }

  static PublishException lift(RustBuffer buffer) {
    return FfiConverterPublishException.read(buffer.asUint8List()).value;
  }

  static RustBuffer lower(PublishException input) {
    return toRustBuffer(createUint8ListFromInt(input.index + 1));
  }

  static int allocationSize(PublishException _value) {
    return 4;
  }

  static int write(PublishException value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, value.index + 1);
    return 4;
  }
}

class PublishExceptionErrorHandler extends UniffiRustCallStatusErrorHandler {
  @override
  Exception lift(RustBuffer errorBuf) {
    return FfiConverterPublishException.lift(errorBuf);
  }
}

final PublishExceptionErrorHandler publishExceptionErrorHandler =
    PublishExceptionErrorHandler();

enum PushFrameErrorReason implements Exception { trackUnpublished, queueFull }

class FfiConverterPushFrameErrorReason {
  static LiftRetVal<PushFrameErrorReason> read(Uint8List buf) {
    final index = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    switch (index) {
      case 1:
        return LiftRetVal(PushFrameErrorReason.trackUnpublished, 4);
      case 2:
        return LiftRetVal(PushFrameErrorReason.queueFull, 4);
      default:
        throw UniffiInternalError(
          UniffiInternalError.unexpectedEnumCase,
          "Unable to determine enum variant",
        );
    }
  }

  static PushFrameErrorReason lift(RustBuffer buffer) {
    return FfiConverterPushFrameErrorReason.read(buffer.asUint8List()).value;
  }

  static RustBuffer lower(PushFrameErrorReason input) {
    return toRustBuffer(createUint8ListFromInt(input.index + 1));
  }

  static int allocationSize(PushFrameErrorReason _value) {
    return 4;
  }

  static int write(PushFrameErrorReason value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, value.index + 1);
    return 4;
  }
}

class PushFrameErrorReasonErrorHandler
    extends UniffiRustCallStatusErrorHandler {
  @override
  Exception lift(RustBuffer errorBuf) {
    return FfiConverterPushFrameErrorReason.lift(errorBuf);
  }
}

final PushFrameErrorReasonErrorHandler pushFrameErrorReasonErrorHandler =
    PushFrameErrorReasonErrorHandler();

enum DataTrackSubscribeException implements Exception {
  unpublished,
  timeout,
  disconnected,
  internal,
}

class FfiConverterDataTrackSubscribeException {
  static LiftRetVal<DataTrackSubscribeException> read(Uint8List buf) {
    final index = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    switch (index) {
      case 1:
        return LiftRetVal(DataTrackSubscribeException.unpublished, 4);
      case 2:
        return LiftRetVal(DataTrackSubscribeException.timeout, 4);
      case 3:
        return LiftRetVal(DataTrackSubscribeException.disconnected, 4);
      case 4:
        return LiftRetVal(DataTrackSubscribeException.internal, 4);
      default:
        throw UniffiInternalError(
          UniffiInternalError.unexpectedEnumCase,
          "Unable to determine enum variant",
        );
    }
  }

  static DataTrackSubscribeException lift(RustBuffer buffer) {
    return FfiConverterDataTrackSubscribeException.read(buffer.asUint8List())
        .value;
  }

  static RustBuffer lower(DataTrackSubscribeException input) {
    return toRustBuffer(createUint8ListFromInt(input.index + 1));
  }

  static int allocationSize(DataTrackSubscribeException _value) {
    return 4;
  }

  static int write(DataTrackSubscribeException value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, value.index + 1);
    return 4;
  }
}

class DataTrackSubscribeExceptionErrorHandler
    extends UniffiRustCallStatusErrorHandler {
  @override
  Exception lift(RustBuffer errorBuf) {
    return FfiConverterDataTrackSubscribeException.lift(errorBuf);
  }
}

final DataTrackSubscribeExceptionErrorHandler
dataTrackSubscribeExceptionErrorHandler =
    DataTrackSubscribeExceptionErrorHandler();

abstract class DataTrackFrameEncoding {
  RustBuffer lower();
  int allocationSize();
  int write(Uint8List buf);
}

class FfiConverterDataTrackFrameEncoding {
  static DataTrackFrameEncoding lift(RustBuffer buffer) {
    return FfiConverterDataTrackFrameEncoding.read(buffer.asUint8List()).value;
  }

  static LiftRetVal<DataTrackFrameEncoding> read(Uint8List buf) {
    final index = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    final subview = Uint8List.view(buf.buffer, buf.offsetInBytes + 4);
    switch (index) {
      case 1:
        final lifted = Ros1DataTrackFrameEncoding.read(subview);
        return LiftRetVal<DataTrackFrameEncoding>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 2:
        final lifted = CdrDataTrackFrameEncoding.read(subview);
        return LiftRetVal<DataTrackFrameEncoding>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 3:
        final lifted = ProtobufDataTrackFrameEncoding.read(subview);
        return LiftRetVal<DataTrackFrameEncoding>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 4:
        final lifted = FlatbufferDataTrackFrameEncoding.read(subview);
        return LiftRetVal<DataTrackFrameEncoding>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 5:
        final lifted = CborDataTrackFrameEncoding.read(subview);
        return LiftRetVal<DataTrackFrameEncoding>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 6:
        final lifted = MsgpackDataTrackFrameEncoding.read(subview);
        return LiftRetVal<DataTrackFrameEncoding>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 7:
        final lifted = JsonDataTrackFrameEncoding.read(subview);
        return LiftRetVal<DataTrackFrameEncoding>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 8:
        final lifted = OtherDataTrackFrameEncoding.read(subview);
        return LiftRetVal<DataTrackFrameEncoding>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 9:
        final lifted = CustomDataTrackFrameEncoding.read(subview);
        return LiftRetVal<DataTrackFrameEncoding>(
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

  static RustBuffer lower(DataTrackFrameEncoding value) {
    return value.lower();
  }

  static int allocationSize(DataTrackFrameEncoding value) {
    return value.allocationSize();
  }

  static int write(DataTrackFrameEncoding value, Uint8List buf) {
    return value.write(buf) - buf.offsetInBytes;
  }
}

class Ros1DataTrackFrameEncoding extends DataTrackFrameEncoding {
  Ros1DataTrackFrameEncoding();
  Ros1DataTrackFrameEncoding._();
  static LiftRetVal<Ros1DataTrackFrameEncoding> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    return LiftRetVal(Ros1DataTrackFrameEncoding._(), new_offset);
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

class CdrDataTrackFrameEncoding extends DataTrackFrameEncoding {
  CdrDataTrackFrameEncoding();
  CdrDataTrackFrameEncoding._();
  static LiftRetVal<CdrDataTrackFrameEncoding> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    return LiftRetVal(CdrDataTrackFrameEncoding._(), new_offset);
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

class ProtobufDataTrackFrameEncoding extends DataTrackFrameEncoding {
  ProtobufDataTrackFrameEncoding();
  ProtobufDataTrackFrameEncoding._();
  static LiftRetVal<ProtobufDataTrackFrameEncoding> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    return LiftRetVal(ProtobufDataTrackFrameEncoding._(), new_offset);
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

class FlatbufferDataTrackFrameEncoding extends DataTrackFrameEncoding {
  FlatbufferDataTrackFrameEncoding();
  FlatbufferDataTrackFrameEncoding._();
  static LiftRetVal<FlatbufferDataTrackFrameEncoding> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    return LiftRetVal(FlatbufferDataTrackFrameEncoding._(), new_offset);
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

class CborDataTrackFrameEncoding extends DataTrackFrameEncoding {
  CborDataTrackFrameEncoding();
  CborDataTrackFrameEncoding._();
  static LiftRetVal<CborDataTrackFrameEncoding> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    return LiftRetVal(CborDataTrackFrameEncoding._(), new_offset);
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

class MsgpackDataTrackFrameEncoding extends DataTrackFrameEncoding {
  MsgpackDataTrackFrameEncoding();
  MsgpackDataTrackFrameEncoding._();
  static LiftRetVal<MsgpackDataTrackFrameEncoding> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    return LiftRetVal(MsgpackDataTrackFrameEncoding._(), new_offset);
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

class JsonDataTrackFrameEncoding extends DataTrackFrameEncoding {
  JsonDataTrackFrameEncoding();
  JsonDataTrackFrameEncoding._();
  static LiftRetVal<JsonDataTrackFrameEncoding> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    return LiftRetVal(JsonDataTrackFrameEncoding._(), new_offset);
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

class OtherDataTrackFrameEncoding extends DataTrackFrameEncoding {
  OtherDataTrackFrameEncoding();
  OtherDataTrackFrameEncoding._();
  static LiftRetVal<OtherDataTrackFrameEncoding> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    return LiftRetVal(OtherDataTrackFrameEncoding._(), new_offset);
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

class CustomDataTrackFrameEncoding extends DataTrackFrameEncoding {
  final String v0;
  CustomDataTrackFrameEncoding(String this.v0);
  CustomDataTrackFrameEncoding._(String this.v0);
  static LiftRetVal<CustomDataTrackFrameEncoding> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final v0_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final v0 = v0_lifted.value;
    new_offset += v0_lifted.bytesRead;
    return LiftRetVal(CustomDataTrackFrameEncoding._(v0), new_offset);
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
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, 9);
    int new_offset = buf.offsetInBytes + 4;
    new_offset += FfiConverterString.write(
      v0,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset;
  }
}

abstract class DataTrackSchemaEncoding {
  RustBuffer lower();
  int allocationSize();
  int write(Uint8List buf);
}

class FfiConverterDataTrackSchemaEncoding {
  static DataTrackSchemaEncoding lift(RustBuffer buffer) {
    return FfiConverterDataTrackSchemaEncoding.read(buffer.asUint8List()).value;
  }

  static LiftRetVal<DataTrackSchemaEncoding> read(Uint8List buf) {
    final index = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    final subview = Uint8List.view(buf.buffer, buf.offsetInBytes + 4);
    switch (index) {
      case 1:
        final lifted = ProtobufDataTrackSchemaEncoding.read(subview);
        return LiftRetVal<DataTrackSchemaEncoding>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 2:
        final lifted = FlatbufferDataTrackSchemaEncoding.read(subview);
        return LiftRetVal<DataTrackSchemaEncoding>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 3:
        final lifted = Ros1MsgDataTrackSchemaEncoding.read(subview);
        return LiftRetVal<DataTrackSchemaEncoding>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 4:
        final lifted = Ros2MsgDataTrackSchemaEncoding.read(subview);
        return LiftRetVal<DataTrackSchemaEncoding>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 5:
        final lifted = Ros2IdlDataTrackSchemaEncoding.read(subview);
        return LiftRetVal<DataTrackSchemaEncoding>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 6:
        final lifted = OmgIdlDataTrackSchemaEncoding.read(subview);
        return LiftRetVal<DataTrackSchemaEncoding>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 7:
        final lifted = JsonSchemaDataTrackSchemaEncoding.read(subview);
        return LiftRetVal<DataTrackSchemaEncoding>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 8:
        final lifted = OtherDataTrackSchemaEncoding.read(subview);
        return LiftRetVal<DataTrackSchemaEncoding>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 9:
        final lifted = CustomDataTrackSchemaEncoding.read(subview);
        return LiftRetVal<DataTrackSchemaEncoding>(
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

  static RustBuffer lower(DataTrackSchemaEncoding value) {
    return value.lower();
  }

  static int allocationSize(DataTrackSchemaEncoding value) {
    return value.allocationSize();
  }

  static int write(DataTrackSchemaEncoding value, Uint8List buf) {
    return value.write(buf) - buf.offsetInBytes;
  }
}

class ProtobufDataTrackSchemaEncoding extends DataTrackSchemaEncoding {
  ProtobufDataTrackSchemaEncoding();
  ProtobufDataTrackSchemaEncoding._();
  static LiftRetVal<ProtobufDataTrackSchemaEncoding> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    return LiftRetVal(ProtobufDataTrackSchemaEncoding._(), new_offset);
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

class FlatbufferDataTrackSchemaEncoding extends DataTrackSchemaEncoding {
  FlatbufferDataTrackSchemaEncoding();
  FlatbufferDataTrackSchemaEncoding._();
  static LiftRetVal<FlatbufferDataTrackSchemaEncoding> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    return LiftRetVal(FlatbufferDataTrackSchemaEncoding._(), new_offset);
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

class Ros1MsgDataTrackSchemaEncoding extends DataTrackSchemaEncoding {
  Ros1MsgDataTrackSchemaEncoding();
  Ros1MsgDataTrackSchemaEncoding._();
  static LiftRetVal<Ros1MsgDataTrackSchemaEncoding> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    return LiftRetVal(Ros1MsgDataTrackSchemaEncoding._(), new_offset);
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

class Ros2MsgDataTrackSchemaEncoding extends DataTrackSchemaEncoding {
  Ros2MsgDataTrackSchemaEncoding();
  Ros2MsgDataTrackSchemaEncoding._();
  static LiftRetVal<Ros2MsgDataTrackSchemaEncoding> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    return LiftRetVal(Ros2MsgDataTrackSchemaEncoding._(), new_offset);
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

class Ros2IdlDataTrackSchemaEncoding extends DataTrackSchemaEncoding {
  Ros2IdlDataTrackSchemaEncoding();
  Ros2IdlDataTrackSchemaEncoding._();
  static LiftRetVal<Ros2IdlDataTrackSchemaEncoding> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    return LiftRetVal(Ros2IdlDataTrackSchemaEncoding._(), new_offset);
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

class OmgIdlDataTrackSchemaEncoding extends DataTrackSchemaEncoding {
  OmgIdlDataTrackSchemaEncoding();
  OmgIdlDataTrackSchemaEncoding._();
  static LiftRetVal<OmgIdlDataTrackSchemaEncoding> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    return LiftRetVal(OmgIdlDataTrackSchemaEncoding._(), new_offset);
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

class JsonSchemaDataTrackSchemaEncoding extends DataTrackSchemaEncoding {
  JsonSchemaDataTrackSchemaEncoding();
  JsonSchemaDataTrackSchemaEncoding._();
  static LiftRetVal<JsonSchemaDataTrackSchemaEncoding> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    return LiftRetVal(JsonSchemaDataTrackSchemaEncoding._(), new_offset);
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

class OtherDataTrackSchemaEncoding extends DataTrackSchemaEncoding {
  OtherDataTrackSchemaEncoding();
  OtherDataTrackSchemaEncoding._();
  static LiftRetVal<OtherDataTrackSchemaEncoding> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    return LiftRetVal(OtherDataTrackSchemaEncoding._(), new_offset);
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

class CustomDataTrackSchemaEncoding extends DataTrackSchemaEncoding {
  final String v0;
  CustomDataTrackSchemaEncoding(String this.v0);
  CustomDataTrackSchemaEncoding._(String this.v0);
  static LiftRetVal<CustomDataTrackSchemaEncoding> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final v0_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final v0 = v0_lifted.value;
    new_offset += v0_lifted.bytesRead;
    return LiftRetVal(CustomDataTrackSchemaEncoding._(v0), new_offset);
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
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, 9);
    int new_offset = buf.offsetInBytes + 4;
    new_offset += FfiConverterString.write(
      v0,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset;
  }
}

abstract class DecryptionProvider {
  Bytes decrypt(EncryptedPayload payload, String senderIdentity);
}

class FfiConverterCallbackInterfaceDecryptionProvider {
  static final _handleMap = UniffiHandleMap<DecryptionProvider>();
  static bool _vtableInitialized = false;
  static DecryptionProvider lift(Pointer<Void> handle) {
    final rawHandle = handle.address;
    if ((rawHandle & 0x1) == 0) {
      return _DecryptionProviderImpl._internal(handle);
    }
    return _handleMap.remove(rawHandle);
  }

  static Pointer<Void> lower(DecryptionProvider value) {
    if (value is _DecryptionProviderImpl) {
      return value.uniffiClonePointer();
    }
    _ensureVTableInitialized();
    final handle = _handleMap.insert(value);
    return Pointer<Void>.fromAddress(handle);
  }

  static void _ensureVTableInitialized() {
    if (!_vtableInitialized) {
      initDecryptionProviderVTable();
      _vtableInitialized = true;
    }
  }

  static LiftRetVal<DecryptionProvider> read(Uint8List buf) {
    final handle = buf.buffer.asByteData(buf.offsetInBytes).getInt64(0);
    final pointer = Pointer<Void>.fromAddress(handle);
    return LiftRetVal(lift(pointer), 8);
  }

  static int write(DecryptionProvider value, Uint8List buf) {
    final handle = lower(value);
    buf.buffer.asByteData(buf.offsetInBytes).setInt64(0, handle.address);
    return 8;
  }

  static int allocationSize(DecryptionProvider value) {
    return 8;
  }
}

typedef UniffiCallbackInterfaceDecryptionProviderMethod0 = Void Function(
  Uint64,
  RustBuffer,
  RustBuffer,
  Pointer<RustBuffer>,
  Pointer<RustCallStatus>,
);
typedef UniffiCallbackInterfaceDecryptionProviderMethod0Dart = void Function(
  int,
  RustBuffer,
  RustBuffer,
  Pointer<RustBuffer>,
  Pointer<RustCallStatus>,
);
typedef UniffiCallbackInterfaceDecryptionProviderFree = Void Function(Uint64);
typedef UniffiCallbackInterfaceDecryptionProviderFreeDart = void Function(int);
typedef UniffiCallbackInterfaceDecryptionProviderClone = Uint64 Function(
  Uint64,
);
typedef UniffiCallbackInterfaceDecryptionProviderCloneDart = int Function(int);

final class _DecryptionProviderImpl implements DecryptionProvider {
  _DecryptionProviderImpl._internal(this._ptr) {
    _DecryptionProviderImplFinalizer.attach(this, _ptr, detach: this);
  }
  static final Finalizer<Pointer<Void>> _DecryptionProviderImplFinalizer =
      Finalizer<Pointer<Void>>((ptr) {
        rustCall(
          (status) =>
              uniffi_livekit_datatrack_fn_free_decryptionprovider(ptr, status),
        );
      });
  final Pointer<Void> _ptr;
  bool _uniffiDisposed = false;
  Pointer<Void> uniffiClonePointer() {
    if (_uniffiDisposed) {
      throw StateError("Cannot use a disposed DecryptionProvider");
    }
    return rustCall(
      (status) =>
          uniffi_livekit_datatrack_fn_clone_decryptionprovider(_ptr, status),
    );
  }

  void dispose() {
    if (_uniffiDisposed) {
      return;
    }
    final status = calloc<RustCallStatus>();
    _uniffiDisposed = true;
    _DecryptionProviderImplFinalizer.detach(this);
    try {
      uniffi_livekit_datatrack_fn_free_decryptionprovider(_ptr, status);
      checkCallStatus(NullRustCallStatusErrorHandler(), status);
    } finally {
      calloc.free(status);
    }
  }

  @override
  Bytes decrypt(EncryptedPayload payload, String senderIdentity) {
    return rustCallWithLifter(
      (status) => uniffi_livekit_datatrack_fn_method_decryptionprovider_decrypt(
        uniffiClonePointer(),
        FfiConverterEncryptedPayload.lower(payload),
        FfiConverterString.lower(senderIdentity),
        status,
      ),
      FfiConverterBytes.lift,
      decryptionExceptionErrorHandler,
    );
  }
}

final class UniffiVTableCallbackInterfaceDecryptionProvider extends Struct {
  external Pointer<
    NativeFunction<UniffiCallbackInterfaceDecryptionProviderFree>
  >
  uniffiFree;
  external Pointer<
    NativeFunction<UniffiCallbackInterfaceDecryptionProviderClone>
  >
  uniffiClone;
  external Pointer<
    NativeFunction<UniffiCallbackInterfaceDecryptionProviderMethod0>
  >
  decrypt;
}

void decryptionProviderDecrypt(
  int uniffiHandle,
  RustBuffer payload,
  RustBuffer senderIdentity,
  Pointer<RustBuffer> outReturn,
  Pointer<RustCallStatus> callStatus,
) {
  final status = callStatus.ref;
  try {
    final obj = FfiConverterCallbackInterfaceDecryptionProvider._handleMap.get(
      uniffiHandle,
    );
    final arg0 = FfiConverterEncryptedPayload.lift(payload);
    final arg1 = FfiConverterString.lift(senderIdentity);
    final result = obj.decrypt(arg0, arg1);
    outReturn.ref = FfiConverterBytes.lower(result);
  } catch (e) {
    status.code = CALL_UNEXPECTED_ERROR;
    try {
      if (e is DecryptionException) {
        final buffer = FfiConverterDecryptionException.lower(e);
        status.errorBuf = buffer;
        status.code = CALL_ERROR;
      } else {
        status.errorBuf = FfiConverterString.lower(e.toString());
      }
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
    uniffiFreeRustBuffer(payload);
    uniffiFreeRustBuffer(senderIdentity);
  }
}

final Pointer<NativeFunction<UniffiCallbackInterfaceDecryptionProviderMethod0>>
decryptionProviderDecryptPointer =
    Pointer.fromFunction<UniffiCallbackInterfaceDecryptionProviderMethod0>(
      decryptionProviderDecrypt,
    );
void decryptionProviderFreeCallback(int handle) {
  try {
    FfiConverterCallbackInterfaceDecryptionProvider._handleMap.remove(handle);
  } catch (e) {}
}

final Pointer<NativeFunction<UniffiCallbackInterfaceDecryptionProviderFree>>
decryptionProviderFreePointer =
    Pointer.fromFunction<UniffiCallbackInterfaceDecryptionProviderFree>(
      decryptionProviderFreeCallback,
    );
int decryptionProviderCloneCallback(int handle) {
  try {
    final obj = FfiConverterCallbackInterfaceDecryptionProvider._handleMap.get(
      handle,
    );
    final newHandle = FfiConverterCallbackInterfaceDecryptionProvider._handleMap
        .insert(obj);
    return newHandle;
  } catch (e) {
    return 0;
  }
}

final Pointer<NativeFunction<UniffiCallbackInterfaceDecryptionProviderClone>>
decryptionProviderClonePointer =
    Pointer.fromFunction<UniffiCallbackInterfaceDecryptionProviderClone>(
      decryptionProviderCloneCallback,
      0,
    );
late final Pointer<UniffiVTableCallbackInterfaceDecryptionProvider>
decryptionProviderVTable;
void initDecryptionProviderVTable() {
  if (FfiConverterCallbackInterfaceDecryptionProvider._vtableInitialized) {
    return;
  }
  decryptionProviderVTable =
      calloc<UniffiVTableCallbackInterfaceDecryptionProvider>();
  decryptionProviderVTable.ref.uniffiFree = decryptionProviderFreePointer;
  decryptionProviderVTable.ref.uniffiClone = decryptionProviderClonePointer;
  decryptionProviderVTable.ref.decrypt = decryptionProviderDecryptPointer;
  rustCall((status) {
    uniffi_livekit_datatrack_fn_init_callback_vtable_decryptionprovider(
      decryptionProviderVTable,
    );
    checkCallStatus(NullRustCallStatusErrorHandler(), status);
  });
  FfiConverterCallbackInterfaceDecryptionProvider._vtableInitialized = true;
}

abstract class EncryptionProvider {
  EncryptedPayload encrypt(Bytes payload);
}

class FfiConverterCallbackInterfaceEncryptionProvider {
  static final _handleMap = UniffiHandleMap<EncryptionProvider>();
  static bool _vtableInitialized = false;
  static EncryptionProvider lift(Pointer<Void> handle) {
    final rawHandle = handle.address;
    if ((rawHandle & 0x1) == 0) {
      return _EncryptionProviderImpl._internal(handle);
    }
    return _handleMap.remove(rawHandle);
  }

  static Pointer<Void> lower(EncryptionProvider value) {
    if (value is _EncryptionProviderImpl) {
      return value.uniffiClonePointer();
    }
    _ensureVTableInitialized();
    final handle = _handleMap.insert(value);
    return Pointer<Void>.fromAddress(handle);
  }

  static void _ensureVTableInitialized() {
    if (!_vtableInitialized) {
      initEncryptionProviderVTable();
      _vtableInitialized = true;
    }
  }

  static LiftRetVal<EncryptionProvider> read(Uint8List buf) {
    final handle = buf.buffer.asByteData(buf.offsetInBytes).getInt64(0);
    final pointer = Pointer<Void>.fromAddress(handle);
    return LiftRetVal(lift(pointer), 8);
  }

  static int write(EncryptionProvider value, Uint8List buf) {
    final handle = lower(value);
    buf.buffer.asByteData(buf.offsetInBytes).setInt64(0, handle.address);
    return 8;
  }

  static int allocationSize(EncryptionProvider value) {
    return 8;
  }
}

typedef UniffiCallbackInterfaceEncryptionProviderMethod0 = Void Function(
  Uint64,
  RustBuffer,
  Pointer<RustBuffer>,
  Pointer<RustCallStatus>,
);
typedef UniffiCallbackInterfaceEncryptionProviderMethod0Dart = void Function(
  int,
  RustBuffer,
  Pointer<RustBuffer>,
  Pointer<RustCallStatus>,
);
typedef UniffiCallbackInterfaceEncryptionProviderFree = Void Function(Uint64);
typedef UniffiCallbackInterfaceEncryptionProviderFreeDart = void Function(int);
typedef UniffiCallbackInterfaceEncryptionProviderClone = Uint64 Function(
  Uint64,
);
typedef UniffiCallbackInterfaceEncryptionProviderCloneDart = int Function(int);

final class _EncryptionProviderImpl implements EncryptionProvider {
  _EncryptionProviderImpl._internal(this._ptr) {
    _EncryptionProviderImplFinalizer.attach(this, _ptr, detach: this);
  }
  static final Finalizer<Pointer<Void>> _EncryptionProviderImplFinalizer =
      Finalizer<Pointer<Void>>((ptr) {
        rustCall(
          (status) =>
              uniffi_livekit_datatrack_fn_free_encryptionprovider(ptr, status),
        );
      });
  final Pointer<Void> _ptr;
  bool _uniffiDisposed = false;
  Pointer<Void> uniffiClonePointer() {
    if (_uniffiDisposed) {
      throw StateError("Cannot use a disposed EncryptionProvider");
    }
    return rustCall(
      (status) =>
          uniffi_livekit_datatrack_fn_clone_encryptionprovider(_ptr, status),
    );
  }

  void dispose() {
    if (_uniffiDisposed) {
      return;
    }
    final status = calloc<RustCallStatus>();
    _uniffiDisposed = true;
    _EncryptionProviderImplFinalizer.detach(this);
    try {
      uniffi_livekit_datatrack_fn_free_encryptionprovider(_ptr, status);
      checkCallStatus(NullRustCallStatusErrorHandler(), status);
    } finally {
      calloc.free(status);
    }
  }

  @override
  EncryptedPayload encrypt(Bytes payload) {
    return rustCallWithLifter(
      (status) => uniffi_livekit_datatrack_fn_method_encryptionprovider_encrypt(
        uniffiClonePointer(),
        FfiConverterBytes.lower(payload),
        status,
      ),
      FfiConverterEncryptedPayload.lift,
      encryptionExceptionErrorHandler,
    );
  }
}

final class UniffiVTableCallbackInterfaceEncryptionProvider extends Struct {
  external Pointer<
    NativeFunction<UniffiCallbackInterfaceEncryptionProviderFree>
  >
  uniffiFree;
  external Pointer<
    NativeFunction<UniffiCallbackInterfaceEncryptionProviderClone>
  >
  uniffiClone;
  external Pointer<
    NativeFunction<UniffiCallbackInterfaceEncryptionProviderMethod0>
  >
  encrypt;
}

void encryptionProviderEncrypt(
  int uniffiHandle,
  RustBuffer payload,
  Pointer<RustBuffer> outReturn,
  Pointer<RustCallStatus> callStatus,
) {
  final status = callStatus.ref;
  try {
    final obj = FfiConverterCallbackInterfaceEncryptionProvider._handleMap.get(
      uniffiHandle,
    );
    final arg0 = FfiConverterBytes.lift(payload);
    final result = obj.encrypt(arg0);
    outReturn.ref = FfiConverterEncryptedPayload.lower(result);
  } catch (e) {
    status.code = CALL_UNEXPECTED_ERROR;
    try {
      if (e is EncryptionException) {
        final buffer = FfiConverterEncryptionException.lower(e);
        status.errorBuf = buffer;
        status.code = CALL_ERROR;
      } else {
        status.errorBuf = FfiConverterString.lower(e.toString());
      }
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
    uniffiFreeRustBuffer(payload);
  }
}

final Pointer<NativeFunction<UniffiCallbackInterfaceEncryptionProviderMethod0>>
encryptionProviderEncryptPointer =
    Pointer.fromFunction<UniffiCallbackInterfaceEncryptionProviderMethod0>(
      encryptionProviderEncrypt,
    );
void encryptionProviderFreeCallback(int handle) {
  try {
    FfiConverterCallbackInterfaceEncryptionProvider._handleMap.remove(handle);
  } catch (e) {}
}

final Pointer<NativeFunction<UniffiCallbackInterfaceEncryptionProviderFree>>
encryptionProviderFreePointer =
    Pointer.fromFunction<UniffiCallbackInterfaceEncryptionProviderFree>(
      encryptionProviderFreeCallback,
    );
int encryptionProviderCloneCallback(int handle) {
  try {
    final obj = FfiConverterCallbackInterfaceEncryptionProvider._handleMap.get(
      handle,
    );
    final newHandle = FfiConverterCallbackInterfaceEncryptionProvider._handleMap
        .insert(obj);
    return newHandle;
  } catch (e) {
    return 0;
  }
}

final Pointer<NativeFunction<UniffiCallbackInterfaceEncryptionProviderClone>>
encryptionProviderClonePointer =
    Pointer.fromFunction<UniffiCallbackInterfaceEncryptionProviderClone>(
      encryptionProviderCloneCallback,
      0,
    );
late final Pointer<UniffiVTableCallbackInterfaceEncryptionProvider>
encryptionProviderVTable;
void initEncryptionProviderVTable() {
  if (FfiConverterCallbackInterfaceEncryptionProvider._vtableInitialized) {
    return;
  }
  encryptionProviderVTable =
      calloc<UniffiVTableCallbackInterfaceEncryptionProvider>();
  encryptionProviderVTable.ref.uniffiFree = encryptionProviderFreePointer;
  encryptionProviderVTable.ref.uniffiClone = encryptionProviderClonePointer;
  encryptionProviderVTable.ref.encrypt = encryptionProviderEncryptPointer;
  rustCall((status) {
    uniffi_livekit_datatrack_fn_init_callback_vtable_encryptionprovider(
      encryptionProviderVTable,
    );
    checkCallStatus(NullRustCallStatusErrorHandler(), status);
  });
  FfiConverterCallbackInterfaceEncryptionProvider._vtableInitialized = true;
}

typedef Bytes = Uint8List;
typedef FfiConverterBytes = FfiConverterUint8List;
typedef InitializationVector = Uint8List;
typedef FfiConverterInitializationVector = FfiConverterUint8List;

class FfiConverterUInt8 {
  static int lift(int value) => value;
  static LiftRetVal<int> read(Uint8List buf) {
    return LiftRetVal(buf.buffer.asByteData(buf.offsetInBytes).getUint8(0), 1);
  }

  static int lower(int value) {
    if (value < 0 || value > 255) {
      throw ArgumentError("Value out of range for u8: " + value.toString());
    }
    return value;
  }

  static int allocationSize([int value = 0]) {
    return 1;
  }

  static int write(int value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setUint8(0, lower(value));
    return 1;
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
external Pointer<Void> uniffi_livekit_datatrack_fn_clone_decryptionprovider(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_datatrack_fn_free_decryptionprovider(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<
  Void Function(Pointer<UniffiVTableCallbackInterfaceDecryptionProvider>)
>(assetId: _uniffiAssetId)
external void
uniffi_livekit_datatrack_fn_init_callback_vtable_decryptionprovider(
  Pointer<UniffiVTableCallbackInterfaceDecryptionProvider> vtable,
);

@Native<
  RustBuffer Function(
    Pointer<Void>,
    RustBuffer,
    RustBuffer,
    Pointer<RustCallStatus>,
  )
>(assetId: _uniffiAssetId)
external RustBuffer
uniffi_livekit_datatrack_fn_method_decryptionprovider_decrypt(
  Pointer<Void> ptr,
  RustBuffer payload,
  RustBuffer sender_identity,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Pointer<Void> Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void> uniffi_livekit_datatrack_fn_clone_encryptionprovider(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_datatrack_fn_free_encryptionprovider(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<
  Void Function(Pointer<UniffiVTableCallbackInterfaceEncryptionProvider>)
>(assetId: _uniffiAssetId)
external void
uniffi_livekit_datatrack_fn_init_callback_vtable_encryptionprovider(
  Pointer<UniffiVTableCallbackInterfaceEncryptionProvider> vtable,
);

@Native<
  RustBuffer Function(Pointer<Void>, RustBuffer, Pointer<RustCallStatus>)
>(assetId: _uniffiAssetId)
external RustBuffer
uniffi_livekit_datatrack_fn_method_encryptionprovider_encrypt(
  Pointer<Void> ptr,
  RustBuffer payload,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<
  Void Function(
    Pointer<Void>,
    Pointer<NativeFunction<UniffiRustFutureContinuationCallback>>,
    Pointer<Void>,
  )
>(assetId: _uniffiAssetId)
external void ffi_livekit_datatrack_rust_future_poll_u8(
  Pointer<Void> handle,
  Pointer<NativeFunction<UniffiRustFutureContinuationCallback>> callback,
  Pointer<Void> callback_data,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_datatrack_rust_future_cancel_u8(Pointer<Void> handle);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_datatrack_rust_future_free_u8(Pointer<Void> handle);

@Native<Uint8 Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external int ffi_livekit_datatrack_rust_future_complete_u8(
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
external void ffi_livekit_datatrack_rust_future_poll_i8(
  Pointer<Void> handle,
  Pointer<NativeFunction<UniffiRustFutureContinuationCallback>> callback,
  Pointer<Void> callback_data,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_datatrack_rust_future_cancel_i8(Pointer<Void> handle);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_datatrack_rust_future_free_i8(Pointer<Void> handle);

@Native<Int8 Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external int ffi_livekit_datatrack_rust_future_complete_i8(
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
external void ffi_livekit_datatrack_rust_future_poll_u16(
  Pointer<Void> handle,
  Pointer<NativeFunction<UniffiRustFutureContinuationCallback>> callback,
  Pointer<Void> callback_data,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_datatrack_rust_future_cancel_u16(
  Pointer<Void> handle,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_datatrack_rust_future_free_u16(Pointer<Void> handle);

@Native<Uint16 Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external int ffi_livekit_datatrack_rust_future_complete_u16(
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
external void ffi_livekit_datatrack_rust_future_poll_i16(
  Pointer<Void> handle,
  Pointer<NativeFunction<UniffiRustFutureContinuationCallback>> callback,
  Pointer<Void> callback_data,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_datatrack_rust_future_cancel_i16(
  Pointer<Void> handle,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_datatrack_rust_future_free_i16(Pointer<Void> handle);

@Native<Int16 Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external int ffi_livekit_datatrack_rust_future_complete_i16(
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
external void ffi_livekit_datatrack_rust_future_poll_u32(
  Pointer<Void> handle,
  Pointer<NativeFunction<UniffiRustFutureContinuationCallback>> callback,
  Pointer<Void> callback_data,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_datatrack_rust_future_cancel_u32(
  Pointer<Void> handle,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_datatrack_rust_future_free_u32(Pointer<Void> handle);

@Native<Uint32 Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external int ffi_livekit_datatrack_rust_future_complete_u32(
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
external void ffi_livekit_datatrack_rust_future_poll_i32(
  Pointer<Void> handle,
  Pointer<NativeFunction<UniffiRustFutureContinuationCallback>> callback,
  Pointer<Void> callback_data,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_datatrack_rust_future_cancel_i32(
  Pointer<Void> handle,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_datatrack_rust_future_free_i32(Pointer<Void> handle);

@Native<Int32 Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external int ffi_livekit_datatrack_rust_future_complete_i32(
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
external void ffi_livekit_datatrack_rust_future_poll_u64(
  Pointer<Void> handle,
  Pointer<NativeFunction<UniffiRustFutureContinuationCallback>> callback,
  Pointer<Void> callback_data,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_datatrack_rust_future_cancel_u64(
  Pointer<Void> handle,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_datatrack_rust_future_free_u64(Pointer<Void> handle);

@Native<Uint64 Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external int ffi_livekit_datatrack_rust_future_complete_u64(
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
external void ffi_livekit_datatrack_rust_future_poll_i64(
  Pointer<Void> handle,
  Pointer<NativeFunction<UniffiRustFutureContinuationCallback>> callback,
  Pointer<Void> callback_data,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_datatrack_rust_future_cancel_i64(
  Pointer<Void> handle,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_datatrack_rust_future_free_i64(Pointer<Void> handle);

@Native<Int64 Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external int ffi_livekit_datatrack_rust_future_complete_i64(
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
external void ffi_livekit_datatrack_rust_future_poll_f32(
  Pointer<Void> handle,
  Pointer<NativeFunction<UniffiRustFutureContinuationCallback>> callback,
  Pointer<Void> callback_data,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_datatrack_rust_future_cancel_f32(
  Pointer<Void> handle,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_datatrack_rust_future_free_f32(Pointer<Void> handle);

@Native<Float Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external double ffi_livekit_datatrack_rust_future_complete_f32(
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
external void ffi_livekit_datatrack_rust_future_poll_f64(
  Pointer<Void> handle,
  Pointer<NativeFunction<UniffiRustFutureContinuationCallback>> callback,
  Pointer<Void> callback_data,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_datatrack_rust_future_cancel_f64(
  Pointer<Void> handle,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_datatrack_rust_future_free_f64(Pointer<Void> handle);

@Native<Double Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external double ffi_livekit_datatrack_rust_future_complete_f64(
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
external void ffi_livekit_datatrack_rust_future_poll_rust_buffer(
  Pointer<Void> handle,
  Pointer<NativeFunction<UniffiRustFutureContinuationCallback>> callback,
  Pointer<Void> callback_data,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_datatrack_rust_future_cancel_rust_buffer(
  Pointer<Void> handle,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_datatrack_rust_future_free_rust_buffer(
  Pointer<Void> handle,
);

@Native<RustBuffer Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external RustBuffer ffi_livekit_datatrack_rust_future_complete_rust_buffer(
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
external void ffi_livekit_datatrack_rust_future_poll_void(
  Pointer<Void> handle,
  Pointer<NativeFunction<UniffiRustFutureContinuationCallback>> callback,
  Pointer<Void> callback_data,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_datatrack_rust_future_cancel_void(
  Pointer<Void> handle,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_datatrack_rust_future_free_void(Pointer<Void> handle);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void ffi_livekit_datatrack_rust_future_complete_void(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_datatrack_checksum_method_decryptionprovider_decrypt();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int
uniffi_livekit_datatrack_checksum_method_encryptionprovider_encrypt();

@Native<Uint32 Function()>(assetId: _uniffiAssetId)
external int ffi_livekit_datatrack_uniffi_contract_version();

void _checkApiVersion() {
  final bindingsVersion = 30;
  final scaffoldingVersion = ffi_livekit_datatrack_uniffi_contract_version();
  if (bindingsVersion != scaffoldingVersion) {
    throw UniffiInternalError.panicked(
      "UniFFI contract version mismatch: bindings version \$bindingsVersion, scaffolding version \$scaffoldingVersion",
    );
  }
}

void _checkApiChecksums() {
  if (uniffi_livekit_datatrack_checksum_method_decryptionprovider_decrypt() !=
      1225) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_datatrack_checksum_method_encryptionprovider_encrypt() !=
      40311) {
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
