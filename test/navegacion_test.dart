import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fair_share/app.dart';
import 'package:fair_share/routes.dart';

/// El boton de volver tiene texto visible (no solo icono), mide al menos
/// 48 px de alto, vuelve a la pantalla anterior y funciona con la letra
/// al 200 %. Cada prueba arranca en P1 y abre la pantalla con push, para
/// que la pila de navegacion sea la misma que al usar la app.
void main() {
  final casos = {
    AppRutas.nuevoViaje: 'Atrás',
    AppRutas.resumenViaje: 'Viajes',
    AppRutas.nuevoGasto: 'Atrás',
    AppRutas.elegirPersonas: 'Atrás',
    AppRutas.gastosViaje: 'Atrás',
    AppRutas.marcarPagada: 'Atrás',
  };

  for (final caso in casos.entries) {
    for (final escala in [1.0, 2.0]) {
      testWidgets('Volver "${caso.value}" en ${caso.key} con texto x$escala',
          (tester) async {
        tester.view.physicalSize = const Size(1080, 2340); // 360x780 dp
        tester.view.devicePixelRatio = 3.0;
        tester.platformDispatcher.textScaleFactorTestValue = escala;
        addTearDown(() {
          tester.view.reset();
          tester.platformDispatcher.clearTextScaleFactorTestValue();
        });

        // Arranca en P1 y abre la pantalla a probar.
        await tester.pumpWidget(const FairShareApp());
        await tester.pumpAndSettle();
        tester.state<NavigatorState>(find.byType(Navigator)).pushNamed(caso.key);
        await tester.pumpAndSettle();

        final boton = find.widgetWithText(TextButton, caso.value);
        expect(boton, findsOneWidget);
        expect(tester.getSize(boton).height, greaterThanOrEqualTo(48));

        // Al pulsarlo se vuelve a P1.
        await tester.tap(boton);
        await tester.pumpAndSettle();
        expect(find.text('Mis viajes'), findsOneWidget);
        expect(find.byType(TextButton), findsNothing);
      });
    }
  }

  testWidgets('P1 (raiz) no tiene boton de volver', (tester) async {
    await tester.pumpWidget(const FairShareApp());
    await tester.pumpAndSettle();
    expect(find.byType(TextButton), findsNothing);
  });
}
