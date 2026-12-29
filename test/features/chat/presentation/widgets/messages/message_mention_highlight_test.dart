// Root ProviderScope built by a helper; the lint only exempts a
// ProviderScope written inline in pumpWidget.
// ignore_for_file: riverpod_lint/scoped_providers_should_specify_dependencies

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart'
    show FluxerDatabase;
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/core/theme/fluxer_layout_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_text_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_theme.dart';
import 'package:fluxer_app/core/theme/themes/dark.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/messages/message_item.dart';
import 'package:fluxer_app/features/settings/providers/preferences/chat_preferences_provider.dart';
import 'package:fluxer_app/features/settings/providers/preferences/time_format_providers.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_dart/export.dart';

import '../../../../../helpers/instance_runtime_config_override.dart';
import '../../../../../helpers/message_item_test_overrides.dart';
import '../../../../../helpers/open_test_database.dart';
import '../../../../../helpers/test_l10n.dart';

const Color _kMentionColor = Color.from(
  alpha: 1,
  red: 234 / 255,
  green: 197 / 255,
  blue: 50 / 255,
);

const MessageRenderSettings _settings = MessageRenderSettings(
  activeGuildId: null,
  renderEmbeds: false,
  renderReactions: false,
  inlineAttachmentMedia: false,
  renderSpoilers: RenderSpoilers.onClick,
  revealSpoilers: false,
  chatPreferences: ChatPreferencesState(),
  messageGroupSpacing: 16,
);

Message _message({
  required String id,
  required String content,
  required bool isMentioned,
}) {
  return Message(
    id: id,
    channelId: 'c1',
    authorId: '123456789012345678',
    authorName: 'Alice',
    content: content,
    timestamp: DateTime.utc(2026, 1, 1, 12),
    isMentioned: isMentioned,
  );
}

Widget _app(Widget child, FluxerDatabase database) {
  final colorTheme = buildDarkColorTheme();
  return ProviderScope(
    overrides: [
      fluxerDatabaseProvider.overrideWithValue(database),
      instanceRuntimeConfigOverride(),
      ...messageItemTestProviderOverrides(),
      use12HourTimeFormatProvider.overrideWithValue(false),
    ],
    child: MaterialApp(
      locale: kTestLocale,
      localizationsDelegates: fluxerLocalizationsDelegates,
      supportedLocales: FluxerLocalizations.supportedLocales,
      theme: buildFluxerTheme(
        colorTheme: colorTheme,
        textTheme: FluxerTextTheme.fromColors(colorTheme),
        layoutTheme: FluxerLayoutTheme.scaled(),
      ),
      home: Scaffold(body: child),
    ),
  );
}

Finder _mentionRowDecoration() {
  return find.byWidgetPredicate((Widget widget) {
    if (widget is! DecoratedBox) {
      return false;
    }
    final Decoration decoration = widget.decoration;
    if (decoration is! BoxDecoration) {
      return false;
    }
    final BoxBorder? border = decoration.border;
    if (border is! BorderDirectional) {
      return false;
    }
    return border.start.width == 2 &&
        border.start.color == _kMentionColor &&
        decoration.color == _kMentionColor.withValues(alpha: 0.1);
  });
}

void main() {
  late FluxerDatabase database;

  setUp(() {
    database = openTestDatabase();
  });

  group('MessageItem mention highlight', () {
    for (final String content in <String>['@everyone', '@here', 'hey <@123>']) {
      messageItemTestWidgets('highlights messages mentioning $content', (
        tester,
      ) async {
        await tester.pumpWidget(
          _app(
            MessageItem(
              message: _message(
                id: 'mention-$content',
                content: content,
                isMentioned: true,
              ),
              renderSettings: _settings,
            ),
            database,
          ),
        );
        await tester.pump();

        expect(_mentionRowDecoration(), findsOneWidget);
      });
    }

    messageItemTestWidgets('does not highlight mentions of other users', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          MessageItem(
            message: _message(
              id: 'other-mention',
              content: 'hey <@456>',
              isMentioned: false,
            ),
            renderSettings: _settings,
          ),
          database,
        ),
      );
      await tester.pump();

      expect(_mentionRowDecoration(), findsNothing);
    });
  });
}
