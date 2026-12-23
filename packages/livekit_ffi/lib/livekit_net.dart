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

class WsConnectResult {
  final WsConnection connection;
  WsConnectResult({required this.connection});
}

class FfiConverterWsConnectResult {
  static WsConnectResult lift(RustBuffer buf) {
    return FfiConverterWsConnectResult.read(buf.asUint8List()).value;
  }

  static LiftRetVal<WsConnectResult> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final connection_lifted = FfiConverterCallbackInterfaceWsConnection.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final connection = connection_lifted.value;
    new_offset += connection_lifted.bytesRead;
    return LiftRetVal(
      WsConnectResult(connection: connection),
      new_offset - buf.offsetInBytes,
    );
  }

  static RustBuffer lower(WsConnectResult value) {
    final total_length =
        FfiConverterCallbackInterfaceWsConnection.allocationSize(
          value.connection,
        ) +
        0;
    final buf = Uint8List(total_length);
    write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(WsConnectResult value, Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    new_offset += FfiConverterCallbackInterfaceWsConnection.write(
      value.connection,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset - buf.offsetInBytes;
  }

  static int allocationSize(WsConnectResult value) {
    return FfiConverterCallbackInterfaceWsConnection.allocationSize(
          value.connection,
        ) +
        0;
  }
}

class Header {
  final String name;
  final String value;
  Header({required this.name, required this.value});
}

class FfiConverterHeader {
  static Header lift(RustBuffer buf) {
    return FfiConverterHeader.read(buf.asUint8List()).value;
  }

  static LiftRetVal<Header> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final name_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final name = name_lifted.value;
    new_offset += name_lifted.bytesRead;
    final value_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final value = value_lifted.value;
    new_offset += value_lifted.bytesRead;
    return LiftRetVal(
      Header(name: name, value: value),
      new_offset - buf.offsetInBytes,
    );
  }

  static RustBuffer lower(Header value) {
    final total_length =
        FfiConverterString.allocationSize(value.name) +
        FfiConverterString.allocationSize(value.value) +
        0;
    final buf = Uint8List(total_length);
    write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(Header value, Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    new_offset += FfiConverterString.write(
      value.name,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterString.write(
      value.value,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset - buf.offsetInBytes;
  }

  static int allocationSize(Header value) {
    return FfiConverterString.allocationSize(value.name) +
        FfiConverterString.allocationSize(value.value) +
        0;
  }
}

class HttpResponse {
  final int status;
  final List<Header> headers;
  final Uint8List body;
  HttpResponse({
    required this.status,
    required this.headers,
    required this.body,
  });
}

class FfiConverterHttpResponse {
  static HttpResponse lift(RustBuffer buf) {
    return FfiConverterHttpResponse.read(buf.asUint8List()).value;
  }

  static LiftRetVal<HttpResponse> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final status_lifted = FfiConverterUInt16.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final status = status_lifted.value;
    new_offset += status_lifted.bytesRead;
    final headers_lifted = FfiConverterSequenceHeader.read(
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
      HttpResponse(status: status, headers: headers, body: body),
      new_offset - buf.offsetInBytes,
    );
  }

  static RustBuffer lower(HttpResponse value) {
    final total_length =
        FfiConverterUInt16.allocationSize(value.status) +
        FfiConverterSequenceHeader.allocationSize(value.headers) +
        FfiConverterUint8List.allocationSize(value.body) +
        0;
    final buf = Uint8List(total_length);
    write(value, buf);
    return toRustBuffer(buf);
  }

  static int write(HttpResponse value, Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    new_offset += FfiConverterUInt16.write(
      value.status,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterSequenceHeader.write(
      value.headers,
      Uint8List.view(buf.buffer, new_offset),
    );
    new_offset += FfiConverterUint8List.write(
      value.body,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset - buf.offsetInBytes;
  }

  static int allocationSize(HttpResponse value) {
    return FfiConverterUInt16.allocationSize(value.status) +
        FfiConverterSequenceHeader.allocationSize(value.headers) +
        FfiConverterUint8List.allocationSize(value.body) +
        0;
  }
}

enum HttpMethod { get_, post }

class FfiConverterHttpMethod {
  static LiftRetVal<HttpMethod> read(Uint8List buf) {
    final index = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    switch (index) {
      case 1:
        return LiftRetVal(HttpMethod.get_, 4);
      case 2:
        return LiftRetVal(HttpMethod.post, 4);
      default:
        throw UniffiInternalError(
          UniffiInternalError.unexpectedEnumCase,
          "Unable to determine enum variant",
        );
    }
  }

  static HttpMethod lift(RustBuffer buffer) {
    return FfiConverterHttpMethod.read(buffer.asUint8List()).value;
  }

  static RustBuffer lower(HttpMethod input) {
    return toRustBuffer(createUint8ListFromInt(input.index + 1));
  }

  static int allocationSize(HttpMethod _value) {
    return 4;
  }

  static int write(HttpMethod value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, value.index + 1);
    return 4;
  }
}

abstract class TransportException implements Exception {
  RustBuffer lower();
  int allocationSize();
  int write(Uint8List buf);
}

class FfiConverterTransportException {
  static TransportException lift(RustBuffer buffer) {
    return FfiConverterTransportException.read(buffer.asUint8List()).value;
  }

  static LiftRetVal<TransportException> read(Uint8List buf) {
    final index = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    final subview = Uint8List.view(buf.buffer, buf.offsetInBytes + 4);
    switch (index) {
      case 1:
        final lifted = TimeoutTransportException.read(subview);
        return LiftRetVal<TransportException>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 2:
        final lifted = ConnectionTransportException.read(subview);
        return LiftRetVal<TransportException>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 3:
        final lifted = HttpTransportException.read(subview);
        return LiftRetVal<TransportException>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 4:
        final lifted = ResponseTooLargeTransportException.read(subview);
        return LiftRetVal<TransportException>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 5:
        final lifted = ClosedTransportException.read(subview);
        return LiftRetVal<TransportException>(
          lifted.value,
          lifted.bytesRead - subview.offsetInBytes + 4,
        );
      case 6:
        final lifted = OtherTransportException.read(subview);
        return LiftRetVal<TransportException>(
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

  static RustBuffer lower(TransportException value) {
    return value.lower();
  }

  static int allocationSize(TransportException value) {
    return value.allocationSize();
  }

  static int write(TransportException value, Uint8List buf) {
    return value.write(buf) - buf.offsetInBytes;
  }
}

class TimeoutTransportException extends TransportException {
  TimeoutTransportException();
  TimeoutTransportException._();
  static LiftRetVal<TimeoutTransportException> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    return LiftRetVal(TimeoutTransportException._(), new_offset);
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
    return "TimeoutTransportException";
  }
}

class ConnectionTransportException extends TransportException {
  final String v0;
  ConnectionTransportException(String this.v0);
  ConnectionTransportException._(String this.v0);
  static LiftRetVal<ConnectionTransportException> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final v0_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final v0 = v0_lifted.value;
    new_offset += v0_lifted.bytesRead;
    return LiftRetVal(ConnectionTransportException._(v0), new_offset);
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
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, 2);
    int new_offset = buf.offsetInBytes + 4;
    new_offset += FfiConverterString.write(
      v0,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset;
  }

  @override
  String toString() {
    return "ConnectionTransportException($v0)";
  }
}

class HttpTransportException extends TransportException {
  final int status;
  HttpTransportException(int this.status);
  HttpTransportException._(int this.status);
  static LiftRetVal<HttpTransportException> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final status_lifted = FfiConverterUInt16.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final status = status_lifted.value;
    new_offset += status_lifted.bytesRead;
    return LiftRetVal(HttpTransportException._(status), new_offset);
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
    return "HttpTransportException($status)";
  }
}

class ResponseTooLargeTransportException extends TransportException {
  final List<Header> headers;
  ResponseTooLargeTransportException(List<Header> this.headers);
  ResponseTooLargeTransportException._(List<Header> this.headers);
  static LiftRetVal<ResponseTooLargeTransportException> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final headers_lifted = FfiConverterSequenceHeader.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final headers = headers_lifted.value;
    new_offset += headers_lifted.bytesRead;
    return LiftRetVal(
      ResponseTooLargeTransportException._(headers),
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
    return FfiConverterSequenceHeader.allocationSize(headers) + 4;
  }

  @override
  int write(Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, 4);
    int new_offset = buf.offsetInBytes + 4;
    new_offset += FfiConverterSequenceHeader.write(
      headers,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset;
  }

  @override
  String toString() {
    return "ResponseTooLargeTransportException($headers)";
  }
}

class ClosedTransportException extends TransportException {
  ClosedTransportException();
  ClosedTransportException._();
  static LiftRetVal<ClosedTransportException> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    return LiftRetVal(ClosedTransportException._(), new_offset);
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
    return "ClosedTransportException";
  }
}

class OtherTransportException extends TransportException {
  final String v0;
  OtherTransportException(String this.v0);
  OtherTransportException._(String this.v0);
  static LiftRetVal<OtherTransportException> read(Uint8List buf) {
    int new_offset = buf.offsetInBytes;
    final v0_lifted = FfiConverterString.read(
      Uint8List.view(buf.buffer, new_offset),
    );
    final v0 = v0_lifted.value;
    new_offset += v0_lifted.bytesRead;
    return LiftRetVal(OtherTransportException._(v0), new_offset);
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
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, 6);
    int new_offset = buf.offsetInBytes + 4;
    new_offset += FfiConverterString.write(
      v0,
      Uint8List.view(buf.buffer, new_offset),
    );
    return new_offset;
  }

  @override
  String toString() {
    return "OtherTransportException($v0)";
  }
}

class TransportExceptionErrorHandler extends UniffiRustCallStatusErrorHandler {
  @override
  Exception lift(RustBuffer errorBuf) {
    return FfiConverterTransportException.lift(errorBuf);
  }
}

final TransportExceptionErrorHandler transportExceptionErrorHandler =
    TransportExceptionErrorHandler();

abstract class HttpClient {
  Future<HttpResponse> request(
    HttpMethod method,
    String url,
    List<Header> headers,
    Uint8List? body,
  );
}

class FfiConverterCallbackInterfaceHttpClient {
  static final _handleMap = UniffiHandleMap<HttpClient>();
  static bool _vtableInitialized = false;
  static HttpClient lift(Pointer<Void> handle) {
    final rawHandle = handle.address;
    if ((rawHandle & 0x1) == 0) {
      return _HttpClientImpl._internal(handle);
    }
    return _handleMap.remove(rawHandle);
  }

  static Pointer<Void> lower(HttpClient value) {
    if (value is _HttpClientImpl) {
      return value.uniffiClonePointer();
    }
    _ensureVTableInitialized();
    final handle = _handleMap.insert(value);
    return Pointer<Void>.fromAddress(handle);
  }

  static void _ensureVTableInitialized() {
    if (!_vtableInitialized) {
      initHttpClientVTable();
      _vtableInitialized = true;
    }
  }

  static LiftRetVal<HttpClient> read(Uint8List buf) {
    final handle = buf.buffer.asByteData(buf.offsetInBytes).getInt64(0);
    final pointer = Pointer<Void>.fromAddress(handle);
    return LiftRetVal(lift(pointer), 8);
  }

  static int write(HttpClient value, Uint8List buf) {
    final handle = lower(value);
    buf.buffer.asByteData(buf.offsetInBytes).setInt64(0, handle.address);
    return 8;
  }

  static int allocationSize(HttpClient value) {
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

typedef UniffiCallbackInterfaceHttpClientMethod0 = Void Function(
  Uint64,
  Int32,
  RustBuffer,
  RustBuffer,
  RustBuffer,
  Pointer<NativeFunction<UniffiForeignFutureCompleteRustBuffer>>,
  Uint64,
  Pointer<UniffiForeignFuture>,
);
typedef UniffiCallbackInterfaceHttpClientMethod0Dart = void Function(
  int,
  int,
  RustBuffer,
  RustBuffer,
  RustBuffer,
  Pointer<NativeFunction<UniffiForeignFutureCompleteRustBuffer>>,
  int,
  Pointer<UniffiForeignFuture>,
);
typedef UniffiCallbackInterfaceHttpClientFree = Void Function(Uint64);
typedef UniffiCallbackInterfaceHttpClientFreeDart = void Function(int);
typedef UniffiCallbackInterfaceHttpClientClone = Uint64 Function(Uint64);
typedef UniffiCallbackInterfaceHttpClientCloneDart = int Function(int);

final class _HttpClientImpl implements HttpClient {
  _HttpClientImpl._internal(this._ptr) {
    _HttpClientImplFinalizer.attach(this, _ptr, detach: this);
  }
  static final Finalizer<Pointer<Void>> _HttpClientImplFinalizer =
      Finalizer<Pointer<Void>>((ptr) {
        rustCall(
          (status) => uniffi_livekit_net_fn_free_httpclient(ptr, status),
        );
      });
  final Pointer<Void> _ptr;
  bool _uniffiDisposed = false;
  Pointer<Void> uniffiClonePointer() {
    if (_uniffiDisposed) {
      throw StateError("Cannot use a disposed HttpClient");
    }
    return rustCall(
      (status) => uniffi_livekit_net_fn_clone_httpclient(_ptr, status),
    );
  }

  void dispose() {
    if (_uniffiDisposed) {
      return;
    }
    final status = calloc<RustCallStatus>();
    _uniffiDisposed = true;
    _HttpClientImplFinalizer.detach(this);
    try {
      uniffi_livekit_net_fn_free_httpclient(_ptr, status);
      checkCallStatus(NullRustCallStatusErrorHandler(), status);
    } finally {
      calloc.free(status);
    }
  }

  @override
  Future<HttpResponse> request(
    HttpMethod method,
    String url,
    List<Header> headers,
    Uint8List? body,
  ) {
    return uniffiRustCallAsync(
      () => uniffi_livekit_net_fn_method_httpclient_request(
        uniffiClonePointer(),
        FfiConverterHttpMethod.lower(method),
        FfiConverterString.lower(url),
        FfiConverterSequenceHeader.lower(headers),
        FfiConverterOptionalUint8List.lower(body),
      ),
      ffi_livekit_net_rust_future_poll_rust_buffer,
      ffi_livekit_net_rust_future_complete_rust_buffer,
      ffi_livekit_net_rust_future_free_rust_buffer,
      FfiConverterHttpResponse.lift,
      transportExceptionErrorHandler,
    );
  }
}

final class UniffiVTableCallbackInterfaceHttpClient extends Struct {
  external Pointer<NativeFunction<UniffiCallbackInterfaceHttpClientFree>>
  uniffiFree;
  external Pointer<NativeFunction<UniffiCallbackInterfaceHttpClientClone>>
  uniffiClone;
  external Pointer<NativeFunction<UniffiCallbackInterfaceHttpClientMethod0>>
  request;
}

void httpClientRequest(
  int uniffiHandle,
  int method,
  RustBuffer url,
  RustBuffer headers,
  RustBuffer body,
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
        final obj = FfiConverterCallbackInterfaceHttpClient._handleMap.get(
          uniffiHandle,
        );
        final arg0 = FfiConverterHttpMethod.read(createUint8ListFromInt(method))
            .value;
        final arg1 = FfiConverterString.lift(url);
        final arg2 = FfiConverterSequenceHeader.lift(headers);
        final arg3 = FfiConverterOptionalUint8List.lift(body);
        final result = await obj.request(arg0, arg1, arg2, arg3);
        if (completed) {
          return;
        }
        final resultStruct =
            Struct.create<UniffiForeignFutureResultRustBuffer>();
        {
          resultStruct.returnValue = FfiConverterHttpResponse.lower(result);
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
            if (e is TransportException) {
              final buffer = FfiConverterTransportException.lower(e);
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
    uniffiFreeRustBuffer(method);
    uniffiFreeRustBuffer(url);
    uniffiFreeRustBuffer(headers);
    uniffiFreeRustBuffer(body);
  }
}

final Pointer<NativeFunction<UniffiCallbackInterfaceHttpClientMethod0>>
httpClientRequestPointer =
    Pointer.fromFunction<UniffiCallbackInterfaceHttpClientMethod0>(
      httpClientRequest,
    );
void httpClientFreeCallback(int handle) {
  try {
    FfiConverterCallbackInterfaceHttpClient._handleMap.remove(handle);
  } catch (e) {}
}

final Pointer<NativeFunction<UniffiCallbackInterfaceHttpClientFree>>
httpClientFreePointer =
    Pointer.fromFunction<UniffiCallbackInterfaceHttpClientFree>(
      httpClientFreeCallback,
    );
int httpClientCloneCallback(int handle) {
  try {
    final obj = FfiConverterCallbackInterfaceHttpClient._handleMap.get(handle);
    final newHandle = FfiConverterCallbackInterfaceHttpClient._handleMap.insert(
      obj,
    );
    return newHandle;
  } catch (e) {
    return 0;
  }
}

final Pointer<NativeFunction<UniffiCallbackInterfaceHttpClientClone>>
httpClientClonePointer =
    Pointer.fromFunction<UniffiCallbackInterfaceHttpClientClone>(
      httpClientCloneCallback,
      0,
    );
late final Pointer<UniffiVTableCallbackInterfaceHttpClient> httpClientVTable;
void initHttpClientVTable() {
  if (FfiConverterCallbackInterfaceHttpClient._vtableInitialized) {
    return;
  }
  httpClientVTable = calloc<UniffiVTableCallbackInterfaceHttpClient>();
  httpClientVTable.ref.uniffiFree = httpClientFreePointer;
  httpClientVTable.ref.uniffiClone = httpClientClonePointer;
  httpClientVTable.ref.request = httpClientRequestPointer;
  rustCall((status) {
    uniffi_livekit_net_fn_init_callback_vtable_httpclient(httpClientVTable);
    checkCallStatus(NullRustCallStatusErrorHandler(), status);
  });
  FfiConverterCallbackInterfaceHttpClient._vtableInitialized = true;
}

abstract class WsClient {
  Future<WsConnectResult> connect(
    String url,
    List<Header> headers,
    int timeoutMs,
  );
}

class FfiConverterCallbackInterfaceWsClient {
  static final _handleMap = UniffiHandleMap<WsClient>();
  static bool _vtableInitialized = false;
  static WsClient lift(Pointer<Void> handle) {
    final rawHandle = handle.address;
    if ((rawHandle & 0x1) == 0) {
      return _WsClientImpl._internal(handle);
    }
    return _handleMap.remove(rawHandle);
  }

  static Pointer<Void> lower(WsClient value) {
    if (value is _WsClientImpl) {
      return value.uniffiClonePointer();
    }
    _ensureVTableInitialized();
    final handle = _handleMap.insert(value);
    return Pointer<Void>.fromAddress(handle);
  }

  static void _ensureVTableInitialized() {
    if (!_vtableInitialized) {
      initWsClientVTable();
      _vtableInitialized = true;
    }
  }

  static LiftRetVal<WsClient> read(Uint8List buf) {
    final handle = buf.buffer.asByteData(buf.offsetInBytes).getInt64(0);
    final pointer = Pointer<Void>.fromAddress(handle);
    return LiftRetVal(lift(pointer), 8);
  }

  static int write(WsClient value, Uint8List buf) {
    final handle = lower(value);
    buf.buffer.asByteData(buf.offsetInBytes).setInt64(0, handle.address);
    return 8;
  }

  static int allocationSize(WsClient value) {
    return 8;
  }
}

typedef UniffiCallbackInterfaceWsClientMethod0 = Void Function(
  Uint64,
  RustBuffer,
  RustBuffer,
  Uint64,
  Pointer<NativeFunction<UniffiForeignFutureCompleteRustBuffer>>,
  Uint64,
  Pointer<UniffiForeignFuture>,
);
typedef UniffiCallbackInterfaceWsClientMethod0Dart = void Function(
  int,
  RustBuffer,
  RustBuffer,
  int,
  Pointer<NativeFunction<UniffiForeignFutureCompleteRustBuffer>>,
  int,
  Pointer<UniffiForeignFuture>,
);
typedef UniffiCallbackInterfaceWsClientFree = Void Function(Uint64);
typedef UniffiCallbackInterfaceWsClientFreeDart = void Function(int);
typedef UniffiCallbackInterfaceWsClientClone = Uint64 Function(Uint64);
typedef UniffiCallbackInterfaceWsClientCloneDart = int Function(int);

final class _WsClientImpl implements WsClient {
  _WsClientImpl._internal(this._ptr) {
    _WsClientImplFinalizer.attach(this, _ptr, detach: this);
  }
  static final Finalizer<Pointer<Void>> _WsClientImplFinalizer =
      Finalizer<Pointer<Void>>((ptr) {
        rustCall((status) => uniffi_livekit_net_fn_free_wsclient(ptr, status));
      });
  final Pointer<Void> _ptr;
  bool _uniffiDisposed = false;
  Pointer<Void> uniffiClonePointer() {
    if (_uniffiDisposed) {
      throw StateError("Cannot use a disposed WsClient");
    }
    return rustCall(
      (status) => uniffi_livekit_net_fn_clone_wsclient(_ptr, status),
    );
  }

  void dispose() {
    if (_uniffiDisposed) {
      return;
    }
    final status = calloc<RustCallStatus>();
    _uniffiDisposed = true;
    _WsClientImplFinalizer.detach(this);
    try {
      uniffi_livekit_net_fn_free_wsclient(_ptr, status);
      checkCallStatus(NullRustCallStatusErrorHandler(), status);
    } finally {
      calloc.free(status);
    }
  }

  @override
  Future<WsConnectResult> connect(
    String url,
    List<Header> headers,
    int timeoutMs,
  ) {
    return uniffiRustCallAsync(
      () => uniffi_livekit_net_fn_method_wsclient_connect(
        uniffiClonePointer(),
        FfiConverterString.lower(url),
        FfiConverterSequenceHeader.lower(headers),
        FfiConverterUInt64.lower(timeoutMs),
      ),
      ffi_livekit_net_rust_future_poll_rust_buffer,
      ffi_livekit_net_rust_future_complete_rust_buffer,
      ffi_livekit_net_rust_future_free_rust_buffer,
      FfiConverterWsConnectResult.lift,
      transportExceptionErrorHandler,
    );
  }
}

final class UniffiVTableCallbackInterfaceWsClient extends Struct {
  external Pointer<NativeFunction<UniffiCallbackInterfaceWsClientFree>>
  uniffiFree;
  external Pointer<NativeFunction<UniffiCallbackInterfaceWsClientClone>>
  uniffiClone;
  external Pointer<NativeFunction<UniffiCallbackInterfaceWsClientMethod0>>
  connect;
}

void wsClientConnect(
  int uniffiHandle,
  RustBuffer url,
  RustBuffer headers,
  int timeoutMs,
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
        final obj = FfiConverterCallbackInterfaceWsClient._handleMap.get(
          uniffiHandle,
        );
        final arg0 = FfiConverterString.lift(url);
        final arg1 = FfiConverterSequenceHeader.lift(headers);
        final arg2 = FfiConverterUInt64.lift(timeoutMs);
        final result = await obj.connect(arg0, arg1, arg2);
        if (completed) {
          return;
        }
        final resultStruct =
            Struct.create<UniffiForeignFutureResultRustBuffer>();
        {
          resultStruct.returnValue = FfiConverterWsConnectResult.lower(result);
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
            if (e is TransportException) {
              final buffer = FfiConverterTransportException.lower(e);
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
    uniffiFreeRustBuffer(url);
    uniffiFreeRustBuffer(headers);
  }
}

final Pointer<NativeFunction<UniffiCallbackInterfaceWsClientMethod0>>
wsClientConnectPointer =
    Pointer.fromFunction<UniffiCallbackInterfaceWsClientMethod0>(
      wsClientConnect,
    );
void wsClientFreeCallback(int handle) {
  try {
    FfiConverterCallbackInterfaceWsClient._handleMap.remove(handle);
  } catch (e) {}
}

final Pointer<NativeFunction<UniffiCallbackInterfaceWsClientFree>>
wsClientFreePointer = Pointer.fromFunction<UniffiCallbackInterfaceWsClientFree>(
  wsClientFreeCallback,
);
int wsClientCloneCallback(int handle) {
  try {
    final obj = FfiConverterCallbackInterfaceWsClient._handleMap.get(handle);
    final newHandle = FfiConverterCallbackInterfaceWsClient._handleMap.insert(
      obj,
    );
    return newHandle;
  } catch (e) {
    return 0;
  }
}

final Pointer<NativeFunction<UniffiCallbackInterfaceWsClientClone>>
wsClientClonePointer =
    Pointer.fromFunction<UniffiCallbackInterfaceWsClientClone>(
      wsClientCloneCallback,
      0,
    );
late final Pointer<UniffiVTableCallbackInterfaceWsClient> wsClientVTable;
void initWsClientVTable() {
  if (FfiConverterCallbackInterfaceWsClient._vtableInitialized) {
    return;
  }
  wsClientVTable = calloc<UniffiVTableCallbackInterfaceWsClient>();
  wsClientVTable.ref.uniffiFree = wsClientFreePointer;
  wsClientVTable.ref.uniffiClone = wsClientClonePointer;
  wsClientVTable.ref.connect = wsClientConnectPointer;
  rustCall((status) {
    uniffi_livekit_net_fn_init_callback_vtable_wsclient(wsClientVTable);
    checkCallStatus(NullRustCallStatusErrorHandler(), status);
  });
  FfiConverterCallbackInterfaceWsClient._vtableInitialized = true;
}

abstract class WsConnection {
  Future<void> send(Uint8List frame);
  Future<Uint8List?> recv();
  Future<void> close();
}

class FfiConverterCallbackInterfaceWsConnection {
  static final _handleMap = UniffiHandleMap<WsConnection>();
  static bool _vtableInitialized = false;
  static WsConnection lift(Pointer<Void> handle) {
    final rawHandle = handle.address;
    if ((rawHandle & 0x1) == 0) {
      return _WsConnectionImpl._internal(handle);
    }
    return _handleMap.remove(rawHandle);
  }

  static Pointer<Void> lower(WsConnection value) {
    if (value is _WsConnectionImpl) {
      return value.uniffiClonePointer();
    }
    _ensureVTableInitialized();
    final handle = _handleMap.insert(value);
    return Pointer<Void>.fromAddress(handle);
  }

  static void _ensureVTableInitialized() {
    if (!_vtableInitialized) {
      initWsConnectionVTable();
      _vtableInitialized = true;
    }
  }

  static LiftRetVal<WsConnection> read(Uint8List buf) {
    final handle = buf.buffer.asByteData(buf.offsetInBytes).getInt64(0);
    final pointer = Pointer<Void>.fromAddress(handle);
    return LiftRetVal(lift(pointer), 8);
  }

  static int write(WsConnection value, Uint8List buf) {
    final handle = lower(value);
    buf.buffer.asByteData(buf.offsetInBytes).setInt64(0, handle.address);
    return 8;
  }

  static int allocationSize(WsConnection value) {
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

typedef UniffiCallbackInterfaceWsConnectionMethod0 = Void Function(
  Uint64,
  RustBuffer,
  Pointer<NativeFunction<UniffiForeignFutureCompleteVoid>>,
  Uint64,
  Pointer<UniffiForeignFuture>,
);
typedef UniffiCallbackInterfaceWsConnectionMethod0Dart = void Function(
  int,
  RustBuffer,
  Pointer<NativeFunction<UniffiForeignFutureCompleteVoid>>,
  int,
  Pointer<UniffiForeignFuture>,
);
typedef UniffiCallbackInterfaceWsConnectionMethod1 = Void Function(
  Uint64,
  Pointer<NativeFunction<UniffiForeignFutureCompleteRustBuffer>>,
  Uint64,
  Pointer<UniffiForeignFuture>,
);
typedef UniffiCallbackInterfaceWsConnectionMethod1Dart = void Function(
  int,
  Pointer<NativeFunction<UniffiForeignFutureCompleteRustBuffer>>,
  int,
  Pointer<UniffiForeignFuture>,
);
typedef UniffiCallbackInterfaceWsConnectionMethod2 = Void Function(
  Uint64,
  Pointer<NativeFunction<UniffiForeignFutureCompleteVoid>>,
  Uint64,
  Pointer<UniffiForeignFuture>,
);
typedef UniffiCallbackInterfaceWsConnectionMethod2Dart = void Function(
  int,
  Pointer<NativeFunction<UniffiForeignFutureCompleteVoid>>,
  int,
  Pointer<UniffiForeignFuture>,
);
typedef UniffiCallbackInterfaceWsConnectionFree = Void Function(Uint64);
typedef UniffiCallbackInterfaceWsConnectionFreeDart = void Function(int);
typedef UniffiCallbackInterfaceWsConnectionClone = Uint64 Function(Uint64);
typedef UniffiCallbackInterfaceWsConnectionCloneDart = int Function(int);

final class _WsConnectionImpl implements WsConnection {
  _WsConnectionImpl._internal(this._ptr) {
    _WsConnectionImplFinalizer.attach(this, _ptr, detach: this);
  }
  static final Finalizer<Pointer<Void>> _WsConnectionImplFinalizer =
      Finalizer<Pointer<Void>>((ptr) {
        rustCall(
          (status) => uniffi_livekit_net_fn_free_wsconnection(ptr, status),
        );
      });
  final Pointer<Void> _ptr;
  bool _uniffiDisposed = false;
  Pointer<Void> uniffiClonePointer() {
    if (_uniffiDisposed) {
      throw StateError("Cannot use a disposed WsConnection");
    }
    return rustCall(
      (status) => uniffi_livekit_net_fn_clone_wsconnection(_ptr, status),
    );
  }

  void dispose() {
    if (_uniffiDisposed) {
      return;
    }
    final status = calloc<RustCallStatus>();
    _uniffiDisposed = true;
    _WsConnectionImplFinalizer.detach(this);
    try {
      uniffi_livekit_net_fn_free_wsconnection(_ptr, status);
      checkCallStatus(NullRustCallStatusErrorHandler(), status);
    } finally {
      calloc.free(status);
    }
  }

  @override
  Future<void> send(Uint8List frame) {
    return uniffiRustCallAsync(
      () => uniffi_livekit_net_fn_method_wsconnection_send(
        uniffiClonePointer(),
        FfiConverterUint8List.lower(frame),
      ),
      ffi_livekit_net_rust_future_poll_void,
      ffi_livekit_net_rust_future_complete_void,
      ffi_livekit_net_rust_future_free_void,
      (_) {},
      transportExceptionErrorHandler,
    );
  }

  @override
  Future<Uint8List?> recv() {
    return uniffiRustCallAsync(
      () =>
          uniffi_livekit_net_fn_method_wsconnection_recv(uniffiClonePointer()),
      ffi_livekit_net_rust_future_poll_rust_buffer,
      ffi_livekit_net_rust_future_complete_rust_buffer,
      ffi_livekit_net_rust_future_free_rust_buffer,
      FfiConverterOptionalUint8List.lift,
      transportExceptionErrorHandler,
    );
  }

  @override
  Future<void> close() {
    return uniffiRustCallAsync(
      () =>
          uniffi_livekit_net_fn_method_wsconnection_close(uniffiClonePointer()),
      ffi_livekit_net_rust_future_poll_void,
      ffi_livekit_net_rust_future_complete_void,
      ffi_livekit_net_rust_future_free_void,
      (_) {},
      null,
    );
  }
}

final class UniffiVTableCallbackInterfaceWsConnection extends Struct {
  external Pointer<NativeFunction<UniffiCallbackInterfaceWsConnectionFree>>
  uniffiFree;
  external Pointer<NativeFunction<UniffiCallbackInterfaceWsConnectionClone>>
  uniffiClone;
  external Pointer<NativeFunction<UniffiCallbackInterfaceWsConnectionMethod0>>
  send;
  external Pointer<NativeFunction<UniffiCallbackInterfaceWsConnectionMethod1>>
  recv;
  external Pointer<NativeFunction<UniffiCallbackInterfaceWsConnectionMethod2>>
  close;
}

void wsConnectionSend(
  int uniffiHandle,
  RustBuffer frame,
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
        final obj = FfiConverterCallbackInterfaceWsConnection._handleMap.get(
          uniffiHandle,
        );
        final arg0 = FfiConverterUint8List.lift(frame);
        final result = await obj.send(arg0);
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
            if (e is TransportException) {
              final buffer = FfiConverterTransportException.lower(e);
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
    uniffiFreeRustBuffer(frame);
  }
}

final Pointer<NativeFunction<UniffiCallbackInterfaceWsConnectionMethod0>>
wsConnectionSendPointer =
    Pointer.fromFunction<UniffiCallbackInterfaceWsConnectionMethod0>(
      wsConnectionSend,
    );
void wsConnectionRecv(
  int uniffiHandle,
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
        final obj = FfiConverterCallbackInterfaceWsConnection._handleMap.get(
          uniffiHandle,
        );
        final result = await obj.recv();
        if (completed) {
          return;
        }
        final resultStruct =
            Struct.create<UniffiForeignFutureResultRustBuffer>();
        {
          resultStruct.returnValue = FfiConverterOptionalUint8List.lower(
            result,
          );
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
            if (e is TransportException) {
              final buffer = FfiConverterTransportException.lower(e);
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
  } finally {}
}

final Pointer<NativeFunction<UniffiCallbackInterfaceWsConnectionMethod1>>
wsConnectionRecvPointer =
    Pointer.fromFunction<UniffiCallbackInterfaceWsConnectionMethod1>(
      wsConnectionRecv,
    );
void wsConnectionClose(
  int uniffiHandle,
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
        final obj = FfiConverterCallbackInterfaceWsConnection._handleMap.get(
          uniffiHandle,
        );
        final result = await obj.close();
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
            resultStruct.callStatus.errorBuf = FfiConverterString.lower(
              e.toString(),
            );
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
  } finally {}
}

final Pointer<NativeFunction<UniffiCallbackInterfaceWsConnectionMethod2>>
wsConnectionClosePointer =
    Pointer.fromFunction<UniffiCallbackInterfaceWsConnectionMethod2>(
      wsConnectionClose,
    );
void wsConnectionFreeCallback(int handle) {
  try {
    FfiConverterCallbackInterfaceWsConnection._handleMap.remove(handle);
  } catch (e) {}
}

final Pointer<NativeFunction<UniffiCallbackInterfaceWsConnectionFree>>
wsConnectionFreePointer =
    Pointer.fromFunction<UniffiCallbackInterfaceWsConnectionFree>(
      wsConnectionFreeCallback,
    );
int wsConnectionCloneCallback(int handle) {
  try {
    final obj = FfiConverterCallbackInterfaceWsConnection._handleMap.get(
      handle,
    );
    final newHandle = FfiConverterCallbackInterfaceWsConnection._handleMap
        .insert(obj);
    return newHandle;
  } catch (e) {
    return 0;
  }
}

final Pointer<NativeFunction<UniffiCallbackInterfaceWsConnectionClone>>
wsConnectionClonePointer =
    Pointer.fromFunction<UniffiCallbackInterfaceWsConnectionClone>(
      wsConnectionCloneCallback,
      0,
    );
late final Pointer<UniffiVTableCallbackInterfaceWsConnection>
wsConnectionVTable;
void initWsConnectionVTable() {
  if (FfiConverterCallbackInterfaceWsConnection._vtableInitialized) {
    return;
  }
  wsConnectionVTable = calloc<UniffiVTableCallbackInterfaceWsConnection>();
  wsConnectionVTable.ref.uniffiFree = wsConnectionFreePointer;
  wsConnectionVTable.ref.uniffiClone = wsConnectionClonePointer;
  wsConnectionVTable.ref.send = wsConnectionSendPointer;
  wsConnectionVTable.ref.recv = wsConnectionRecvPointer;
  wsConnectionVTable.ref.close = wsConnectionClosePointer;
  rustCall((status) {
    uniffi_livekit_net_fn_init_callback_vtable_wsconnection(wsConnectionVTable);
    checkCallStatus(NullRustCallStatusErrorHandler(), status);
  });
  FfiConverterCallbackInterfaceWsConnection._vtableInitialized = true;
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

class FfiConverterSequenceHeader {
  static List<Header> lift(RustBuffer buf) {
    return FfiConverterSequenceHeader.read(buf.asUint8List()).value;
  }

  static LiftRetVal<List<Header>> read(Uint8List buf) {
    List<Header> res = [];
    final length = buf.buffer.asByteData(buf.offsetInBytes).getInt32(0);
    int offset = buf.offsetInBytes + 4;
    for (var i = 0; i < length; i++) {
      final ret = FfiConverterHeader.read(Uint8List.view(buf.buffer, offset));
      offset += ret.bytesRead;
      res.add(ret.value);
    }
    return LiftRetVal(res, offset - buf.offsetInBytes);
  }

  static int write(List<Header> value, Uint8List buf) {
    buf.buffer.asByteData(buf.offsetInBytes).setInt32(0, value.length);
    int offset = buf.offsetInBytes + 4;
    for (var i = 0; i < value.length; i++) {
      offset += FfiConverterHeader.write(
        value[i],
        Uint8List.view(buf.buffer, offset),
      );
    }
    return offset - buf.offsetInBytes;
  }

  static int allocationSize(List<Header> value) {
    return value
            .map((l) => FfiConverterHeader.allocationSize(l))
            .fold(0, (a, b) => a + b) +
        4;
  }

  static RustBuffer lower(List<Header> value) {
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
bool hasHttpClient() {
  return rustCallWithLifter(
    (status) => uniffi_livekit_net_fn_func_has_http_client(status),
    FfiConverterBool.lift,
    null,
  );
}

bool hasWsClient() {
  return rustCallWithLifter(
    (status) => uniffi_livekit_net_fn_func_has_ws_client(status),
    FfiConverterBool.lift,
    null,
  );
}

Future<HttpResponse> selfTestHttpGet({required String url}) {
  return uniffiRustCallAsync(
    () => uniffi_livekit_net_fn_func_self_test_http_get(
      FfiConverterString.lower(url),
    ),
    ffi_livekit_net_rust_future_poll_rust_buffer,
    ffi_livekit_net_rust_future_complete_rust_buffer,
    ffi_livekit_net_rust_future_free_rust_buffer,
    FfiConverterHttpResponse.lift,
    transportExceptionErrorHandler,
  );
}

Future<Uint8List> selfTestWsEcho({
  required String url,
  required Uint8List payload,
}) {
  return uniffiRustCallAsync(
    () => uniffi_livekit_net_fn_func_self_test_ws_echo(
      FfiConverterString.lower(url),
      FfiConverterUint8List.lower(payload),
    ),
    ffi_livekit_net_rust_future_poll_rust_buffer,
    ffi_livekit_net_rust_future_complete_rust_buffer,
    ffi_livekit_net_rust_future_free_rust_buffer,
    FfiConverterUint8List.lift,
    transportExceptionErrorHandler,
  );
}

void setHttpClient({required HttpClient c}) {
  return rustCall((status) {
    uniffi_livekit_net_fn_func_set_http_client(
      FfiConverterCallbackInterfaceHttpClient.lower(c),
      status,
    );
  }, null);
}

void setWsClient({required WsClient c}) {
  return rustCall((status) {
    uniffi_livekit_net_fn_func_set_ws_client(
      FfiConverterCallbackInterfaceWsClient.lower(c),
      status,
    );
  }, null);
}

@Native<Pointer<Void> Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void> uniffi_livekit_net_fn_clone_httpclient(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_net_fn_free_httpclient(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<UniffiVTableCallbackInterfaceHttpClient>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_net_fn_init_callback_vtable_httpclient(
  Pointer<UniffiVTableCallbackInterfaceHttpClient> vtable,
);

@Native<
  Pointer<Void> Function(
    Pointer<Void>,
    RustBuffer,
    RustBuffer,
    RustBuffer,
    RustBuffer,
  )
>(assetId: _uniffiAssetId)
external Pointer<Void> uniffi_livekit_net_fn_method_httpclient_request(
  Pointer<Void> ptr,
  RustBuffer method,
  RustBuffer url,
  RustBuffer headers,
  RustBuffer body,
);

@Native<Pointer<Void> Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void> uniffi_livekit_net_fn_clone_wsclient(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_net_fn_free_wsclient(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<UniffiVTableCallbackInterfaceWsClient>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_net_fn_init_callback_vtable_wsclient(
  Pointer<UniffiVTableCallbackInterfaceWsClient> vtable,
);

@Native<Pointer<Void> Function(Pointer<Void>, RustBuffer, RustBuffer, Uint64)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void> uniffi_livekit_net_fn_method_wsclient_connect(
  Pointer<Void> ptr,
  RustBuffer url,
  RustBuffer headers,
  int timeout_ms,
);

@Native<Pointer<Void> Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void> uniffi_livekit_net_fn_clone_wsconnection(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_net_fn_free_wsconnection(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<UniffiVTableCallbackInterfaceWsConnection>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_net_fn_init_callback_vtable_wsconnection(
  Pointer<UniffiVTableCallbackInterfaceWsConnection> vtable,
);

@Native<Pointer<Void> Function(Pointer<Void>, RustBuffer)>(
  assetId: _uniffiAssetId,
)
external Pointer<Void> uniffi_livekit_net_fn_method_wsconnection_send(
  Pointer<Void> ptr,
  RustBuffer frame,
);

@Native<Pointer<Void> Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external Pointer<Void> uniffi_livekit_net_fn_method_wsconnection_recv(
  Pointer<Void> ptr,
);

@Native<Pointer<Void> Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external Pointer<Void> uniffi_livekit_net_fn_method_wsconnection_close(
  Pointer<Void> ptr,
);

@Native<Int8 Function(Pointer<RustCallStatus>)>(assetId: _uniffiAssetId)
external int uniffi_livekit_net_fn_func_has_http_client(
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Int8 Function(Pointer<RustCallStatus>)>(assetId: _uniffiAssetId)
external int uniffi_livekit_net_fn_func_has_ws_client(
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Pointer<Void> Function(RustBuffer)>(assetId: _uniffiAssetId)
external Pointer<Void> uniffi_livekit_net_fn_func_self_test_http_get(
  RustBuffer url,
);

@Native<Pointer<Void> Function(RustBuffer, RustBuffer)>(assetId: _uniffiAssetId)
external Pointer<Void> uniffi_livekit_net_fn_func_self_test_ws_echo(
  RustBuffer url,
  RustBuffer payload,
);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_net_fn_func_set_http_client(
  Pointer<Void> c,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void uniffi_livekit_net_fn_func_set_ws_client(
  Pointer<Void> c,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<
  Void Function(
    Pointer<Void>,
    Pointer<NativeFunction<UniffiRustFutureContinuationCallback>>,
    Pointer<Void>,
  )
>(assetId: _uniffiAssetId)
external void ffi_livekit_net_rust_future_poll_u8(
  Pointer<Void> handle,
  Pointer<NativeFunction<UniffiRustFutureContinuationCallback>> callback,
  Pointer<Void> callback_data,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_net_rust_future_cancel_u8(Pointer<Void> handle);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_net_rust_future_free_u8(Pointer<Void> handle);

@Native<Uint8 Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external int ffi_livekit_net_rust_future_complete_u8(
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
external void ffi_livekit_net_rust_future_poll_i8(
  Pointer<Void> handle,
  Pointer<NativeFunction<UniffiRustFutureContinuationCallback>> callback,
  Pointer<Void> callback_data,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_net_rust_future_cancel_i8(Pointer<Void> handle);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_net_rust_future_free_i8(Pointer<Void> handle);

@Native<Int8 Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external int ffi_livekit_net_rust_future_complete_i8(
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
external void ffi_livekit_net_rust_future_poll_u16(
  Pointer<Void> handle,
  Pointer<NativeFunction<UniffiRustFutureContinuationCallback>> callback,
  Pointer<Void> callback_data,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_net_rust_future_cancel_u16(Pointer<Void> handle);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_net_rust_future_free_u16(Pointer<Void> handle);

@Native<Uint16 Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external int ffi_livekit_net_rust_future_complete_u16(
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
external void ffi_livekit_net_rust_future_poll_i16(
  Pointer<Void> handle,
  Pointer<NativeFunction<UniffiRustFutureContinuationCallback>> callback,
  Pointer<Void> callback_data,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_net_rust_future_cancel_i16(Pointer<Void> handle);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_net_rust_future_free_i16(Pointer<Void> handle);

@Native<Int16 Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external int ffi_livekit_net_rust_future_complete_i16(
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
external void ffi_livekit_net_rust_future_poll_u32(
  Pointer<Void> handle,
  Pointer<NativeFunction<UniffiRustFutureContinuationCallback>> callback,
  Pointer<Void> callback_data,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_net_rust_future_cancel_u32(Pointer<Void> handle);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_net_rust_future_free_u32(Pointer<Void> handle);

@Native<Uint32 Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external int ffi_livekit_net_rust_future_complete_u32(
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
external void ffi_livekit_net_rust_future_poll_i32(
  Pointer<Void> handle,
  Pointer<NativeFunction<UniffiRustFutureContinuationCallback>> callback,
  Pointer<Void> callback_data,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_net_rust_future_cancel_i32(Pointer<Void> handle);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_net_rust_future_free_i32(Pointer<Void> handle);

@Native<Int32 Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external int ffi_livekit_net_rust_future_complete_i32(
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
external void ffi_livekit_net_rust_future_poll_u64(
  Pointer<Void> handle,
  Pointer<NativeFunction<UniffiRustFutureContinuationCallback>> callback,
  Pointer<Void> callback_data,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_net_rust_future_cancel_u64(Pointer<Void> handle);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_net_rust_future_free_u64(Pointer<Void> handle);

@Native<Uint64 Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external int ffi_livekit_net_rust_future_complete_u64(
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
external void ffi_livekit_net_rust_future_poll_i64(
  Pointer<Void> handle,
  Pointer<NativeFunction<UniffiRustFutureContinuationCallback>> callback,
  Pointer<Void> callback_data,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_net_rust_future_cancel_i64(Pointer<Void> handle);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_net_rust_future_free_i64(Pointer<Void> handle);

@Native<Int64 Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external int ffi_livekit_net_rust_future_complete_i64(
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
external void ffi_livekit_net_rust_future_poll_f32(
  Pointer<Void> handle,
  Pointer<NativeFunction<UniffiRustFutureContinuationCallback>> callback,
  Pointer<Void> callback_data,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_net_rust_future_cancel_f32(Pointer<Void> handle);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_net_rust_future_free_f32(Pointer<Void> handle);

@Native<Float Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external double ffi_livekit_net_rust_future_complete_f32(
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
external void ffi_livekit_net_rust_future_poll_f64(
  Pointer<Void> handle,
  Pointer<NativeFunction<UniffiRustFutureContinuationCallback>> callback,
  Pointer<Void> callback_data,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_net_rust_future_cancel_f64(Pointer<Void> handle);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_net_rust_future_free_f64(Pointer<Void> handle);

@Native<Double Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external double ffi_livekit_net_rust_future_complete_f64(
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
external void ffi_livekit_net_rust_future_poll_rust_buffer(
  Pointer<Void> handle,
  Pointer<NativeFunction<UniffiRustFutureContinuationCallback>> callback,
  Pointer<Void> callback_data,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_net_rust_future_cancel_rust_buffer(
  Pointer<Void> handle,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_net_rust_future_free_rust_buffer(
  Pointer<Void> handle,
);

@Native<RustBuffer Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external RustBuffer ffi_livekit_net_rust_future_complete_rust_buffer(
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
external void ffi_livekit_net_rust_future_poll_void(
  Pointer<Void> handle,
  Pointer<NativeFunction<UniffiRustFutureContinuationCallback>> callback,
  Pointer<Void> callback_data,
);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_net_rust_future_cancel_void(Pointer<Void> handle);

@Native<Void Function(Pointer<Void>)>(assetId: _uniffiAssetId)
external void ffi_livekit_net_rust_future_free_void(Pointer<Void> handle);

@Native<Void Function(Pointer<Void>, Pointer<RustCallStatus>)>(
  assetId: _uniffiAssetId,
)
external void ffi_livekit_net_rust_future_complete_void(
  Pointer<Void> handle,
  Pointer<RustCallStatus> uniffiStatus,
);

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_net_checksum_func_has_http_client();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_net_checksum_func_has_ws_client();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_net_checksum_func_self_test_http_get();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_net_checksum_func_self_test_ws_echo();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_net_checksum_func_set_http_client();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_net_checksum_func_set_ws_client();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_net_checksum_method_httpclient_request();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_net_checksum_method_wsclient_connect();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_net_checksum_method_wsconnection_send();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_net_checksum_method_wsconnection_recv();

@Native<Uint16 Function()>(assetId: _uniffiAssetId)
external int uniffi_livekit_net_checksum_method_wsconnection_close();

@Native<Uint32 Function()>(assetId: _uniffiAssetId)
external int ffi_livekit_net_uniffi_contract_version();

void _checkApiVersion() {
  final bindingsVersion = 30;
  final scaffoldingVersion = ffi_livekit_net_uniffi_contract_version();
  if (bindingsVersion != scaffoldingVersion) {
    throw UniffiInternalError.panicked(
      "UniFFI contract version mismatch: bindings version \$bindingsVersion, scaffolding version \$scaffoldingVersion",
    );
  }
}

void _checkApiChecksums() {
  if (uniffi_livekit_net_checksum_func_has_http_client() != 31874) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_net_checksum_func_has_ws_client() != 1427) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_net_checksum_func_self_test_http_get() != 58956) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_net_checksum_func_self_test_ws_echo() != 54359) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_net_checksum_func_set_http_client() != 2382) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_net_checksum_func_set_ws_client() != 25157) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_net_checksum_method_httpclient_request() != 64540) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_net_checksum_method_wsclient_connect() != 54712) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_net_checksum_method_wsconnection_send() != 64949) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_net_checksum_method_wsconnection_recv() != 4606) {
    throw UniffiInternalError.panicked("UniFFI API checksum mismatch");
  }
  if (uniffi_livekit_net_checksum_method_wsconnection_close() != 13655) {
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
