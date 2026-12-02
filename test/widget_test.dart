import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:actividad_4u3/presentation/views/catalogo_view.dart';

void main() {
  testWidgets('muestra el catálogo y el botón del monitor de sensores', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: CatalogoView()));

    expect(find.text('Catálogo'), findsOneWidget);
    expect(find.text('Laptop Pro'), findsOneWidget);
    expect(find.byTooltip('Monitor de sensores'), findsOneWidget);
  });

  testWidgets('filtra los productos por categoría', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: CatalogoView()));

    await tester.tap(find.widgetWithText(ChoiceChip, 'Hogar'));
    await tester.pumpAndSettle();

    expect(find.text('Laptop Pro'), findsNothing);
    expect(find.text('Silla Gamer'), findsOneWidget);
  });
}
