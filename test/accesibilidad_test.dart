import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fair_share/app.dart';
import 'package:fair_share/routes.dart';

/// Pruebas automaticas de las guias de accesibilidad de Flutter, sobre
/// TODAS las pantallas y tambien con texto al 200 %.
/// Evidencia para RNF de objetivos tactiles, etiquetas, contraste y escalado.
/// Ojo: son pruebas automaticas; no sustituyen la revision manual ni TalkBack.
void main() {
  for (final entrada in AppRutas.mapa.keys) {
    for (final escala in [1.0, 2.0]) {
      testWidgets('Ruta $entrada con texto x$escala cumple guias', (tester) async {
        final semantica = tester.ensureSemantics();
        tester.view.physicalSize = const Size(1080, 2340); // 360x780 dp
        tester.view.devicePixelRatio = 3.0;
        tester.platformDispatcher.textScaleFactorTestValue = escala;
        addTearDown(() {
          tester.view.reset();
          tester.platformDispatcher.clearTextScaleFactorTestValue();
        });

        await tester.pumpWidget(FairShareApp(rutaInicial: entrada));
        await tester.pumpAndSettle();

        // Si algo se desborda con texto grande, el test falla solo.
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        semantica.dispose();
      });
    }
  }
}
