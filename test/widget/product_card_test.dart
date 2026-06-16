import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:artesanias_andinas/features/products/presentation/widgets/product_card.dart';
import '../helpers/test_helpers.dart';

Widget buildCard({ProductEntity? product, VoidCallback? onTap}) {
  return MaterialApp(
    home: Scaffold(
      body: ProductCard(
        product: product ?? tProduct1,
        onTap: onTap ?? () {},
      ),
    ),
  );
}

void main() {
  group('ProductCard - renderizado e interacciones', () {
    testWidgets('G6-T1: muestra nombre y precio', (tester) async {
      await tester.pumpWidget(buildCard());
      await tester.pump();
      expect(find.text('Chuspa Inca'), findsOneWidget);
      expect(find.textContaining('45.0'), findsOneWidget);
    });

    testWidgets('G6-T2: muestra badge con la categoría del producto', (tester) async {
      await tester.pumpWidget(buildCard());
      await tester.pump();
      expect(find.text('textiles'), findsOneWidget);
    });

    testWidgets('G6-T3: muestra icono de imagen al fallar la carga', (tester) async {
      await tester.pumpWidget(buildCard(product: tProduct2));
      await tester.pump();
      expect(find.byIcon(Icons.image_not_supported), findsOneWidget);
    });

    testWidgets('G6-T4: llama onTap al tocar la tarjeta', (tester) async {
      bool tapped = false;
      await tester.pumpWidget(buildCard(onTap: () => tapped = true));
      await tester.pump();
      await tester.tap(find.byType(ProductCard));
      await tester.pump();
      expect(tapped, isTrue);
    });

    testWidgets('G6-T5: muestra nombre del artesano', (tester) async {
      await tester.pumpWidget(buildCard());
      await tester.pump();
      expect(find.textContaining('María'), findsOneWidget);
    });
  });
}