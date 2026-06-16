import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:artesanias_andinas/features/ai_chat/presentation/widgets/chat_input_bar.dart';

Widget buildBar({bool isLoading = false, void Function(String)? onSend}) {
  return MaterialApp(
    home: Scaffold(
      body: ChatInputBar(
        isLoading: isLoading,
        onSend: onSend ?? (_) {},
      ),
    ),
  );
}

void main() {
  group('ChatInputBar - interacciones y estado', () {
    testWidgets('G7-T1: muestra TextField y botón de envío', (tester) async {
      await tester.pumpWidget(buildBar());
      expect(find.byType(TextField), findsOneWidget);
      expect(find.byIcon(Icons.send_rounded), findsOneWidget);
    });

    testWidgets('G7-T2: botón deshabilitado cuando isLoading es true', (tester) async {
      await tester.pumpWidget(buildBar(isLoading: true));
      expect(find.byIcon(Icons.send_rounded), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('G7-T3: llama onSend con el texto correcto al tocar envío', (tester) async {
      String? enviado;
      await tester.pumpWidget(buildBar(onSend: (t) => enviado = t));
      await tester.enterText(find.byType(TextField), '¿Qué es un mate burilado?');
      await tester.pump();
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pump();
      expect(enviado, '¿Qué es un mate burilado?');
    });

    testWidgets('G7-T4: botón deshabilitado cuando el TextField está vacío', (tester) async {
      await tester.pumpWidget(buildBar());
      final iconBtn = tester.widget<IconButton>(
        find.ancestor(
          of: find.byIcon(Icons.send_rounded),
          matching: find.byType(IconButton),
        ),
      );
      expect(iconBtn.onPressed, isNull);
    });

    testWidgets('G7-T5: limpiar el TextField después de enviar', (tester) async {
      await tester.pumpWidget(buildBar(onSend: (_) {}));
      await tester.enterText(find.byType(TextField), 'Hola Tupac');
      await tester.pump();
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pump();
      final tf = tester.widget<TextField>(find.byType(TextField));
      expect(tf.controller?.text ?? '', isEmpty);
    });
  });
}