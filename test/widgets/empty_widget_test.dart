import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urun_listeleme/widgets/empty_widget.dart';

void main() {
  group('EmptyWidget Testleri', () {
    testWidgets('Boş durum mesajı ekranda gösterilmeli', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: EmptyWidget(message: 'Ürün bulunamadı')),
        ),
      );

      expect(find.text('Ürün bulunamadı'), findsOneWidget);
    });

    testWidgets('Varsayılan ikon ekranda gösterilmeli', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: EmptyWidget(message: 'Ürün bulunamadı')),
        ),
      );

      expect(find.byIcon(Icons.inventory_2_outlined), findsOneWidget);
    });

    testWidgets('Özel ikon ve mesaj ekranda gösterilmeli', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: EmptyWidget(
              message: 'Favori ürün bulunamadı',
              icon: Icons.favorite_border,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.favorite_border), findsOneWidget);

      expect(find.text('Favori ürün bulunamadı'), findsOneWidget);
    });
  });
}
