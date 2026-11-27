import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

enum TipoAviso { exito, error, info }

/// Hueco donde aparece el aviso de una pantalla. Cada vez que cambia el
/// aviso, desplaza la pantalla para que quede a la vista.
///
/// Motivo (prueba con TalkBack, semana 5): si la persona había bajado hasta
/// una deuda, al volver de P7 el aviso «Marcada como pagada» quedaba por
/// encima del borde. No se veía y TalkBack no lo anunciaba, porque Android
/// solo lee las regiones vivas que están en pantalla. En Android, Flutter no
/// permite anuncios directos (SemanticsService), así que el aviso tiene que
/// estar visible.
class HuecoAviso extends StatefulWidget {
  const HuecoAviso({super.key, required this.aviso});
  final Widget? aviso;

  @override
  State<HuecoAviso> createState() => _EstadoHuecoAviso();
}

class _EstadoHuecoAviso extends State<HuecoAviso> {
  @override
  void initState() {
    super.initState();
    _mostrar();
  }

  @override
  void didUpdateWidget(HuecoAviso anterior) {
    super.didUpdateWidget(anterior);
    if (widget.aviso?.key != anterior.aviso?.key) _mostrar();
  }

  void _mostrar() {
    if (widget.aviso == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 250),
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      );
    });
  }

  @override
  Widget build(BuildContext context) => widget.aviso ?? const SizedBox.shrink();
}

/// Aviso de estado (componente «Aviso» de la sección 21.4).
///
/// - Nunca solo color: título propio + icono distinto (check / aviso / info)
///   y borde de 2 px (RNF-A02).
/// - Mensaje de estado: el texto va en una región viva (liveRegion), así
///   TalkBack lo lee en cuanto aparece sin mover el foco (WCAG 4.1.3,
///   RNF-A08). Se lee como una sola frase: «Gasto guardado. Cena…».
/// - La acción opcional («Deshacer») es un botón aparte, con nombre propio,
///   para que no se mezcle con el texto del aviso.
class Aviso extends StatelessWidget {
  const Aviso({
    super.key,
    required this.tipo,
    required this.titulo,
    this.mensaje,
    this.mensajeHablado,
    this.accion,
    this.alCerrar,
  });

  final TipoAviso tipo;
  final String titulo;
  final String? mensaje;

  /// Versión del mensaje para el lector de pantalla (p. ej. «euros» en lugar
  /// de «€»). Si es null se usa [mensaje].
  final String? mensajeHablado;
  final Widget? accion;

  /// Si se indica, el aviso lleva un botón «Cerrar» (no desaparece solo:
  /// así nadie se lo pierde por tardar en leerlo, WCAG 2.2.1).
  final VoidCallback? alCerrar;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final (color, fondo, icono) = switch (tipo) {
      TipoAviso.exito => (
        AppColors.exito,
        AppColors.exitoFondo,
        Icons.check_circle,
      ),
      TipoAviso.error => (AppColors.error, AppColors.errorFondo, Icons.error),
      TipoAviso.info => (
        AppColors.primario,
        AppColors.primarioSuave,
        Icons.info,
      ),
    };
    final hablado = [
      titulo,
      if ((mensajeHablado ?? mensaje) != null) mensajeHablado ?? mensaje!,
    ].join('. ');

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            liveRegion: true,
            container: true,
            label: hablado,
            excludeSemantics: true,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icono, color: color),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        titulo,
                        style: textos.titleMedium?.copyWith(
                          color: tipo == TipoAviso.info
                              ? AppColors.sobrePrimarioSuave
                              : color,
                        ),
                      ),
                      if (mensaje != null)
                        Text(
                          mensaje!,
                          style: textos.bodyMedium?.copyWith(
                            color: tipo == TipoAviso.info
                                ? AppColors.sobrePrimarioSuave
                                : AppColors.texto,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (accion != null || alCerrar != null) ...[
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 8,
                children: [
                  ?accion,
                  if (alCerrar != null)
                    TextButton.icon(
                      onPressed: alCerrar,
                      icon: const Icon(Icons.close),
                      label: Text(
                        'Cerrar',
                        semanticsLabel: 'Cerrar el aviso «$titulo»',
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
