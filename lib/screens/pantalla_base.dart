import 'package:flutter/material.dart';

/// Una accion de navegacion de la maqueta. Si [ruta] es null, vuelve atras.
class AccionNavegacion {
  const AccionNavegacion(this.texto, [this.ruta]);
  final String texto;
  final String? ruta;
}

/// Esqueleto comun de las pantallas (semana 4). En la semana 5 cada
/// pantalla sustituye este contenido por el real, conservando:
/// - AppBar con titulo y boton de volver estandar (cuando no es la raiz).
/// - ListView (permite texto al 200 % sin desbordar).
/// - Botones con texto visible y minimo 48x48.
class PantallaBase extends StatelessWidget {
  const PantallaBase({
    super.key,
    required this.titulo,
    required this.proposito,
    this.acciones = const [],
  });

  final String titulo;
  final String proposito;
  final List<AccionNavegacion> acciones;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(titulo)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(proposito, style: textos.bodyLarge),
            const SizedBox(height: 8),
            Text('Pantalla pendiente de implementar (semana 5).',
                style: textos.bodyMedium),
            const SizedBox(height: 24),
            for (final accion in acciones)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: FilledButton(
                  onPressed: () {
                    final ruta = accion.ruta;
                    if (ruta == null) {
                      Navigator.of(context).pop();
                    } else {
                      Navigator.of(context).pushNamed(ruta);
                    }
                  },
                  child: Text(accion.texto),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
