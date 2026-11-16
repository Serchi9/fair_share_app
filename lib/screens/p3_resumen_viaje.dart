import 'package:flutter/material.dart';

import '../routes.dart';
import 'pantalla_base.dart';

class PantallaResumenViaje extends StatelessWidget {
  const PantallaResumenViaje({super.key});

  @override
  Widget build(BuildContext context) {
    return const PantallaBase(
      titulo: 'Resumen del viaje',
      textoVolver: 'Viajes',
      proposito: 'Pantalla central. R2: consultar el balance. Desde aquí se registra un gasto (R1) y se marca una deuda como pagada (R3).',
      acciones: [
        AccionNavegacion('Añadir gasto', AppRutas.nuevoGasto),
        AccionNavegacion('Ver gastos del viaje', AppRutas.gastosViaje),
        AccionNavegacion('Marcar deuda como pagada', AppRutas.marcarPagada),
      ],
    );
  }
}
