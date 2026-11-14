import 'package:flutter/material.dart';
import 'pantalla_base.dart';

class PantallaGastosViaje extends StatelessWidget {
  const PantallaGastosViaje({super.key});

  @override
  Widget build(BuildContext context) {
    return const PantallaBase(
      titulo: 'Gastos del viaje',
      proposito: 'Lista de gastos registrados en el viaje.',
      acciones: [
        AccionNavegacion('Volver al resumen'),
      ],
    );
  }
}
