import 'package:flutter/material.dart';

import '../routes.dart';
import 'pantalla_base.dart';

class PantallaNuevoGasto extends StatelessWidget {
  const PantallaNuevoGasto({super.key});

  @override
  Widget build(BuildContext context) {
    return const PantallaBase(
      titulo: 'Nuevo gasto',
      proposito: 'R1: registrar un gasto (importe, quién pagó, entre quién se reparte).',
      acciones: [
        AccionNavegacion('Elegir personas', AppRutas.elegirPersonas),
      ],
    );
  }
}
