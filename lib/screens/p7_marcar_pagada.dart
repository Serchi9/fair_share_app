import 'package:flutter/material.dart';
import 'pantalla_base.dart';

class PantallaMarcarPagada extends StatelessWidget {
  const PantallaMarcarPagada({super.key});

  @override
  Widget build(BuildContext context) {
    return const PantallaBase(
      titulo: 'Marcar como pagada',
      proposito: 'R3: marcar una deuda como pagada (con opción de deshacer).',
      acciones: [
        AccionNavegacion('Volver al resumen'),
      ],
    );
  }
}
