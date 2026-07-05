// Test de humo: verifica que la app carga, muestra las películas,
// que el buscador filtra resultados y que los favoritos se pueden marcar.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:movie_explorer/main.dart';

void main() {
  testWidgets('Muestra el catálogo de películas al iniciar', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MovieExplorer());
    await tester.pumpAndSettle();

    expect(find.text('Super Mario Bros'), findsOneWidget);
    expect(find.text('Avatar'), findsOneWidget);
  });

  testWidgets('El buscador filtra las películas por título', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MovieExplorer());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Batman');
    await tester.pumpAndSettle();

    expect(find.text('Batman'), findsOneWidget);
    expect(find.text('Avatar'), findsNothing);
  });

  testWidgets('Se puede marcar una película como favorita', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MovieExplorer());
    await tester.pumpAndSettle();

    final favoriteIcon = find.byIcon(Icons.favorite_border).first;
    await tester.tap(favoriteIcon);
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.favorite), findsWidgets);
  });
}
