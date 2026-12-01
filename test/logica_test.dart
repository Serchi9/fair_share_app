import 'package:flutter_test/flutter_test.dart';
import 'package:fair_share/datos/almacen.dart';
import 'package:fair_share/datos/balance.dart';
import 'package:fair_share/datos/dinero.dart';
import 'package:fair_share/datos/modelo.dart';

/// Pruebas de la lógica: lectura del importe (RF-04, RNF-A07), reparto en
/// céntimos y balance exacto (RNF-F02), y deshacer (RF-10).
void main() {
  group('Lectura del importe (RNF-A07)', () {
    final validos = {
      '12.50': 1250,
      '12,50': 1250,
      '12,5': 1250,
      '12': 1200,
      ' 48 € ': 4800,
      '0,01': 1,
      '100000': 10000000,
    };
    validos.forEach((texto, centimos) {
      test('«$texto» se lee como $centimos céntimos', () {
        final l = leerImporte(texto);
        expect(l.esValido, isTrue);
        expect(l.centimos, centimos);
      });
    });

    final invalidos = {
      '': mensajeImporteVacio,
      '   ': mensajeImporteVacio,
      'doce': mensajeImporteNoValido,
      '12,50,3': mensajeImporteNoValido,
      '1.250,50': mensajeImporteNoValido,
      '-5': mensajeImporteNoValido,
      '12,505': mensajeImporteDecimales,
      '0': mensajeImporteCero,
      '0,00': mensajeImporteCero,
      '100000,01': mensajeImporteMaximo,
    };
    invalidos.forEach((texto, mensaje) {
      test('«$texto» da un mensaje que explica el error', () {
        final l = leerImporte(texto);
        expect(l.esValido, isFalse);
        expect(l.error, mensaje);
      });
    });

    test('los mensajes dicen el formato esperado con un ejemplo', () {
      expect(mensajeImporteVacio, contains('12,50'));
      expect(mensajeImporteNoValido, contains('12,50'));
    });
  });

  group('Formato de importes', () {
    test('visible con € y hablado con «euros»', () {
      expect(formatoEuros(1250), '12,50\u00a0€');
      expect(formatoEuros(123450), '1.234,50\u00a0€');
      expect(formatoEurosHablado(1250), '12,50 euros');
      expect(formatoCampo(123450), '1234,50');
    });
  });

  group('Reparto y balance exactos (RNF-F02)', () {
    Viaje viaje(
      int n,
      List<(int importe, int pagador, List<int> reparto)> gastos,
    ) {
      final ids = [for (var i = 0; i < n; i++) 'p$i'];
      return Viaje(
        id: 'v',
        nombre: 'Prueba',
        yoId: 'p0',
        personas: [for (final id in ids) Persona(id: id, nombre: id)],
        gastos: [
          for (var i = 0; i < gastos.length; i++)
            Gasto(
              id: 'g$i',
              importeCentimos: gastos[i].$1,
              concepto: 'g$i',
              pagadorId: ids[gastos[i].$2],
              repartoIds: [for (final r in gastos[i].$3) ids[r]],
              fecha: DateTime(2026),
            ),
        ],
      );
    }

    // 10 casos: los saldos suman 0 y las transferencias dejan a todos a 0.
    final casos = {
      '1. 3 personas, 10,00 € (sobra 1 céntimo)': viaje(3, [
        (1000, 0, [0, 1, 2]),
      ]),
      '2. 3 personas, 0,01 €': viaje(3, [
        (1, 1, [0, 1, 2]),
      ]),
      '3. 4 personas, ejemplo Lisboa': viaje(4, [
        (20000, 1, [0, 1, 2, 3]),
        (6600, 0, [0, 1, 2, 3]),
        (4800, 3, [0, 1, 2, 3]),
      ]),
      '4. 8 personas, 100 gastos': viaje(8, [
        for (var i = 0; i < 100; i++)
          (137 * i + 99, i % 8, [for (var j = 0; j <= i % 8; j++) j]),
      ]),
      '5. reparto parcial': viaje(5, [
        (3333, 2, [0, 4]),
      ]),
      '6. paga quien no participa': viaje(3, [
        (900, 0, [1, 2]),
      ]),
      '7. un solo participante': viaje(2, [
        (777, 0, [1]),
      ]),
      '8. gastos cruzados': viaje(3, [
        (1000, 0, [0, 1]),
        (1000, 1, [1, 2]),
        (1000, 2, [2, 0]),
      ]),
      '9. importes grandes': viaje(6, [
        (9999999, 5, [0, 1, 2, 3, 4, 5]),
      ]),
      '10. todo pagado por igual': viaje(2, [
        (500, 0, [0, 1]),
        (500, 1, [0, 1]),
      ]),
    };

    casos.forEach((nombre, v) {
      test(nombre, () {
        final s = saldos(v);
        expect(
          s.values.fold(0, (a, b) => a + b),
          0,
          reason: 'los saldos suman 0',
        );
        // Cada gasto se reparte sin perder céntimos.
        for (final g in v.gastos) {
          final partes = repartir(g.importeCentimos, g.repartoIds);
          expect(partes.values.fold(0, (a, b) => a + b), g.importeCentimos);
          final valores = partes.values.toList();
          expect(
            valores.reduce((a, b) => a > b ? a : b) -
                valores.reduce((a, b) => a < b ? a : b),
            lessThanOrEqualTo(1),
          );
        }
        // Aplicar las transferencias deja a todos a 0.
        final ts = transferencias(v);
        final resto = Map.of(s);
        for (final t in ts) {
          resto[t.deudorId] = resto[t.deudorId]! + t.importe;
          resto[t.acreedorId] = resto[t.acreedorId]! - t.importe;
        }
        expect(resto.values.every((x) => x == 0), isTrue);
        expect(ts.length, lessThanOrEqualTo(v.personas.length - 1));
        expect(ts.every((t) => t.importe > 0), isTrue);
      });
    });

    test('ejemplo Lisboa: Lucía debe 12,50 € a Ana', () {
      final v = casos['3. 4 personas, ejemplo Lisboa']!;
      final r = ResumenBalance(v);
      expect(r.loQueDebo, [const Transferencia('p0', 'p1', 1250)]);
      expect(r.totalDebo, 1250);
      expect(r.totalMeDeben, 0);
      expect(r.delResto.length, 2);
    });
  });

  group('Almacén', () {
    test(
      'marcar pagada y deshacer devuelve el mismo balance (RF-10)',
      () async {
        final a = Almacen(PersistenciaMemoria());
        await a.cargar();
        final id = a.crearViajeEjemplo();
        final antes = saldos(a.viaje(id)!);
        final deuda = ResumenBalance(a.viaje(id)!).loQueDebo.single;
        final l = a.marcarPagada(id, deuda);
        expect(ResumenBalance(a.viaje(id)!).loQueDebo, isEmpty);
        a.deshacerLiquidacion(id, l.id);
        expect(saldos(a.viaje(id)!), antes);
      },
    );

    test('los datos persisten al volver a abrir la app (RNF-F01)', () async {
      final disco = PersistenciaMemoria();
      final a = Almacen(disco);
      await a.cargar();
      final id = a.crearViajeEjemplo();
      a.guardarBorrador(
        id,
        const BorradorGasto(importeTexto: '48', concepto: 'Cena'),
      );
      await Future<void>.delayed(Duration.zero);

      final b = Almacen(disco);
      await b.cargar();
      expect(b.viajes.single.nombre, 'Escapada a Lisboa');
      expect(b.viajes.single.gastos.length, 3);
      expect(b.viajes.single.borrador!.importeTexto, '48');
    });

    test('al guardar un gasto nuevo se descarta el borrador (RF-05)', () async {
      final a = Almacen(PersistenciaMemoria());
      await a.cargar();
      final id = a.crearViajeEjemplo();
      a.guardarBorrador(id, const BorradorGasto(importeTexto: '48'));
      final v = a.viaje(id)!;
      a.guardarGasto(
        id,
        importeCentimos: 4800,
        concepto: '',
        pagadorId: v.yoId,
        repartoIds: [for (final p in v.personas) p.id],
      );
      expect(a.viaje(id)!.borrador, isNull);
      expect(a.viaje(id)!.gastos.last.concepto, 'Gasto');
    });
  });
}
