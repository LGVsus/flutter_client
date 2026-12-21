import 'dart:async';

import 'package:cross_file/cross_file.dart';
import 'package:dio/dio.dart';
import 'package:fluxer_app/features/chat/utils/attachments/file_upload_constants.dart';
import 'package:fluxer_app/features/chat/utils/attachments/multipart_utils.dart';
import 'package:fluxer_dart/export.dart';

sealed class AttachmentUploadPlan {
  const AttachmentUploadPlan({
    required this.uploadFilename,
    required this.fileSize,
    required this.contentType,
  });

  final String uploadFilename;
  final int fileSize;
  final String contentType;
}

class SingleAttachmentUploadPlan extends AttachmentUploadPlan {
  const SingleAttachmentUploadPlan({
    required super.uploadFilename,
    required super.fileSize,
    required super.contentType,
    required this.uploadUrl,
  });

  final String uploadUrl;
}

class MultipartAttachmentUploadPartPlan {
  const MultipartAttachmentUploadPartPlan({
    required this.partNumber,
    required this.uploadUrl,
  });

  final int partNumber;
  final String uploadUrl;
}

class MultipartAttachmentUploadPlan extends AttachmentUploadPlan {
  const MultipartAttachmentUploadPlan({
    required super.uploadFilename,
    required super.fileSize,
    required super.contentType,
    required this.uploadId,
    required this.partSize,
    required this.parts,
  });

  final String uploadId;
  final int partSize;
  final List<MultipartAttachmentUploadPartPlan> parts;
}

class UploadAttachmentPlanParams {
  const UploadAttachmentPlanParams({
    required this.channelId,
    required this.file,
    required this.plan,
    this.cancelToken,
    this.onPlanReady,
    this.onProgress,
  });

  final String channelId;
  final XFile file;
  final AttachmentUploadPlan plan;
  final CancelToken? cancelToken;
  final void Function({
    required String uploadFilename,
    required int fileSize,
    required String contentType,
    String? uploadId,
  })?
  onPlanReady;
  final void Function(int uploadedBytes, int totalBytes)? onProgress;
}

Duration attachmentUploadSendTimeout(int bytes) {
  final Duration scaled = Duration(
    seconds: bytes ~/ _kSlowestUploadBytesPerSecond,
  );
  return scaled > _kMinUploadSendTimeout ? scaled : _kMinUploadSendTimeout;
}

const int _kSlowestUploadBytesPerSecond = 8 * 1024;
const Duration _kMinUploadSendTimeout = Duration(minutes: 10);
const Duration _kCompleteUploadReceiveTimeout = Duration(minutes: 5);
const int _kMaxUploadAttempts = 3;
const Duration _kUploadRetryBaseDelay = Duration(seconds: 1);

class AttachmentUploadClient {
  AttachmentUploadClient({
    required this._apiDio,
    required this._uploadDio,
    this._multipartConcurrency = kMultipartUploadConcurrency,
    Duration retryDelay = _kUploadRetryBaseDelay,
  }) : _retryBaseDelay = retryDelay;

  final Dio _apiDio;
  final Dio _uploadDio;
  final int _multipartConcurrency;
  final Duration _retryBaseDelay;

  Future<AttachmentUploadPlan> requestAttachmentUploadPlan({
    required String channelId,
    required int attachmentId,
    required String filename,
    required int fileSize,
    required String contentType,
    CancelToken? cancelToken,
  }) async {
    final Response<Map<String, dynamic>> reply = await _apiDio
        .post<Map<String, dynamic>>(
          '/channels/$channelId/attachments',
          data: PresignedAttachmentUploadRequest(
            attachments: <PresignedAttachmentUploadRequestItem>[
              PresignedAttachmentUploadRequestItem(
                id: attachmentId,
                filename: filename,
                fileSize: fileSize,
                contentType: contentType,
              ),
            ],
          ).toJson(),
          cancelToken: cancelToken,
        );
    final PresignedAttachmentUploadResponse response =
        PresignedAttachmentUploadResponse.fromJson(reply.data!);
    if (response.attachments.isEmpty) {
      throw StateError('Missing attachment upload plan');
    }
    final PresignedAttachmentUploadResponseItem raw =
        response.attachments.single;
    return _planFromSdk(raw);
  }

