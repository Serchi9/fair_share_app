import 'package:flutter/material.dart';

import '../datos/almacen.dart';
import '../datos/balance.dart';
import '../datos/dinero.dart';
import '../datos/modelo.dart';
import '../routes.dart';
import '../theme/app_colors.dart';
import '../widgets/pantalla.dart';

/// P1 · Mis viajes. Entrada de la app (inicio de R1, R2 y R3).
class PantallaMisViajes extends StatelessWidget {
  const PantallaMisViajes({super.key});

  @override
  Widget build(BuildContext context) {
    final almacen = AlmacenScope.of(context);
    final textos = Theme.of(context).textTheme;

    final List<Widget> contenido;
    if (almacen.cargando) {
      // Estado de carga: texto visible además del indicador.
      contenido = [
        Semantics(
          liveRegion: true,
          child: Row(
            children: [
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 3),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text('Cargando tus viajes…', style: textos.bodyLarge),
              ),
            ],
          ),
        ),
      ];
    } else if (almacen.viajes.isEmpty) {
      // E1 · Sin viajes: explica el siguiente paso.
      contenido = [
        Text('Todavía no tienes viajes', style: textos.titleMedium),
        const SizedBox(height: 8),
        Text(
          'Crea tu primer viaje con el botón «Nuevo viaje» y añade a las '
          'personas del grupo.',
          style: textos.bodyLarge,
        ),
        const SizedBox(height: 24),
        OutlinedButton(
          onPressed: () {
            final id = almacen.crearViajeEjemplo();
            Navigator.of(
              context,
            ).pushNamed(AppRutas.resumenViaje, arguments: id);
          },
          child: const Text('Ver un viaje de ejemplo'),
        ),
      ];
    } else {
      contenido = [
        for (final v in almacen.viajes) ...[
          _TarjetaViaje(viaje: v),
          const SizedBox(height: 4),
        ],
      ];
    }

    return Pantalla(
      titulo: 'Mis viajes',
      contenido: contenido,
      accionesInferiores: [
        FilledButton.icon(
          onPressed: almacen.cargando
              ? null
              : () => Navigator.of(context).pushNamed(AppRutas.nuevoViaje),
          icon: const Icon(Icons.add),
          label: const Text('Nuevo viaje'),
        ),
      ],
    );
  }
}

/// Tarjeta de viaje. Toda la tarjeta es un único botón para TalkBack, con
/// una frase que resume el viaje: «Escapada a Lisboa. 4 personas. Debes
/// 12,50 euros». Sin agruparla, TalkBack pararía en cada texto suelto.
class _TarjetaViaje extends StatelessWidget {
  const _TarjetaViaje({required this.viaje});
  final Viaje viaje;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final resumen = ResumenBalance(viaje);
    final (
      IconData icono,
      String estado,
      String estadoHablado,
      Color color,
    ) = resumen.totalDebo > 0
        ? (
            Icons.arrow_upward,
            'Debes ${formatoEuros(resumen.totalDebo)}',
            'Debes ${formatoEurosHablado(resumen.totalDebo)}',
            AppColors.error,
          )
        : resumen.totalMeDeben > 0
        ? (
            Icons.arrow_downward,
            'Te deben ${formatoEuros(resumen.totalMeDeben)}',
            'Te deben ${formatoEurosHablado(resumen.totalMeDeben)}',
            AppColors.exito,
          )
        : (Icons.check_circle, 'Estás al día', 'Estás al día', AppColors.exito);
    final personas = '${viaje.personas.length} personas';

    void abrir() => Navigator.of(
      context,
    ).pushNamed(AppRutas.resumenViaje, arguments: viaje.id);

    return Semantics(
      button: true,
      label: '${viaje.nombre}. $personas. $estadoHablado',
      onTapHint: 'abrir el viaje',
      onTap: abrir,
      excludeSemantics: true,
      child: Material(
        color: Theme.of(context).colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.borde),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: abrir,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(viaje.nombre, style: textos.titleMedium),
                      Text(
                        personas,
                        style: textos.bodyMedium?.copyWith(
                          color: AppColors.textoSecundario,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(icono, color: color, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              estado,
                              style: textos.bodyLarge?.copyWith(
                                color: color,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  color: AppColors.textoSecundario,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
