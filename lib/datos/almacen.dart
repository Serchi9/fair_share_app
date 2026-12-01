import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'balance.dart';
import 'modelo.dart';

/// Dónde se guardan los datos. En la app, en el propio móvil
/// (SharedPreferences, sin Internet: RNF-F01, RNF-S01); en los tests, en
/// memoria.
abstract class Persistencia {
  Future<String?> leer();
  Future<void> escribir(String datos);
}

class PersistenciaLocal implements Persistencia {
  static const _clave = 'fair_share.viajes.v1';

  @override
  Future<String?> leer() async =>
      (await SharedPreferences.getInstance()).getString(_clave);

  @override
  Future<void> escribir(String datos) async =>
      (await SharedPreferences.getInstance()).setString(_clave, datos);
}

class PersistenciaMemoria implements Persistencia {
  PersistenciaMemoria([this.datos]);
  String? datos;

  @override
  Future<String?> leer() async => datos;

  @override
  Future<void> escribir(String datos) async => this.datos = datos;
}

/// Estado de la app. Sin paquetes de gestión de estado: un ChangeNotifier
/// basta para los tres recorridos (el enunciado no valora «más arquitectura»).
class Almacen extends ChangeNotifier {
  Almacen(this._persistencia);

  final Persistencia _persistencia;
  List<Viaje> _viajes = [];
  bool _cargando = true;
  int _contador = 0;

  bool get cargando => _cargando;
  List<Viaje> get viajes => List.unmodifiable(_viajes);

  Viaje? viaje(String id) {
    for (final v in _viajes) {
      if (v.id == id) return v;
    }
    return null;
  }

  Future<void> cargar() async {
    final datos = await _persistencia.leer();
    if (datos != null) {
      final lista = jsonDecode(datos) as List;
      _viajes = [
        for (final v in lista) Viaje.desdeJson(v as Map<String, dynamic>),
      ];
    }
    _cargando = false;
    notifyListeners();
  }

  String _nuevoId(String prefijo) =>
      '$prefijo-${DateTime.now().microsecondsSinceEpoch}-${_contador++}';

  Future<void> _guardar() =>
      _persistencia.escribir(jsonEncode([for (final v in _viajes) v.aJson()]));

  void _reemplazar(Viaje nuevo) {
    _viajes = [for (final v in _viajes) v.id == nuevo.id ? nuevo : v];
    notifyListeners();
    _guardar();
  }

  /// RF-01: crea un viaje. La primera persona es quien usa la app.
  String crearViaje({
    required String nombre,
    required String tuNombre,
    required List<String> otros,
  }) {
    final yo = Persona(id: _nuevoId('p'), nombre: tuNombre.trim());
    final viaje = Viaje(
      id: _nuevoId('v'),
      nombre: nombre.trim(),
      yoId: yo.id,
      personas: [
        yo,
        for (final o in otros) Persona(id: _nuevoId('p'), nombre: o.trim()),
      ],
    );
    _viajes = [..._viajes, viaje];
    notifyListeners();
    _guardar();
    return viaje.id;
  }

  /// Viaje de ejemplo para probar los recorridos sin teclear datos. Es el de
  /// los prototipos: Lucía (tú) debe 12,50 € a Ana.
  String crearViajeEjemplo() {
    final ids = [for (var i = 0; i < 4; i++) _nuevoId('p')];
    final nombres = ['Lucía', 'Ana', 'Luis', 'Marta'];
    final personas = [
      for (var i = 0; i < 4; i++) Persona(id: ids[i], nombre: nombres[i]),
    ];
    final ahora = DateTime.now();
    Gasto gasto(String concepto, int importe, int pagador) => Gasto(
      id: _nuevoId('g'),
      importeCentimos: importe,
      concepto: concepto,
      pagadorId: ids[pagador],
      repartoIds: ids,
      fecha: ahora,
    );
    final viaje = Viaje(
      id: _nuevoId('v'),
      nombre: 'Escapada a Lisboa',
      yoId: ids[0],
      personas: personas,
      gastos: [
        gasto('Alojamiento', 20000, 1),
        gasto('Gasolina', 6600, 0),
        gasto('Cena en el puerto', 4800, 3),
      ],
    );
    _viajes = [..._viajes, viaje];
    notifyListeners();
    _guardar();
    return viaje.id;
  }

  /// RF-05: el gasto a medias se guarda solo.
  void guardarBorrador(String viajeId, BorradorGasto borrador) {
    final v = viaje(viajeId);
    if (v == null) return;
    _reemplazar(
      borrador.estaVacio
          ? v.copiar(quitarBorrador: true)
          : v.copiar(borrador: borrador),
    );
  }

  /// RF-02 / RF-06: añade un gasto nuevo o sustituye uno existente.
  Gasto guardarGasto(
    String viajeId, {
    String? gastoId,
    required int importeCentimos,
    required String concepto,
    required String pagadorId,
    required List<String> repartoIds,
  }) {
    final v = viaje(viajeId)!;
    final gasto = Gasto(
      id: gastoId ?? _nuevoId('g'),
      importeCentimos: importeCentimos,
      concepto: concepto.trim().isEmpty ? 'Gasto' : concepto.trim(),
      pagadorId: pagadorId,
      repartoIds: enOrden(v, repartoIds),
      fecha: DateTime.now(),
    );
    final existe = v.gastos.any((g) => g.id == gasto.id);
    _reemplazar(
      v.copiar(
        gastos: existe
            ? [for (final g in v.gastos) g.id == gasto.id ? gasto : g]
            : [...v.gastos, gasto],
        // Al guardar un gasto nuevo se descarta su borrador.
        quitarBorrador: !existe,
      ),
    );
    return gasto;
  }

  /// RF-06: elimina un gasto (la pantalla pide confirmación antes).
  void eliminarGasto(String viajeId, String gastoId) {
    final v = viaje(viajeId)!;
    _reemplazar(
      v.copiar(
        gastos: [
          for (final g in v.gastos)
            if (g.id != gastoId) g,
        ],
      ),
    );
  }

  /// RF-09: marca una deuda como pagada. Devuelve la liquidación para poder
  /// deshacerla (RF-10).
  Liquidacion marcarPagada(String viajeId, Transferencia t) {
    final v = viaje(viajeId)!;
    final l = Liquidacion(
      id: _nuevoId('l'),
      deudorId: t.deudorId,
      acreedorId: t.acreedorId,
      importeCentimos: t.importe,
      fecha: DateTime.now(),
    );
    _reemplazar(v.copiar(liquidaciones: [...v.liquidaciones, l]));
    return l;
  }

  /// RF-10: deshacer devuelve el balance exactamente al estado anterior.
  void deshacerLiquidacion(String viajeId, String liquidacionId) {
    final v = viaje(viajeId)!;
    _reemplazar(
      v.copiar(
        liquidaciones: [
          for (final l in v.liquidaciones)
            if (l.id != liquidacionId) l,
        ],
      ),
    );
  }
}

/// Da acceso al [Almacen] a todas las pantallas y las redibuja al cambiar.
class AlmacenScope extends InheritedNotifier<Almacen> {
  const AlmacenScope({
    super.key,
    required Almacen almacen,
    required super.child,
  }) : super(notifier: almacen);

  static Almacen of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AlmacenScope>()!.notifier!;
}