  AttachmentUploadPlan _planFromSdk(PresignedAttachmentUploadResponseItem raw) {
    if (raw.toJson()['upload_mode'] == 'multipart') {
      final m = raw.toMultipartPresignedAttachmentUploadResponseItem();
      return MultipartAttachmentUploadPlan(
        uploadFilename: m.uploadFilename,
        fileSize: m.fileSize,
        contentType: m.contentType,
        uploadId: m.uploadId,
        partSize: m.partSize,
        parts: m.parts
            .map(
              (MultipartPresignedAttachmentUploadResponseItemParts e) =>
                  MultipartAttachmentUploadPartPlan(
                    partNumber: e.partNumber,
                    uploadUrl: e.uploadUrl,
                  ),
            )
            .toList(),
      );
    }
    final s = raw.toSinglepartPresignedAttachmentUploadResponseItem();
    return SingleAttachmentUploadPlan(
      uploadFilename: s.uploadFilename,
      fileSize: s.fileSize,
      contentType: s.contentType,
      uploadUrl: s.uploadUrl,
    );
  }

  Future<void> uploadAttachmentPlan(UploadAttachmentPlanParams params) async {
    final AttachmentUploadPlan plan = params.plan;
    if (plan is MultipartAttachmentUploadPlan) {
      await _uploadMultipartAttachmentPlan(params, plan);
    } else if (plan is SingleAttachmentUploadPlan) {
      await _uploadSingleAttachmentPlan(params, plan);
    }
  }

  Future<void> _uploadSingleAttachmentPlan(
    UploadAttachmentPlanParams params,
    SingleAttachmentUploadPlan plan,
  ) async {
    params.onPlanReady?.call(
      uploadFilename: plan.uploadFilename,
      fileSize: plan.fileSize,
      contentType: plan.contentType,
      uploadId: null,
    );
    final String normalizedType = _normalizedContentType(params.file);
    final int totalBytes = await params.file.length();
    await _putUploadWithRetry(
      uploadUrl: plan.uploadUrl,
      openBody: params.file.openRead,
      contentLength: totalBytes,
      contentType: normalizedType,
      cancelToken: params.cancelToken,
      onAttemptStart: () {
        params.onProgress?.call(0, totalBytes);
      },
      onProgress: (int sent, int total) {
        params.onProgress?.call(sent, total);
      },
    );
    params.onProgress?.call(totalBytes, totalBytes);
  }

  Future<void> _uploadMultipartAttachmentPlan(
    UploadAttachmentPlanParams params,
    MultipartAttachmentUploadPlan plan,
  ) async {
    params.onPlanReady?.call(
      uploadFilename: plan.uploadFilename,
      fileSize: plan.fileSize,
      contentType: plan.contentType,
      uploadId: plan.uploadId,
    );
    final XFile file = params.file;
    final int totalBytes = await file.length();
    final String normalizedType = _normalizedContentType(file);
    final List<MultipartAttachmentUploadPartPlan> parts = plan.parts;
    final List<int> loadedByPart = List<int>.filled(parts.length, 0);
    void reportProgress() {
      final int sum = loadedByPart.fold<int>(0, (int a, int b) => a + b);
      params.onProgress?.call(sum, totalBytes);
    }

    await _runWithConcurrency(parts, _multipartConcurrency, (
      MultipartAttachmentUploadPartPlan part,
      int index,
    ) async {
      final ({int startInclusive, int endExclusive}) range =
          computeMultipartPartByteRange(
            partNumberOneBased: part.partNumber,
            partSizeBytes: plan.partSize,
            totalFileBytes: totalBytes,
          );
      final int chunkLength = range.endExclusive - range.startInclusive;
      await _putUploadWithRetry(
        uploadUrl: part.uploadUrl,
        openBody: () => file.openRead(range.startInclusive, range.endExclusive),
        contentLength: chunkLength,
        contentType: normalizedType,
        cancelToken: params.cancelToken,
        onAttemptStart: () {
          loadedByPart[index] = 0;
          reportProgress();
        },
        onProgress: (int sent, int chunkTotal) {
          loadedByPart[index] = sent < chunkLength ? sent : chunkLength;
          reportProgress();
        },
      );
      loadedByPart[index] = chunkLength;
      reportProgress();
    });

    await _apiDio.post<Map<String, dynamic>>(
      '/channels/${params.channelId}/attachments/complete',
      data: CompleteMultipartAttachmentUploadRequest(
        uploads: <CompleteMultipartAttachmentUploadItem>[
          CompleteMultipartAttachmentUploadItem(
            uploadFilename: plan.uploadFilename,
            uploadId: plan.uploadId,
          ),
        ],
      ).toJson(),
      cancelToken: params.cancelToken,
      options: Options(receiveTimeout: _kCompleteUploadReceiveTimeout),
    );
    params.onProgress?.call(totalBytes, totalBytes);
  }

