import 'package:flutter/widgets.dart';

import 'screens/p1_mis_viajes.dart';
import 'screens/p2_nuevo_viaje.dart';
import 'screens/p3_resumen_viaje.dart';
import 'screens/p4_nuevo_gasto.dart';
import 'screens/p5_elegir_personas.dart';
import 'screens/p6_gastos_viaje.dart';
import 'screens/p7_marcar_pagada.dart';

/// Rutas de las 7 pantallas definidas en la semana 3.
/// R1 Registrar un gasto: P3 -> P4 (-> P5) -> P3
/// R2 Consultar el balance: P3 (hub)
/// R3 Liquidar una deuda: P3 -> P7 -> P3
class AppRutas {
  AppRutas._();

  static const misViajes = '/'; // P1
  static const nuevoViaje = '/nuevo-viaje'; // P2
  static const resumenViaje = '/viaje'; // P3
  static const nuevoGasto = '/nuevo-gasto'; // P4
  static const elegirPersonas = '/elegir-personas'; // P5
  static const gastosViaje = '/gastos'; // P6
  static const marcarPagada = '/marcar-pagada'; // P7

  static final Map<String, WidgetBuilder> mapa = {
    misViajes: (_) => const PantallaMisViajes(),
    nuevoViaje: (_) => const PantallaNuevoViaje(),
    resumenViaje: (_) => const PantallaResumenViaje(),
    nuevoGasto: (_) => const PantallaNuevoGasto(),
    elegirPersonas: (_) => const PantallaElegirPersonas(),
    gastosViaje: (_) => const PantallaGastosViaje(),
    marcarPagada: (_) => const PantallaMarcarPagada(),
  };
}
