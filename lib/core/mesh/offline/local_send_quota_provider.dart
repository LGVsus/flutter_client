import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/mesh/offline/local_send_quota_store.dart';

final localSendQuotaStoreProvider =
    Provider.family<LocalSendQuotaStore, String>(
      (Ref ref, String userId) => LocalSendQuotaStore(userId),
    );
