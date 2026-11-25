import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'utilidades.dart';

/// El botón de volver tiene texto visible (no solo icono), mide al menos
/// 48 px de alto, vuelve a la pantalla anterior y funciona con la letra al
/// 200 %. P1, la pantalla inicial, no tiene botón de volver.
void main() {
  // pantalla -> (cómo llegar, texto del botón, título de la pantalla anterior)
  final casos = <String, (Future<void> Function(WidgetTester), String, String)>{
    'P2': ((t) => pulsarTexto(t, 'Nuevo viaje'), 'Atrás', 'Mis viajes'),
    'P3': (abrirViajeEjemplo, 'Viajes', 'Mis viajes'),
    'P4': (
      (t) async {
        await abrirViajeEjemplo(t);
        await pulsarTexto(t, 'Añadir gasto');
      },
      'Atrás',
      'Escapada a Lisboa',
    ),
    'P5': (
      (t) async {
        await abrirViajeEjemplo(t);
        await pulsarTexto(t, 'Añadir gasto');
        await pulsar(t, find.bySemanticsLabel('Pagó: Lucía (tú)'));
      },
      'Atrás',
      'Nuevo gasto',
    ),
    'P6': (
      (t) async {
        await abrirViajeEjemplo(t);
        await pulsarTexto(t, 'Ver gastos del viaje (3)');
      },
      'Atrás',
      'Escapada a Lisboa',
    ),
    'P7': (
      (t) async {
        await abrirViajeEjemplo(t);
        await pulsar(
          t,
          find.bySemanticsLabel('Marcar pagada: Debes 12,50 euros a Ana'),
        );
      },
      'Atrás',
      'Escapada a Lisboa',
    ),
  };

  for (final caso in casos.entries) {
    for (final escala in [1.0, 2.0]) {
      testWidgets('${caso.key}: «${caso.value.$2}» con letra al '
          '${(escala * 100).round()} % vuelve a «${caso.value.$3}»', (
        tester,
      ) async {
        await montarApp(tester, escala: escala);
        await caso.value.$1(tester);

        final boton = find.widgetWithText(TextButton, caso.value.$2);
        expect(boton, findsOneWidget);
        expect(tester.getSize(boton).height, greaterThanOrEqualTo(48));
        expect(tester.getSize(boton).width, greaterThanOrEqualTo(48));

        await tester.tap(boton);
        await tester.pumpAndSettle();
        expect(find.text(caso.value.$3), findsWidgets);
      });
    }
  }

  testWidgets(
    'Con el teclado abierto, «Guardar gasto» queda por encima de él',
    (tester) async {
      await montarApp(tester);
      await abrirViajeEjemplo(tester);
      await pulsarTexto(tester, 'Añadir gasto');
      // Teclado de 300 dp (900 px físicos) ocupando la parte de abajo.
      tester.view.viewInsets = const FakeViewPadding(bottom: 900);
      await tester.pumpAndSettle();
      final alto =
          tester.view.physicalSize.height / tester.view.devicePixelRatio;
      final boton = tester.getRect(
        find.widgetWithText(FilledButton, 'Guardar gasto'),
      );
      expect(boton.bottom, lessThanOrEqualTo(alto - 300));
      expect(boton.top, greaterThan(0));
    },
  );

  testWidgets('P1 sigue sin «Atrás» tras cambiar datos en otra pantalla', (
    tester,
  ) async {
    await montarApp(tester);
    await abrirViajeEjemplo(tester);
    await pulsarTexto(tester, 'Añadir gasto');
    await tester.enterText(
      find.widgetWithText(TextField, 'Importe (obligatorio)'),
      '10',
    );
    await pulsarTexto(tester, 'Guardar gasto'); // P1 se redibuja debajo
    await pulsarTexto(tester, 'Viajes');
    expect(find.text('Mis viajes'), findsOneWidget);
    expect(find.widgetWithText(TextButton, 'Atrás'), findsNothing);
  });

  testWidgets('P1 (raíz) no tiene botón de volver', (tester) async {
    await montarApp(tester);
    expect(find.widgetWithText(TextButton, 'Atrás'), findsNothing);
    expect(find.widgetWithText(TextButton, 'Viajes'), findsNothing);
  });

  testWidgets('Las acciones principales están en la mitad inferior (RNF-A03)', (
    tester,
  ) async {
    await montarApp(tester);
    final alto = tester.view.physicalSize.height / tester.view.devicePixelRatio;
    double centro(String texto) => tester.getCenter(find.text(texto)).dy / alto;

    expect(centro('Nuevo viaje'), greaterThan(0.5));
    await abrirViajeEjemplo(tester);
    expect(centro('Añadir gasto'), greaterThan(0.5));
    await pulsarTexto(tester, 'Añadir gasto');
    expect(centro('Guardar gasto'), greaterThan(0.5));
  });
}
