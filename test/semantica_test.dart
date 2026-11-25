import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fair_share/datos/dinero.dart';

import 'utilidades.dart';

/// Semántica que recibe TalkBack: nombre, rol, estado, valor, agrupación y
/// orden de lectura (RNF-A04, RNF-A05, RNF-A08).
void main() {
  /// Etiquetas en el orden en que TalkBack las recorre al deslizar.
  List<String> ordenDeLectura(WidgetTester tester) => [
    for (final n in tester.semantics.simulatedAccessibilityTraversal())
      if (n.label.isNotEmpty) n.label,
  ];

  testWidgets(
    'P3: el orden de lectura coincide con el orden visual (RNF-A05)',
    (tester) async {
      final s = tester.ensureSemantics();
      await montarApp(tester);
      await abrirViajeEjemplo(tester);

      final orden = ordenDeLectura(tester);
      // ignore: avoid_print
      print('Orden de lectura P3:\n- ${orden.join('\n- ')}');
      expect(orden, [
        'Viajes',
        'Escapada a Lisboa',
        '4 personas: Lucía (tú), Ana, Luis y Marta',
        'EN TOTAL',
        'En total debes 12,50 euros',
        'En total te deben 0,00 euros',
        'Qué tienes que pagar',
        'Debes 12,50 euros a Ana',
        'Marcar pagada: Debes 12,50 euros a Ana',
        'Qué te tienen que pagar',
        'Nadie te debe dinero.',
        'Otras deudas del grupo',
        'Luis debe 78,50 euros a Ana',
        'Marcar pagada: Luis debe 78,50 euros a Ana',
        'Marta debe 30,50 euros a Ana',
        'Marcar pagada: Marta debe 30,50 euros a Ana',
        'Ver gastos del viaje (3)',
        'Añadir gasto',
      ]);
      s.dispose();
    },
  );

  testWidgets('P4: orden de lectura del formulario', (tester) async {
    final s = tester.ensureSemantics();
    await montarApp(tester);
    await abrirViajeEjemplo(tester);
    await pulsarTexto(tester, 'Añadir gasto');
    final orden = ordenDeLectura(tester);
    // ignore: avoid_print
    print('Orden de lectura P4:\n- ${orden.join('\n- ')}');
    final esperado = [
      'Atrás',
      'Nuevo gasto',
      'Escapada a Lisboa',
      'Importe (obligatorio)',
      'Concepto (opcional)',
      'Pagó: Lucía (tú)',
      'Se reparte entre: Todos (4 personas)',
      'Escribe el importe para ver cuánto paga cada persona.',
      'Guardar gasto',
    ];
    // Cada elemento aparece y en este orden (los campos añaden su ayuda).
    var i = 0;
    for (final etiqueta in orden) {
      if (i < esperado.length && etiqueta.startsWith(esperado[i])) i++;
    }
    expect(i, esperado.length, reason: 'Orden leído: $orden');
    s.dispose();
  });

  testWidgets('Agrupación: la tarjeta de viaje es un solo botón con frase '
      'completa', (tester) async {
    final s = tester.ensureSemantics();
    await montarApp(tester);
    expect(
      tester.getSemantics(find.bySemanticsLabel(RegExp('^Escapada a Lisboa'))),
      isSemantics(
        label: 'Escapada a Lisboa. 4 personas. Debes 12,50 euros',
        isButton: true,
        hasTapAction: true,
      ),
    );
    s.dispose();
  });

  testWidgets('Botones con nombre completo: «Marcar pagada» dice qué deuda', (
    tester,
  ) async {
    final s = tester.ensureSemantics();
    await montarApp(tester);
    await abrirViajeEjemplo(tester);
    expect(
      tester.getSemantics(
        find.bySemanticsLabel('Marcar pagada: Debes 12,50 euros a Ana'),
      ),
      isSemantics(isButton: true, hasTapAction: true, isEnabled: true),
    );
    s.dispose();
  });

  testWidgets('Fila de opción: botón con pista de qué hace', (tester) async {
    final s = tester.ensureSemantics();
    await montarApp(tester);
    await abrirViajeEjemplo(tester);
    await pulsarTexto(tester, 'Añadir gasto');
    final nodo = tester.getSemantics(find.bySemanticsLabel('Pagó: Lucía (tú)'));
    // TalkBack: «Pagó: Lucía (tú), botón. Toca dos veces para cambiar quién pagó».
    expect(
      nodo,
      isSemantics(
        isButton: true,
        hasTapAction: true,
        onTapHint: 'cambiar quién pagó',
      ),
    );
    s.dispose();
  });

  testWidgets('Widget estándar: P5 expone rol, grupo y estado sin Semantics', (
    tester,
  ) async {
    final s = tester.ensureSemantics();
    await montarApp(tester);
    await abrirViajeEjemplo(tester);
    await pulsarTexto(tester, 'Añadir gasto');
    await pulsar(tester, find.bySemanticsLabel('Pagó: Lucía (tú)'));

    expect(
      tester.getSemantics(
        find.widgetWithText(RadioListTile<String>, 'Lucía (tú)'),
      ),
      isSemantics(
        label: 'Lucía (tú)',
        isInMutuallyExclusiveGroup: true,
        hasCheckedState: true,
        isChecked: true,
      ),
    );
    expect(
      tester.getSemantics(find.widgetWithText(RadioListTile<String>, 'Ana')),
      isSemantics(isInMutuallyExclusiveGroup: true, isChecked: false),
    );
    expect(
      tester.getSemantics(find.widgetWithText(CheckboxListTile, 'Ana')),
      isSemantics(hasCheckedState: true, isChecked: true),
    );
    s.dispose();
  });

  testWidgets('Deshabilitado: «Hecho» se anuncia como no disponible', (
    tester,
  ) async {
    final s = tester.ensureSemantics();
    await montarApp(tester);
    await abrirViajeEjemplo(tester);
    await pulsarTexto(tester, 'Añadir gasto');
    await pulsar(tester, find.bySemanticsLabel('Pagó: Lucía (tú)'));
    for (final nombre in ['Lucía (tú)', 'Ana', 'Luis', 'Marta']) {
      await pulsar(tester, find.widgetWithText(CheckboxListTile, nombre));
    }
    expect(
      tester.getSemantics(find.widgetWithText(FilledButton, 'Hecho')),
      isSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
    );
    s.dispose();
  });

  testWidgets('Éxito: «Gasto guardado» es un mensaje de estado (liveRegion)', (
    tester,
  ) async {
    final s = tester.ensureSemantics();
    await montarApp(tester);
    await abrirViajeEjemplo(tester);
    await pulsarTexto(tester, 'Añadir gasto');
    await tester.enterText(
      find.widgetWithText(TextField, 'Importe (obligatorio)'),
      '48',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Concepto (opcional)'),
      'Cena',
    );
    await pulsarTexto(tester, 'Guardar gasto');
    expect(
      tester.getSemantics(find.bySemanticsLabel(RegExp('^Gasto guardado'))),
      isSemantics(
        label: 'Gasto guardado. Cena, 48,00 euros, pagó Lucía',
        isLiveRegion: true,
      ),
    );
    s.dispose();
  });

  testWidgets(
    'Error: el aviso es liveRegion y el mensaje del campo se expone',
    (tester) async {
      final s = tester.ensureSemantics();
      await montarApp(tester);
      await abrirViajeEjemplo(tester);
      await pulsarTexto(tester, 'Añadir gasto');
      await pulsarTexto(tester, 'Guardar gasto');
      expect(
        tester.getSemantics(
          find.bySemanticsLabel(RegExp('^No se ha guardado')),
        ),
        isSemantics(isLiveRegion: true),
      );
      final etiquetas = [
        for (final n in tester.semantics.simulatedAccessibilityTraversal())
          '${n.label} ${n.value} ${n.hint}',
      ].join(' | ');
      expect(etiquetas, contains(mensajeImporteVacio));
      s.dispose();
    },
  );

  testWidgets('Deshacer tiene nombre propio y es un botón aparte del aviso', (
    tester,
  ) async {
    final s = tester.ensureSemantics();
    await montarApp(tester);
    await abrirViajeEjemplo(tester);
    await pulsar(
      tester,
      find.bySemanticsLabel('Marcar pagada: Debes 12,50 euros a Ana'),
    );
    await pulsarTexto(tester, 'Marcar como pagada (12,50 €)');
    expect(
      tester.getSemantics(
        find.bySemanticsLabel(RegExp('^Marcada como pagada')),
      ),
      isSemantics(
        label: 'Marcada como pagada. Debes 12,50 euros a Ana',
        isLiveRegion: true,
      ),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel(RegExp('^Deshacer'))),
      isSemantics(
        label:
            'Deshacer: la deuda «Debes 12,50 euros a Ana» vuelve a estar pendiente',
        isButton: true,
      ),
    );
    s.dispose();
  });

  testWidgets('Los iconos decorativos no se leen (H8)', (tester) async {
    final s = tester.ensureSemantics();
    await montarApp(tester);
    await abrirViajeEjemplo(tester);
    final orden = ordenDeLectura(tester);
    for (final e in orden) {
      expect(
        e,
        isNot(matches(RegExp(r'arrow|flecha|icon', caseSensitive: false))),
      );
    }
    // La función del icono la dice el texto («Debes», «te debe»).
    expect(find.byIcon(Icons.arrow_upward), findsWidgets);
    s.dispose();
  });

  testWidgets('El título de cada pantalla es un encabezado', (tester) async {
    final s = tester.ensureSemantics();
    await montarApp(tester);
    await abrirViajeEjemplo(tester);
    expect(
      tester.getSemantics(find.text('Escapada a Lisboa')),
      isSemantics(isHeader: true, namesRoute: true),
    );
    expect(
      tester.getSemantics(find.text('Qué tienes que pagar')),
      isSemantics(isHeader: true),
    );
    s.dispose();
  });

  testWidgets(
    'P4: la ayuda del importe dice «en euros» y se lee tras el campo',
    (tester) async {
      final s = tester.ensureSemantics();
      await montarApp(tester);
      await abrirViajeEjemplo(tester);
      await pulsarTexto(tester, 'Añadir gasto');
      // Con el campo enfocado y escrito, como en el emulador.
      await tester.enterText(
        find.widgetWithText(TextField, 'Importe (obligatorio)'),
        '48',
      );
      await tester.pump();
      final etiquetas = [
        for (final n in tester.semantics.simulatedAccessibilityTraversal())
          n.label.trim(),
      ];
      // La ayuda «En euros…» se lee justo después del campo.
      final i = etiquetas.indexWhere(
        (e) => e.startsWith('Importe (obligatorio)'),
      );
      expect(etiquetas[i + 1], startsWith('En euros'));
      s.dispose();
    },
  );

  // En Android, Flutter 3.50 solo marca un nodo como encabezado si tiene
  // headingLevel > 0. Sin nivel, TalkBack solo encontraba 1 de los 5
  // encabezados de P3 al navegar por encabezados (prueba con TalkBack).
  testWidgets(
    'Todos los encabezados de P3 tienen nivel (TalkBack en Android)',
    (tester) async {
      final s = tester.ensureSemantics();
      await montarApp(tester);
      await abrirViajeEjemplo(tester);
      final niveles = {
        'Escapada a Lisboa': 1,
        'EN TOTAL': 3,
        'Qué tienes que pagar': 2,
        'Qué te tienen que pagar': 2,
        'Otras deudas del grupo': 2,
      };
      niveles.forEach((texto, nivel) {
        final datos = tester.getSemantics(find.text(texto)).getSemanticsData();
        expect(datos.headingLevel, nivel, reason: texto);
      });
      s.dispose();
    },
  );
}
