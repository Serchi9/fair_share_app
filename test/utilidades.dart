import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fair_share/app.dart';
import 'package:fair_share/datos/almacen.dart';

/// Monta la app con un móvil de 360×780 dp y la letra del sistema a
/// [escala] (1.0 = 100 %, 2.0 = 200 %). Si [conEjemplo], crea el viaje de
/// ejemplo «Escapada a Lisboa» (Lucía, tú, debe 12,50 € a Ana).
Future<Almacen> montarApp(
  WidgetTester tester, {
  double escala = 1.0,
  bool conEjemplo = true,
}) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3.0;
  tester.platformDispatcher.textScaleFactorTestValue = escala;
  addTearDown(() {
    tester.view.reset();
    tester.platformDispatcher.clearTextScaleFactorTestValue();
  });

  final almacen = Almacen(PersistenciaMemoria());
  await almacen.cargar();
  if (conEjemplo) almacen.crearViajeEjemplo();
  await tester.pumpWidget(FairShareApp(almacen: almacen));
  await tester.pumpAndSettle();
  return almacen;
}

/// Pulsa un control buscándolo por su texto visible, desplazando la lista
/// si hace falta (con la letra al 200 % puede quedar fuera de la pantalla).
Future<void> pulsar(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

Future<void> pulsarTexto(WidgetTester tester, String texto) =>
    pulsar(tester, find.text(texto).last);

/// Abre el viaje de ejemplo desde P1 (primer paso de R1, R2 y R3).
Future<void> abrirViajeEjemplo(WidgetTester tester) =>
    pulsar(tester, find.text('Escapada a Lisboa'));
