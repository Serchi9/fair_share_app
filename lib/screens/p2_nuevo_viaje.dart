import 'package:flutter/material.dart';

import '../routes.dart';
import 'pantalla_base.dart';

class PantallaNuevoViaje extends StatelessWidget {
  const PantallaNuevoViaje({super.key});

  @override
  Widget build(BuildContext context) {
    return const PantallaBase(
      titulo: 'Nuevo viaje',
      proposito: 'Crear un viaje y añadir participantes (tarea de soporte).',
      acciones: [
        AccionNavegacion('Crear viaje', AppRutas.resumenViaje),
      ],
    );
  }
}
