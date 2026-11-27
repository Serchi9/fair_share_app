import 'package:flutter/material.dart';

import '../datos/almacen.dart';
import '../datos/dinero.dart';
import '../datos/modelo.dart';
import '../routes.dart';
import '../theme/app_colors.dart';
import '../widgets/aviso.dart';
import '../widgets/pantalla.dart';

/// P6 · Gastos del viaje (RF-06): editar o eliminar un gasto. Eliminar pide
/// confirmación y explica la consecuencia (E6).
class PantallaGastosViaje extends StatefulWidget {
  const PantallaGastosViaje({super.key, required this.viajeId});
  final String viajeId;

  @override
  State<PantallaGastosViaje> createState() => _EstadoGastosViaje();
}

class _EstadoGastosViaje extends State<PantallaGastosViaje> {
  Widget? _aviso;

  void _cerrarAviso() => setState(() => _aviso = null);

  Future<void> _editar(Gasto g) async {
    final editado = await Navigator.of(context).pushNamed(
      AppRutas.nuevoGasto,
      arguments: ArgsGasto(widget.viajeId, gastoId: g.id),
    );
    if (!mounted || editado is! Gasto) return;
    setState(
      () => _aviso = Aviso(
        key: UniqueKey(),
        tipo: TipoAviso.exito,
        titulo: 'Cambios guardados',
        alCerrar: _cerrarAviso,
        mensaje:
            '${editado.concepto} · ${formatoEuros(editado.importeCentimos)}',
        mensajeHablado:
            '${editado.concepto}, ${formatoEurosHablado(editado.importeCentimos)}',
      ),
    );
  }

  Future<void> _eliminar(Gasto g) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar este gasto?'),
        content: Text(
          'Se eliminará «${g.concepto}» '
          '(${formatoEuros(g.importeCentimos)}) y se recalcularán los saldos '
          'del viaje.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          OutlinedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.error,
              side: const BorderSide(color: AppColors.error, width: 2),
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (!mounted || confirmado != true) return;
    AlmacenScope.of(context).eliminarGasto(widget.viajeId, g.id);
    setState(
      () => _aviso = Aviso(
        key: UniqueKey(),
        tipo: TipoAviso.exito,
        titulo: 'Gasto eliminado',
        alCerrar: _cerrarAviso,
        mensaje: '${g.concepto} · ${formatoEuros(g.importeCentimos)}',
        mensajeHablado:
            '${g.concepto}, ${formatoEurosHablado(g.importeCentimos)}',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final v = AlmacenScope.of(context).viaje(widget.viajeId)!;
    final textos = Theme.of(context).textTheme;
    final gastos = v.gastos.reversed.toList(); // El más reciente primero.

    return Pantalla(
      titulo: 'Gastos del viaje',
      subtitulo: v.nombre,
      contenido: [
        HuecoAviso(aviso: _aviso),
        if (gastos.isEmpty)
          Text('Todavía no hay gastos en este viaje.', style: textos.bodyLarge),
        for (final g in gastos)
          Tarjeta(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Los datos del gasto se leen como una sola frase.
                MergeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(g.concepto, style: textos.titleMedium),
                      Text(
                        formatoEuros(g.importeCentimos),
                        semanticsLabel: formatoEurosHablado(g.importeCentimos),
                        style: textos.bodyLarge,
                      ),
                      Text(
                        'Pagó ${v.nombreVisible(g.pagadorId)} · '
                        'entre ${g.repartoIds.length} '
                        '${g.repartoIds.length == 1 ? 'persona' : 'personas'}',
                        style: textos.bodyMedium?.copyWith(
                          color: AppColors.textoSecundario,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 16,
                  runSpacing: 12,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => _editar(g),
                      icon: const Icon(Icons.edit),
                      label: Text(
                        'Editar',
                        semanticsLabel:
                            'Editar el gasto ${g.concepto}, '
                            '${formatoEurosHablado(g.importeCentimos)}',
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _eliminar(g),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        side: const BorderSide(
                          color: AppColors.error,
                          width: 2,
                        ),
                      ),
                      icon: const Icon(Icons.delete_outline),
                      label: Text(
                        'Eliminar',
                        semanticsLabel:
                            'Eliminar el gasto ${g.concepto}, '
                            '${formatoEurosHablado(g.importeCentimos)}',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }
}
