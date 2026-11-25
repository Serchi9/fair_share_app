import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'utilidades.dart';

/// Guías de accesibilidad de Flutter sobre las 7 pantallas y sus estados,
/// con la letra al 100 % y al 200 %:
/// - androidTapTargetGuideline: objetivos táctiles ≥ 48×48 (RNF-A03).
/// - labeledTapTargetGuideline: todo control tiene nombre (RNF-A04).
/// - textContrastGuideline: contraste del texto (RNF-A01).
/// Si algo se desborda con la letra grande, el test falla (RNF-A06).
/// Son pruebas automáticas: no sustituyen la revisión con TalkBack.
void main() {
  final pantallas = <String, Future<void> Function(WidgetTester)>{
    'P1 Mis viajes': (t) async {},
    'P2 Nuevo viaje': (t) => pulsarTexto(t, 'Nuevo viaje'),
    'P2 con errores': (t) async {
      await pulsarTexto(t, 'Nuevo viaje');
      await pulsarTexto(t, 'Crear viaje');
    },
    'P3 Resumen del viaje': abrirViajeEjemplo,
    'P3 tras guardar un gasto (E2)': (t) async {
      await abrirViajeEjemplo(t);
      await pulsarTexto(t, 'Añadir gasto');
      await t.enterText(
        find.widgetWithText(TextField, 'Importe (obligatorio)'),
        '48',
      );
      await pulsarTexto(t, 'Guardar gasto');
    },
    'P3 tras marcar como pagada (E3)': (t) async {
      await abrirViajeEjemplo(t);
      await pulsar(
        t,
        find.bySemanticsLabel('Marcar pagada: Debes 12,50 euros a Ana'),
      );
      await pulsarTexto(t, 'Marcar como pagada (12,50 €)');
    },
    'P4 Nuevo gasto': (t) async {
      await abrirViajeEjemplo(t);
      await pulsarTexto(t, 'Añadir gasto');
    },
    'P4 con error de importe (E5)': (t) async {
      await abrirViajeEjemplo(t);
      await pulsarTexto(t, 'Añadir gasto');
      await t.enterText(
        find.widgetWithText(TextField, 'Importe (obligatorio)'),
        'doce',
      );
      await pulsarTexto(t, 'Guardar gasto');
    },
    'P5 Elegir personas': (t) async {
      await abrirViajeEjemplo(t);
      await pulsarTexto(t, 'Añadir gasto');
      await pulsar(t, find.bySemanticsLabel('Pagó: Lucía (tú)'));
    },
    'P6 Gastos del viaje': (t) async {
      await abrirViajeEjemplo(t);
      await pulsarTexto(t, 'Ver gastos del viaje (3)');
    },
    'P6 confirmar eliminar (E6)': (t) async {
      await abrirViajeEjemplo(t);
      await pulsarTexto(t, 'Ver gastos del viaje (3)');
      await pulsar(t, find.bySemanticsLabel(RegExp('^Eliminar el gasto Cena')));
    },
    'P7 Marcar como pagada': (t) async {
      await abrirViajeEjemplo(t);
      await pulsar(
        t,
        find.bySemanticsLabel('Marcar pagada: Debes 12,50 euros a Ana'),
      );
    },
  };

  for (final p in pantallas.entries) {
    for (final escala in [1.0, 2.0]) {
      testWidgets(
        '${p.key} con letra al ${(escala * 100).round()} % cumple las guías',
        (tester) async {
          final semantica = tester.ensureSemantics();
          await montarApp(tester, escala: escala);
          await p.value(tester);
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          semantica.dispose();
        },
      );
    }
  }

  testWidgets('E1 Sin viajes cumple las guías (100 % y 200 %)', (tester) async {
    final semantica = tester.ensureSemantics();
    for (final escala in [1.0, 2.0]) {
      await montarApp(tester, escala: escala, conEjemplo: false);
      expect(find.text('Todavía no tienes viajes'), findsOneWidget);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    }
    semantica.dispose();
  });
}
