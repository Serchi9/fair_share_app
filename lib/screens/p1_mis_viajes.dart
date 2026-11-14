import 'package:flutter/material.dart';

import '../routes.dart';
import 'pantalla_base.dart';

class PantallaMisViajes extends StatelessWidget {
  const PantallaMisViajes({super.key});

  @override
  Widget build(BuildContext context) {
    return const PantallaBase(
      titulo: 'Mis viajes',
      proposito: 'Lista de viajes. Punto de entrada de la app.',
      acciones: [
        AccionNavegacion('Crear viaje nuevo', AppRutas.nuevoViaje),
        AccionNavegacion('Abrir viaje de ejemplo', AppRutas.resumenViaje),
      ],
    );
  }
}
