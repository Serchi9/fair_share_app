import 'package:flutter/material.dart';
import 'pantalla_base.dart';

class PantallaElegirPersonas extends StatelessWidget {
  const PantallaElegirPersonas({super.key});

  @override
  Widget build(BuildContext context) {
    return const PantallaBase(
      titulo: 'Elegir personas',
      proposito: 'Seleccionar entre quién se reparte el gasto (con opción A partes iguales).',
      acciones: [
        AccionNavegacion('Listo'),
      ],
    );
  }
}
