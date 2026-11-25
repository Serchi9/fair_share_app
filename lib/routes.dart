import 'package:flutter/material.dart';

import 'datos/balance.dart';
import 'screens/p1_mis_viajes.dart';
import 'screens/p2_nuevo_viaje.dart';
import 'screens/p3_resumen_viaje.dart';
import 'screens/p4_nuevo_gasto.dart';
import 'screens/p5_elegir_personas.dart';
import 'screens/p6_gastos_viaje.dart';
import 'screens/p7_marcar_pagada.dart';

/// Rutas de las 7 pantallas definidas en la semana 3.
/// R1 Registrar un gasto: P1 -> P3 -> P4 (-> P5) -> Guardar -> P3
/// R2 Consultar el balance: P1 -> P3
/// R3 Liquidar una deuda: P3 -> P7 -> Marcar como pagada -> P3 (Deshacer)
class AppRutas {
  AppRutas._();

  static const misViajes = '/'; // P1
  static const nuevoViaje = '/nuevo-viaje'; // P2
  static const resumenViaje = '/viaje'; // P3
  static const nuevoGasto = '/nuevo-gasto'; // P4
  static const elegirPersonas = '/elegir-personas'; // P5
  static const gastosViaje = '/gastos'; // P6
  static const marcarPagada = '/marcar-pagada'; // P7

  static Route<dynamic>? generar(RouteSettings ajustes) {
    final args = ajustes.arguments;
    final Widget? pantalla = switch (ajustes.name) {
      misViajes => const PantallaMisViajes(),
      nuevoViaje => const PantallaNuevoViaje(),
      resumenViaje => PantallaResumenViaje(viajeId: args as String),
      nuevoGasto => PantallaNuevoGasto(args: args as ArgsGasto),
      elegirPersonas => PantallaElegirPersonas(args: args as ArgsPersonas),
      gastosViaje => PantallaGastosViaje(viajeId: args as String),
      marcarPagada => PantallaMarcarPagada(args: args as ArgsMarcar),
      _ => null,
    };
    if (pantalla == null) return null;
    return MaterialPageRoute(settings: ajustes, builder: (_) => pantalla);
  }
}

/// P4: viaje y, si se edita, el gasto (RF-06).
class ArgsGasto {
  const ArgsGasto(this.viajeId, {this.gastoId});
  final String viajeId;
  final String? gastoId;
}

/// P5: selección actual de pagador y reparto, e importe para mostrar
/// «A partes iguales: 12,00 € cada uno».
class ArgsPersonas {
  const ArgsPersonas({
    required this.viajeId,
    required this.pagadorId,
    required this.repartoIds,
    this.importeCentimos,
  });
  final String viajeId;
  final String pagadorId;
  final List<String> repartoIds;
  final int? importeCentimos;
}

/// Resultado de P5.
class SeleccionPersonas {
  const SeleccionPersonas(this.pagadorId, this.repartoIds);
  final String pagadorId;
  final List<String> repartoIds;
}

/// P7: la deuda que se va a marcar como pagada.
class ArgsMarcar {
  const ArgsMarcar(this.viajeId, this.transferencia);
  final String viajeId;
  final Transferencia transferencia;
}
