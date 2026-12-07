import 'package:ecoruta_loja/core/textos/textos_es.dart';
import 'package:ecoruta_loja/features/horarios/presentation/widgets/badge_funda.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget envolver(Widget child) {
    return MaterialApp(home: Scaffold(body: child));
  }

  group('BadgeFunda', () {
    testWidgets(
        'muestra icono, nombre oficial y Semantics para colores conocidos',
        (WidgetTester tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();

      await tester.pumpWidget(
        envolver(
          const Column(
            children: <Widget>[
              BadgeFunda(
                nombreFunda: 'Funda verde (orgánicos)',
                claveColorFunda: 'verde',
              ),
              BadgeFunda(
                nombreFunda: 'Funda azul (reciclables)',
                claveColorFunda: 'azul',
              ),
              BadgeFunda(
                nombreFunda: 'Funda negra (rechazo)',
                claveColorFunda: 'negra',
              ),
              BadgeFunda(
                nombreFunda: 'Funda blanca (papel)',
                claveColorFunda: 'blanca',
              ),
            ],
          ),
        ),
      );

      expect(find.byIcon(Icons.eco), findsOneWidget);
      expect(find.byIcon(Icons.recycling), findsOneWidget);
      expect(find.byIcon(Icons.delete_outline), findsOneWidget);
      expect(find.byIcon(Icons.inventory_2_outlined), findsOneWidget);
      expect(find.bySemanticsLabel('Funda verde (orgánicos)'), findsOneWidget);
      expect(find.bySemanticsLabel('Funda azul (reciclables)'), findsOneWidget);
      handle.dispose();
    });

    testWidgets(
        'usa respaldo neutro para color nuevo sin rechazar nombre oficial',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        envolver(
          const BadgeFunda(
            nombreFunda: 'Funda naranja (piloto municipal)',
            claveColorFunda: 'naranja',
          ),
        ),
      );

      expect(find.byIcon(Icons.shopping_bag_outlined), findsOneWidget);
      expect(find.text('Funda naranja (piloto municipal)'), findsOneWidget);
    });

    testWidgets('muestra Funda pendiente de confirmación si falta nombreFunda',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        envolver(
          const BadgeFunda(
            nombreFunda: '   ',
            claveColorFunda: 'verde',
          ),
        ),
      );

      expect(find.byIcon(Icons.help_outline), findsOneWidget);
      expect(find.text(TextosEs.fundaPendienteConfirmacion), findsOneWidget);
    });
  });
}
