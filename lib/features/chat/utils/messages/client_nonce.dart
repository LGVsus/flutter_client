import 'dart:math';

import 'package:fluxer_app/shared/utils/snowflake_time.dart';

class ClientNonceGenerator {
  ClientNonceGenerator({int? workerId})
    : _workerId = workerId ?? Random.secure().nextInt(1 << 10);

  final int _workerId;
  int _timestampMs = 0;
  int _sequence = 0;

  String next() {
    final int nowMs = DateTime.now().millisecondsSinceEpoch;
    if (nowMs > _timestampMs) {
      _timestampMs = nowMs;
      _sequence = 0;
    } else {
      _sequence = (_sequence + 1) & 0xFFF;
      if (_sequence == 0) {
        _timestampMs += 1;
      }
    }
    final int timestampPart = _timestampMs - kSnowflakeEpochMs;
    final int nonce =
        (timestampPart << 22) | ((_workerId & 0x3FF) << 12) | _sequence;
    return nonce.toString();
  }
}

final ClientNonceGenerator clientNonceGenerator = ClientNonceGenerator();
