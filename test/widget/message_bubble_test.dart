import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:artesanias_andinas/features/ai_chat/presentation/widgets/message_bubble.dart';
import 'package:artesanias_andinas/features/ai_chat/domain/entities/chat_message_entity.dart';
import '../helpers/test_helpers.dart';

Widget buildBubble(ChatMessageEntity message) {
  return MaterialApp(
    home: Scaffold(
      body: MessageBubble(message: message),
    ),
  );
}

void main() {
  group('MessageBubble - renderizado visual y estado', () {
    testWidgets('G8-T1: alinea el mensaje del usuario a la derecha', (tester) async {
      await tester.pumpWidget(buildBubble(tUserMessage));
      await tester.pump();
      final align = tester.widget<Align>(
        find.ancestor(
          of: find.text(tUserMessage.text),
          matching: find.byType(Align),
        ).first,
      );
      expect(align.alignment, Alignment.centerRight);
    });

    testWidgets('G8-T2: alinea el mensaje del modelo a la izquierda', (tester) async {
      await tester.pumpWidget(buildBubble(tModelMessage));
      await tester.pump();
      final align = tester.widget<Align>(
        find.ancestor(
          of: find.byType(Container),
          matching: find.byType(Align),
        ).first,
      );
      expect(align.alignment, Alignment.centerLeft);
    });

    testWidgets('G8-T3: renderiza Markdown en mensajes del modelo', (tester) async {
      await tester.pumpWidget(buildBubble(tModelMessage));
      await tester.pump();
      expect(find.byType(MarkdownBody), findsOneWidget);
    });

    testWidgets('G8-T4: muestra cursor parpadeante durante streaming', (tester) async {
      final streamingMsg = ChatMessageEntity(
        id: 'stream-1',
        text: 'Generando...',
        role: MessageRole.model,
        timestamp: DateTime.now(),
        isStreaming: true,
      );
      await tester.pumpWidget(buildBubble(streamingMsg));
      await tester.pump();
      expect(find.text('▌'), findsOneWidget);
    });

    testWidgets('G8-T5: NO muestra cursor cuando no está streaming', (tester) async {
      await tester.pumpWidget(buildBubble(tModelMessage));
      await tester.pump();
      expect(find.text('▌'), findsNothing);
    });
  });
}