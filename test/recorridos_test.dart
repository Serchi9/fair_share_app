import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fair_share/datos/dinero.dart';

import 'utilidades.dart';

/// Los tres recorridos críticos de principio a fin, con la letra al 100 % y
/// al 200 % (RNF-A06), y sus estados de error, éxito, deshacer y borrador.
void main() {
  for (final escala in [1.0, 2.0]) {
    group('Letra al ${(escala * 100).round()} %', () {
      testWidgets('R1 · Registrar un gasto con los valores por defecto '
          '(3 interacciones desde P3)', (tester) async {
        await montarApp(tester, escala: escala);
        await abrirViajeEjemplo(tester);
        expect(find.text('Debes 12,50\u00a0€ a Ana'), findsOneWidget);

        await pulsarTexto(tester, 'Añadir gasto'); // 1
        expect(find.text('Nuevo gasto'), findsOneWidget);
        await tester.enterText(
          find.widgetWithText(TextField, 'Importe'),
          '48',
        ); // 2
        await pulsarTexto(tester, 'Guardar gasto'); // 3

        // Vuelve a P3 con la confirmación en texto (H1) y el balance nuevo.
        expect(find.text('Gasto guardado'), findsOneWidget);
        expect(find.text('Gasto · 48,00\u00a0€ · Pagó Lucía'), findsOneWidget);
        // Pagó Lucía 48 € entre 4: le deben 36 €, menos los 12,50 € que debía.
        expect(find.text('Debes 0,00\u00a0€'), findsNothing);
        expect(find.textContaining('te debe'), findsWidgets);
      });

      testWidgets('R1 · Cambiar quién pagó y entre quién se reparte (P5)', (
        tester,
      ) async {
        await montarApp(tester, escala: escala);
        await abrirViajeEjemplo(tester);
        await pulsarTexto(tester, 'Añadir gasto');
        await tester.enterText(
          find.widgetWithText(TextField, 'Importe'),
          '48,00',
        );
        await tester.enterText(
          find.widgetWithText(TextField, 'Concepto'),
          'Cena',
        );

        await pulsar(tester, find.bySemanticsLabel('Pagó: Lucía (tú)'));
        expect(find.text('Elegir personas'), findsOneWidget);
        expect(
          find.text('A partes iguales: 12,00\u00a0€ cada uno (4 personas)'),
          findsOneWidget,
        );
        await pulsar(tester, find.widgetWithText(RadioListTile<String>, 'Ana'));
        await pulsarTexto(tester, 'Hecho');

        expect(find.text('Ana'), findsOneWidget); // fila «Pagó» actualizada
        await pulsarTexto(tester, 'Guardar gasto');
        expect(find.text('Cena · 48,00\u00a0€ · Pagó Ana'), findsOneWidget);
        // Lucía debía 12,50 € a Ana; ahora 12,00 € más.
        expect(find.text('Debes 24,50\u00a0€ a Ana'), findsOneWidget);
      });

      testWidgets('R1 · Importe no válido: dice qué falla y no borra nada '
          '(RNF-A07)', (tester) async {
        await montarApp(tester, escala: escala);
        await abrirViajeEjemplo(tester);
        await pulsarTexto(tester, 'Añadir gasto');

        // Vacío.
        await pulsarTexto(tester, 'Guardar gasto');
        expect(find.text('No se ha guardado el gasto'), findsOneWidget);
        expect(find.text(mensajeImporteVacio), findsOneWidget);

        // Formato incorrecto: se conservan el importe y el concepto.
        final importe = find.widgetWithText(TextField, 'Importe');
        await tester.enterText(importe, '12,50,3');
        await tester.enterText(
          find.widgetWithText(TextField, 'Concepto'),
          'Taxi',
        );
        await pulsarTexto(tester, 'Guardar gasto');
        expect(find.text(mensajeImporteNoValido), findsOneWidget);
        expect(find.text('Nuevo gasto'), findsOneWidget);
        expect(tester.widget<TextField>(importe).controller!.text, '12,50,3');
        expect(find.text('Taxi'), findsOneWidget);

        // Se corrige y se guarda.
        await tester.enterText(importe, '12.5');
        await pulsarTexto(tester, 'Guardar gasto');
        expect(find.text('Taxi · 12,50\u00a0€ · Pagó Lucía'), findsOneWidget);
      });

      testWidgets('R1 · El gasto a medias se recupera al volver (RF-05)', (
        tester,
      ) async {
        await montarApp(tester, escala: escala);
        await abrirViajeEjemplo(tester);
        await pulsarTexto(tester, 'Añadir gasto');
        await tester.enterText(find.widgetWithText(TextField, 'Importe'), '48');
        await tester.enterText(
          find.widgetWithText(TextField, 'Concepto'),
          'Cena',
        );
        await pulsarTexto(tester, 'Atrás');
        expect(find.text('Gasto guardado'), findsNothing);

        await pulsarTexto(tester, 'Añadir gasto');
        expect(find.text('Gasto a medias recuperado'), findsOneWidget);
        expect(find.text('48'), findsOneWidget);
        expect(find.text('Cena'), findsOneWidget);

        // «Empezar de cero» vacía el formulario y descarta el borrador.
        await pulsarTexto(tester, 'Empezar de cero');
        expect(find.text('Gasto a medias recuperado'), findsNothing);
        expect(find.text('48'), findsNothing);
        await pulsarTexto(tester, 'Atrás');
        await pulsarTexto(tester, 'Añadir gasto');
        expect(find.text('Gasto a medias recuperado'), findsNothing);
      });

      testWidgets('R1 · El aviso «Gasto guardado» se puede cerrar', (
        tester,
      ) async {
        await montarApp(tester, escala: escala);
        await abrirViajeEjemplo(tester);
        await pulsarTexto(tester, 'Añadir gasto');
        await tester.enterText(find.widgetWithText(TextField, 'Importe'), '8');
        await pulsarTexto(tester, 'Guardar gasto');
        expect(find.text('Gasto guardado'), findsOneWidget);
        await pulsar(
          tester,
          find.bySemanticsLabel('Cerrar el aviso «Gasto guardado»'),
        );
        expect(find.text('Gasto guardado'), findsNothing);
      });

      testWidgets('R1 · El aviso «Gasto guardado» no sigue tras ir a P6', (
        tester,
      ) async {
        await montarApp(tester, escala: escala);
        await abrirViajeEjemplo(tester);
        await pulsarTexto(tester, 'Añadir gasto');
        await tester.enterText(find.widgetWithText(TextField, 'Importe'), '8');
        await pulsarTexto(tester, 'Guardar gasto');
        await pulsar(tester, find.textContaining('Ver gastos del viaje'));
        await pulsarTexto(tester, 'Atrás');
        expect(find.text('Gasto guardado'), findsNothing);
      });

      testWidgets('R2 · Consultar el balance en frases, sin cálculos', (
        tester,
      ) async {
        await montarApp(tester, escala: escala);
        expect(
          find.text('Debes 12,50\u00a0€'),
          findsOneWidget,
        ); // tarjeta de P1
        await abrirViajeEjemplo(tester);
        expect(find.text('EN TOTAL'), findsOneWidget);
        expect(find.text('Debes 12,50\u00a0€ a Ana'), findsOneWidget);
        expect(find.text('Nadie te debe dinero.'), findsOneWidget);
        expect(find.text('Luis debe 78,50\u00a0€ a Ana'), findsOneWidget);
        expect(find.text('Marta debe 30,50\u00a0€ a Ana'), findsOneWidget);
      });

      testWidgets('R3 · Marcar como pagada, confirmar y deshacer', (
        tester,
      ) async {
        await montarApp(tester, escala: escala);
        await abrirViajeEjemplo(tester);
        await pulsar(
          tester,
          find.bySemanticsLabel('Marcar pagada: Debes 12,50 euros a Ana'),
        );
        expect(find.text('Marcar como pagada'), findsOneWidget);

        await pulsarTexto(tester, 'Marcar como pagada (12,50\u00a0€)');
        expect(find.text('Marcada como pagada'), findsOneWidget);
        expect(find.text('No debes nada a nadie.'), findsOneWidget);
        expect(find.text('Deshacer'), findsOneWidget);

        await pulsarTexto(tester, 'Deshacer');
        expect(find.text('Se ha deshecho el cambio'), findsOneWidget);
        expect(find.text('Debes 12,50\u00a0€ a Ana'), findsOneWidget);
      });
    });
  }

  for (final escala in [1.0, 2.0]) {
    testWidgets('R3 · Tras bajar hasta la última deuda, el aviso queda a la '
        'vista al volver (letra al ${(escala * 100).round()} %)', (
      tester,
    ) async {
      await montarApp(tester, escala: escala);
      await abrirViajeEjemplo(tester);
      await pulsar(
        tester,
        find.bySemanticsLabel('Marcar pagada: Marta debe 30,50 euros a Ana'),
      );
      await pulsar(tester, find.textContaining('Marcar como pagada ('));
      final aviso = find.text('Marcada como pagada');
      expect(aviso, findsOneWidget);
      final alto =
          tester.view.physicalSize.height / tester.view.devicePixelRatio;
      final r = tester.getRect(aviso);
      expect(r.top, greaterThanOrEqualTo(56), reason: 'debajo de la barra');
      expect(r.bottom, lessThan(alto), reason: 'dentro de la pantalla');
    });
  }

  testWidgets('R3 · «Cancelar» en P7 no cambia nada', (tester) async {
    await montarApp(tester);
    await abrirViajeEjemplo(tester);
    await pulsar(
      tester,
      find.bySemanticsLabel('Marcar pagada: Debes 12,50 euros a Ana'),
    );
    await pulsarTexto(tester, 'Cancelar');
    expect(find.text('Debes 12,50\u00a0€ a Ana'), findsOneWidget);
    expect(find.text('Marcada como pagada'), findsNothing);
  });

  testWidgets('R3 · «Deshacer» se retira a los 5 s sin lector de pantalla', (
    tester,
  ) async {
    await montarApp(tester);
    await abrirViajeEjemplo(tester);
    await pulsar(
      tester,
      find.bySemanticsLabel('Marcar pagada: Debes 12,50 euros a Ana'),
    );
    await pulsarTexto(tester, 'Marcar como pagada (12,50\u00a0€)');
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('Deshacer'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Deshacer'), findsNothing);
    expect(find.text('Marcada como pagada'), findsOneWidget); // el texto sigue
  });

  testWidgets('R3 · Con TalkBack activo, «Deshacer» no caduca (WCAG 2.2.1)', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(accessibleNavigation: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await montarApp(tester);
    await abrirViajeEjemplo(tester);
    await pulsar(
      tester,
      find.bySemanticsLabel('Marcar pagada: Debes 12,50 euros a Ana'),
    );
    await pulsarTexto(tester, 'Marcar como pagada (12,50\u00a0€)');
    await tester.pump(const Duration(seconds: 30));
    expect(find.text('Deshacer'), findsOneWidget);
  });

  testWidgets('P6 · Eliminar pide confirmación y explica la consecuencia', (
    tester,
  ) async {
    await montarApp(tester);
    await abrirViajeEjemplo(tester);
    await pulsarTexto(tester, 'Ver gastos del viaje (3)');
    await pulsar(
      tester,
      find.bySemanticsLabel('Eliminar el gasto Cena en el puerto, 48,00 euros'),
    );
    expect(find.text('¿Eliminar este gasto?'), findsOneWidget);
    expect(
      find.text(
        'Se eliminará «Cena en el puerto» (48,00\u00a0€) y se recalcularán '
        'los saldos del viaje.',
      ),
      findsOneWidget,
    );

    await pulsarTexto(tester, 'Cancelar');
    expect(find.text('Cena en el puerto'), findsOneWidget);

    await pulsar(
      tester,
      find.bySemanticsLabel('Eliminar el gasto Cena en el puerto, 48,00 euros'),
    );
    await pulsar(tester, find.widgetWithText(OutlinedButton, 'Eliminar').last);
    expect(find.text('Gasto eliminado'), findsOneWidget);
    expect(find.text('Cena en el puerto'), findsNothing);
  });

  testWidgets('P6 · Editar un gasto (RF-06)', (tester) async {
    await montarApp(tester);
    await abrirViajeEjemplo(tester);
    await pulsarTexto(tester, 'Ver gastos del viaje (3)');
    await pulsar(
      tester,
      find.bySemanticsLabel('Editar el gasto Cena en el puerto, 48,00 euros'),
    );
    expect(find.text('Editar gasto'), findsOneWidget);
    expect(find.text('48,00'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, 'Importe'), '50');
    await pulsarTexto(tester, 'Guardar cambios');
    expect(find.text('Cambios guardados'), findsOneWidget);
    expect(find.text('50,00\u00a0€'), findsOneWidget);
  });

  testWidgets('P5 · Sin nadie en el reparto, «Hecho» se deshabilita y se '
      'explica por qué', (tester) async {
    await montarApp(tester);
    await abrirViajeEjemplo(tester);
    await pulsarTexto(tester, 'Añadir gasto');
    await pulsar(tester, find.bySemanticsLabel('Pagó: Lucía (tú)'));
    for (final nombre in ['Lucía (tú)', 'Ana', 'Luis', 'Marta']) {
      await pulsar(tester, find.widgetWithText(CheckboxListTile, nombre));
    }
    expect(
      find.text('Elige al menos una persona para repartir el gasto.'),
      findsOneWidget,
    );
    final hecho = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Hecho'),
    );
    expect(hecho.onPressed, isNull);
  });

  testWidgets('Soporte · Crear un viaje: errores claros y luego P3 vacío', (
    tester,
  ) async {
    await montarApp(tester, conEjemplo: false);
    expect(find.text('Todavía no tienes viajes'), findsOneWidget);
    await pulsarTexto(tester, 'Nuevo viaje');
    await pulsarTexto(tester, 'Crear viaje');
    expect(find.text('No se ha creado el viaje'), findsOneWidget);
    expect(
      find.text('Escribe el nombre del viaje, por ejemplo Escapada a Lisboa.'),
      findsOneWidget,
    );
    expect(
      find.text('Añade al menos a otra persona del grupo.'),
      findsOneWidget,
    );

    await tester.enterText(
      find.widgetWithText(TextField, 'Nombre del viaje'),
      'Oporto',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Tu nombre'),
      'Irene',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Otra persona'),
      'Pablo',
    );
    await pulsarTexto(tester, 'Añadir persona');
    await tester.enterText(
      find.widgetWithText(TextField, 'Otra persona'),
      'pablo',
    );
    await pulsarTexto(tester, 'Añadir persona');
    expect(
      find.textContaining('Ya hay una persona llamada pablo'),
      findsOneWidget,
    );

    // Corregir un nombre (RF-01).
    await pulsar(tester, find.bySemanticsLabel('Cambiar el nombre de Pablo'));
    await tester.enterText(
      find.widgetWithText(TextField, 'Nombre'),
      'Pablo R.',
    );
    await pulsarTexto(tester, 'Guardar');
    expect(find.text('Pablo R.'), findsOneWidget);

    await pulsarTexto(tester, 'Crear viaje');
    expect(find.text('Oporto'), findsOneWidget);
    expect(find.text('Estás al día'), findsOneWidget);
    expect(
      find.text('Todavía no hay gastos. Añade el primero con «Añadir gasto».'),
      findsOneWidget,
    );
  });
}
