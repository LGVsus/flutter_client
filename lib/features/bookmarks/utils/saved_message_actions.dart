import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/api/fluxer_client_provider.dart';
import 'package:fluxer_app/core/database/daos/saved_message_dao.dart';
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/core/talker.dart';
import 'package:fluxer_app/features/bookmarks/data/saved_messages_repository.dart';
import 'package:fluxer_app/features/bookmarks/domain/bookmark_item.dart';
import 'package:fluxer_app/features/bookmarks/providers/bookmark_items_provider.dart';
import 'package:fluxer_app/features/bookmarks/providers/saved_messages_provider.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/favorites/providers/rollout_provider.dart';
import 'package:fluxer_app/features/ui/toast/fluxer_toast.dart';
import 'package:fluxer_app/features/ui/toast/toast_provider.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/shared/utils/api_error_presentation.dart';
import 'package:fluxer_dart/export.dart'
    show FluxerClient, MessageResponseSchema;

Future<void> toggleSavedMessageBookmark({
  required WidgetRef ref,
  required FluxerLocalizations l10n,
  required String channelId,
  required String messageId,
}) async {
  final SavedMessagesRepository repository = ref.read(
    savedMessagesRepositoryProvider,
  );
  final Message? localMeshMessage = await repository.localMeshMessage(
    messageId,
  );
  if (ref.read(favoritesEnabledProvider) &&
      localMeshMessage == null &&
      (_savedStateIsStale(messageId) ||
          _savedStateRefreshes.containsKey(messageId))) {
    await refreshSavedState(ref, channelId: channelId, messageId: messageId);
  }
  if (await ref
      .read(fluxerDatabaseProvider)
      .savedMessageDao
      .isSaved(messageId)) {
    await unsaveMessageBookmark(ref: ref, l10n: l10n, messageId: messageId);
    return;
  }
  if (localMeshMessage != null) {
    await repository.saveLocalMeshMessage(messageId);
    ref
        .read(savedMessagesProvider.notifier)
        .handleSavedCreate(localMeshMessage);
    if (ref.read(favoritesEnabledProvider)) {
      await ref
          .read(bookmarkItemsProvider.notifier)
          .addLocalMessage(localMeshMessage);
    }
    _showBookmarkToast(ref, l10n, added: true);
    return;
  }
  try {
    if (ref.read(favoritesEnabledProvider)) {
      final BookmarkItem item = await repository.saveFavoriteMessage(
        channelId: channelId,
        messageId: messageId,
      );
      ref.read(bookmarkItemsProvider.notifier).upsert(item);
    } else {
      await repository.saveMessage(channelId: channelId, messageId: messageId);
    }
  } on Object catch (error) {
    await _showBookmarkError(ref, error);
    return;
  }
  _showBookmarkToast(ref, l10n, added: true);
}

Future<void> unsaveMessageBookmark({
  required WidgetRef ref,
  required FluxerLocalizations l10n,
  required String messageId,
}) async {
  final SavedMessagesRepository repository = ref.read(
    savedMessagesRepositoryProvider,
  );
  final Message? localMeshMessage = await repository.localMeshMessage(
    messageId,
  );
  ref.read(savedMessagesProvider.notifier).handleMessageDelete(messageId);
  if (localMeshMessage != null) {
    await repository.unsaveLocalMeshMessage(messageId);
    ref.read(bookmarkItemsProvider.notifier).removeByMessageId(messageId);
    _showBookmarkToast(ref, l10n, added: false);
    return;
  }
  try {
    if (ref.read(favoritesEnabledProvider)) {
      final bookmarkItems = ref.read(bookmarkItemsProvider.notifier);
      await bookmarkItems.ensureLoaded();
      final BookmarkItem? item = bookmarkItems.findByMessageId(messageId);
      if (item != null) {
        await bookmarkItems.remove(item);
      } else {
        await repository.unsaveMessage(messageId);
        bookmarkItems.removeByMessageId(messageId);
      }
    } else {
      await repository.unsaveMessage(messageId);
    }
  } on Object catch (error) {
    await _showBookmarkError(ref, error);
    return;
  }
  _showBookmarkToast(ref, l10n, added: false);
}

Future<void> _showBookmarkError(WidgetRef ref, Object error) {
  return showApiErrorFromRoot(ApiErrorAction.saveBookmark, error);
}

void _showBookmarkToast(
  WidgetRef ref,
  FluxerLocalizations l10n, {
  required bool added,
}) {
  ref
      .read(toastProvider.notifier)
      .show(
        FluxerToast(
          message: added
              ? l10n.savedMessagesAddedToast
              : l10n.savedMessagesRemovedToast,
          variant: FluxerToastVariant.success,
        ),
      );
}

const Duration _kSavedStateStaleAfter = Duration(minutes: 10);
const int _kSavedStateCheckLimit = 500;

final Map<String, DateTime> _savedStateCheckedAt = <String, DateTime>{};
final Map<String, Future<void>> _savedStateRefreshes = <String, Future<void>>{};

void forgetSavedStateChecks() => _savedStateCheckedAt.clear();

bool _savedStateIsStale(String messageId) {
  final DateTime? checked = _savedStateCheckedAt[messageId];
  return checked == null ||
      DateTime.now().difference(checked) >= _kSavedStateStaleAfter;
}

void _noteSavedStateChecked(String messageId) {
  _savedStateCheckedAt.remove(messageId);
  if (_savedStateCheckedAt.length >= _kSavedStateCheckLimit) {
    _savedStateCheckedAt.remove(_savedStateCheckedAt.keys.first);
  }
  _savedStateCheckedAt[messageId] = DateTime.now();
}

Future<void> refreshSavedState(
  WidgetRef ref, {
  required String channelId,
  required String messageId,
}) {
  final Future<void>? inFlight = _savedStateRefreshes[messageId];
  if (inFlight != null) {
    return inFlight;
  }
  final Future<void> refresh = _requestSavedState(
    ref.read(fluxerClientProvider),
    ref.read(fluxerDatabaseProvider).savedMessageDao,
    channelId: channelId,
    messageId: messageId,
  ).whenComplete(() => _savedStateRefreshes.remove(messageId));
  _savedStateRefreshes[messageId] = refresh;
  return refresh;
}

Future<void> _requestSavedState(
  FluxerClient client,
  SavedMessageDao dao, {
  required String channelId,
  required String messageId,
}) async {
  try {
    final MessageResponseSchema message = await client.channels.getMessage(
      channelId: channelId,
      messageId: messageId,
      withSaved: 'true',
    );
    final bool? saved = message.saved;
    if (saved == null) {
      return;
    }
    _noteSavedStateChecked(messageId);
    if (saved) {
      await dao.addSavedMessage(messageId);
    } else {
      await dao.removeSavedMessages(<String>[messageId]);
    }
  } on Object catch (error) {
    talker.warning('[Bookmarks] Saved state refresh failed: $error');
  }
}

void refreshSavedStateIfStale(WidgetRef ref, Message message) {
  if (message.deliveryState != MessageDeliveryState.sent ||
      !message.supportsInteractiveActions ||
      !ref.read(favoritesEnabledProvider) ||
      !_savedStateIsStale(message.id)) {
    return;
  }
  _noteSavedStateChecked(message.id);
  unawaited(
    refreshSavedState(ref, channelId: message.channelId, messageId: message.id),
  );
}
