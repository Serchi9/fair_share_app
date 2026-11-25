import 'package:flutter/material.dart';

/// Esqueleto común de las siete pantallas.
///
/// - Botón de volver con texto visible («Atrás» o «Viajes»), no solo icono
///   (sección 25.2 de la memoria). Mide al menos 48×48.
/// - El título va al principio del contenido, como encabezado (header) y
///   nombre de la ruta (namesRoute): TalkBack lo anuncia al cambiar de
///   pantalla y, con la letra al 200 %, puede ocupar varias líneas sin
///   cortarse (en la barra superior, de alto fijo, se cortaría).
/// - Contenido desplazable: con texto grande se desplaza en vez de
///   desbordarse (RNF-A06).
/// - La acción principal va fija abajo, al alcance del pulgar (RNF-A03).
///   Al estar al final del árbol, TalkBack la lee después del contenido,
///   que es también el orden visual (RNF-A05).
class Pantalla extends StatelessWidget {
  const Pantalla({
    super.key,
    required this.titulo,
    required this.contenido,
    this.subtitulo,
    this.textoVolver = 'Atrás',
    this.accionesInferiores = const [],
    this.alVolver,
  });

  final String titulo;
  final String? subtitulo;
  final List<Widget> contenido;
  final List<Widget> accionesInferiores;
  final String textoVolver;

  /// Si se indica, se usa en lugar de Navigator.pop (p. ej. para guardar un
  /// borrador antes de salir).
  final VoidCallback? alVolver;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    // Se pregunta a la ruta de ESTA pantalla, no al Navigator: si P1 se
    // redibuja mientras P3 está encima, Navigator.canPop() es true y P1
    // mostraba un «Atrás» que no hacía nada (visto en el emulador, semana 5).
    final puedeVolver = ModalRoute.of(context)?.canPop ?? false;
    return Scaffold(
      appBar: puedeVolver
          ? AppBar(
              automaticallyImplyLeading: false,
              titleSpacing: 4,
              title: Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: alVolver ?? () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.arrow_back),
                  label: Text(textoVolver),
                ),
              ),
            )
          : null,
      body: SafeArea(
        bottom: accionesInferiores.isEmpty,
        // SingleChildScrollView + Column (y no ListView): las pantallas son
        // cortas y así todo el contenido está siempre en el árbol semántico,
        // también lo que queda por debajo con la letra al 200 %.
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                // headingLevel es necesario en Android: Flutter 3.50 solo
                // marca el nodo como encabezado si tiene nivel
                // (setHeading(level > 0)). Con header: true a secas, TalkBack
                // no lo encontraba al navegar por encabezados (semana 5).
                header: true,
                headingLevel: 1,
                namesRoute: true,
                child: Text(titulo, style: textos.headlineSmall),
              ),
              if (subtitulo != null) ...[
                const SizedBox(height: 4),
                Text(
                  subtitulo!,
                  style: textos.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              ...contenido,
            ],
          ),
        ),
      ),
      // Con el teclado abierto, la barra inferior sube por encima de él: en
      // el emulador se vio que el teclado tapaba «Guardar gasto» (semana 5).
      bottomNavigationBar: accionesInferiores.isEmpty
          ? null
          : Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.viewInsetsOf(context).bottom,
              ),
              child: Material(
                color: Theme.of(context).colorScheme.surface,
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var i = 0; i < accionesInferiores.length; i++) ...[
                          if (i > 0) const SizedBox(height: 12),
                          accionesInferiores[i],
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

/// Encabezado de sección («Qué tienes que pagar»…). TalkBack lo anuncia como
/// encabezado y permite saltar de sección en sección.
class TituloSeccion extends StatelessWidget {
  const TituloSeccion(this.texto, {super.key});
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: Semantics(
        header: true,
        headingLevel: 2,
        child: Text(texto, style: Theme.of(context).textTheme.titleMedium),
      ),
    );
  }
}

/// Tarjeta blanca con borde, del sistema visual (sección 21.4).
class Tarjeta extends StatelessWidget {
  const Tarjeta({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: esquema.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: esquema.outline, width: 1),
      ),
      padding: padding,
      child: child,
    );
  }
}
