import 'package:flutter/material.dart';

/// Una accion de navegacion de la maqueta. Si [ruta] es null, vuelve atras.
class AccionNavegacion {
  const AccionNavegacion(this.texto, [this.ruta]);
  final String texto;
  final String? ruta;
}

/// Esqueleto comun de las pantallas (semana 4). En la semana 5 cada
/// pantalla sustituye este contenido por el real, conservando:
/// - AppBar con titulo y boton «Atras» con texto visible (cuando no es la raiz).
/// - ListView (permite texto al 200 % sin desbordar).
/// - Botones con texto visible y minimo 48x48.
class PantallaBase extends StatelessWidget {
  const PantallaBase({
    super.key,
    required this.titulo,
    required this.proposito,
    this.acciones = const [],
    this.textoVolver = 'Atrás',
  });

  final String titulo;
  final String proposito;
  final List<AccionNavegacion> acciones;

  /// Texto del boton de volver. «Atrás» por defecto; P3 usa «Viajes»
  /// porque vuelve a la lista de viajes (igual que en el Figma).
  final String textoVolver;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final puedeVolver = Navigator.of(context).canPop();
    return Scaffold(
      appBar: AppBar(
        // Boton de volver con texto visible (como en el Figma), no solo icono.
        // Va dentro del titulo en una fila: asi crece con la letra del sistema
        // (200 %) sin desbordarse, cosa que no pasa con un hueco de ancho fijo.
        automaticallyImplyLeading: false,
        titleSpacing: puedeVolver ? 4 : 16,
        title: Row(
          children: [
            if (puedeVolver) ...[
              TextButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back),
                label: Text(textoVolver),
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              ),
              const SizedBox(width: 8),
            ],
            Expanded(child: Text(titulo)),
          ],
        ),
      ),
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