  Future<void> _putUploadWithRetry({
    required String uploadUrl,
    required Stream<List<int>> Function() openBody,
    required int contentLength,
    required String contentType,
    required CancelToken? cancelToken,
    required void Function(int sent, int total) onProgress,
    void Function()? onAttemptStart,
  }) async {
    for (int attempt = 1; ; attempt += 1) {
      onAttemptStart?.call();
      try {
        await _uploadDio.put<dynamic>(
          uploadUrl,
          data: openBody(),
          cancelToken: cancelToken,
          options: Options(
            contentType: contentType,
            sendTimeout: attachmentUploadSendTimeout(contentLength),
            headers: <String, dynamic>{
              Headers.contentLengthHeader: contentLength,
            },
          ),
          onSendProgress: onProgress,
        );
        return;
      } on DioException catch (error) {
        if (attempt >= _kMaxUploadAttempts || !_isRetryableUploadError(error)) {
          rethrow;
        }
        await _waitBeforeUploadRetry(attempt, cancelToken, uploadUrl);
      }
    }
  }

  bool _isRetryableUploadError(DioException error) {
    if (error.type == DioExceptionType.cancel) {
      return false;
    }
    final int? status = error.response?.statusCode;
    if (status == null) {
      return true;
    }
    return status == 408 || status == 425 || status == 429 || status >= 500;
  }

  Future<void> _waitBeforeUploadRetry(
    int attempt,
    CancelToken? cancelToken,
    String uploadUrl,
  ) async {
    void throwCancelled() {
      throw DioException(
        requestOptions: RequestOptions(path: uploadUrl),
        type: DioExceptionType.cancel,
      );
    }

    if (cancelToken?.isCancelled ?? false) {
      throwCancelled();
    }
    final Duration delay = Duration(
      milliseconds: _retryBaseDelay.inMilliseconds << (attempt - 1),
    );
    if (delay > Duration.zero) {
      final Completer<void> completer = Completer<void>();
      final Timer timer = Timer(delay, () {
        if (!completer.isCompleted) {
          completer.complete();
        }
      });
      cancelToken?.whenCancel.then((_) {
        timer.cancel();
        if (!completer.isCompleted) {
          completer.complete();
        }
      });
      await completer.future;
    }
    if (cancelToken?.isCancelled ?? false) {
      throwCancelled();
    }
  }

  Future<void> _runWithConcurrency<TItem>(
    List<TItem> items,
    int concurrency,
    Future<void> Function(TItem item, int index) worker,
  ) async {
    int nextIndex = 0;
    Future<void> runWorker() async {
      while (true) {
        final int index = nextIndex;
        nextIndex += 1;
        if (index >= items.length) {
          return;
        }
        await worker(items[index], index);
      }
    }

    final int workerCount = concurrency < 1
        ? 1
        : (concurrency > items.length ? items.length : concurrency);
    await Future.wait(
      List<Future<void>>.generate(workerCount, (_) => runWorker()),
    );
  }

  String _normalizedContentType(XFile file) {
    return file.mimeType?.trim().isNotEmpty ?? false
        ? file.mimeType!.trim()
        : 'application/octet-stream';
  }
}
