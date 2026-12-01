import 'package:flutter/material.dart';

import '../datos/almacen.dart';
import '../datos/balance.dart';
import '../datos/dinero.dart';
import '../routes.dart';
import '../theme/app_colors.dart';
import '../widgets/pantalla.dart';

/// P5 · Elegir personas (RF-03): «¿Quién pagó?» y «¿Entre quién se
/// reparte?» con selección por toque, sin arrastrar ni mantener pulsado.
///
/// Widgets estándar: RadioListTile y CheckboxListTile ya dicen a TalkBack el
/// nombre, el rol (botón de opción / casilla), el estado (marcado o no) y el
/// grupo; no hace falta Semantics. Elegir una opción no cierra la pantalla:
/// solo «Hecho» vuelve a P4 (sin cambios de contexto inesperados).
class PantallaElegirPersonas extends StatefulWidget {
  const PantallaElegirPersonas({super.key, required this.args});
  final ArgsPersonas args;

  @override
  State<PantallaElegirPersonas> createState() => _EstadoElegirPersonas();
}

class _EstadoElegirPersonas extends State<PantallaElegirPersonas> {
  late String _pagadorId = widget.args.pagadorId;
  late final Set<String> _reparto = widget.args.repartoIds.toSet();

  @override
  Widget build(BuildContext context) {
    final v = AlmacenScope.of(context).viaje(widget.args.viajeId)!;
    final textos = Theme.of(context).textTheme;
    final importe = widget.args.importeCentimos;
    final n = _reparto.length;

    final String lineaReparto;
    if (n == 0) {
      lineaReparto = '';
    } else if (importe == null) {
      lineaReparto =
          'Se reparte a partes iguales entre $n '
          '${n == 1 ? 'persona' : 'personas'}.';
    } else {
      final partes = repartir(importe, enOrden(v, _reparto)).values;
      final minimo = partes.reduce((a, b) => a < b ? a : b);
      final maximo = partes.reduce((a, b) => a > b ? a : b);
      final cada = minimo == maximo
          ? formatoEuros(minimo)
          : '${formatoEuros(minimo)} o ${formatoEuros(maximo)}';
      lineaReparto =
          'A partes iguales: $cada cada uno ($n '
          '${n == 1 ? 'persona' : 'personas'})';
    }

    return Pantalla(
      titulo: 'Elegir personas',
      contenido: [
        const TituloSeccion('¿Quién pagó?'),
        RadioGroup<String>(
          groupValue: _pagadorId,
          onChanged: (id) => setState(() => _pagadorId = id!),
          child: Column(
            children: [
              for (final p in v.personas)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: RadioListTile<String>(
                    value: p.id,
                    title: Text(v.nombreVisible(p.id)),
                    shape: _forma(_pagadorId == p.id),
                    tileColor: AppColors.superficie,
                    selectedTileColor: AppColors.primarioSuave,
                    selected: _pagadorId == p.id,
                  ),
                ),
            ],
          ),
        ),
        const TituloSeccion('¿Entre quién se reparte?'),
        for (final p in v.personas)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: CheckboxListTile(
              value: _reparto.contains(p.id),
              onChanged: (marcado) => setState(() {
                marcado! ? _reparto.add(p.id) : _reparto.remove(p.id);
              }),
              title: Text(v.nombreVisible(p.id)),
              controlAffinity: ListTileControlAffinity.leading,
              shape: _forma(_reparto.contains(p.id)),
              tileColor: AppColors.superficie,
              selectedTileColor: AppColors.primarioSuave,
              selected: _reparto.contains(p.id),
            ),
          ),
        const SizedBox(height: 8),
        if (n == 0)
          // Estado deshabilitado explicado con texto: «Hecho» no se puede
          // pulsar y aquí se dice por qué y cómo arreglarlo.
          Semantics(
            liveRegion: true,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.error, color: AppColors.error),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Elige al menos una persona para repartir el gasto.',
                    style: textos.bodyLarge?.copyWith(color: AppColors.error),
                  ),
                ),
              ],
            ),
          )
        else
          Text(lineaReparto, style: textos.bodyLarge),
      ],
      accionesInferiores: [
        FilledButton(
          onPressed: n == 0
              ? null
              : () => Navigator.of(
                  context,
                ).pop(SeleccionPersonas(_pagadorId, enOrden(v, _reparto))),
          child: const Text('Hecho'),
        ),
      ],
    );
  }

  /// Marcado: borde de 2 px y fondo azul claro; no marcado: borde de 1,5 px
  /// (sección 21.5). El estado no depende solo del color.
  ShapeBorder _forma(bool marcado) => RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(12),
    side: BorderSide(
      color: marcado ? AppColors.primario : AppColors.borde,
      width: marcado ? 2 : 1.5,
    ),
  );
}
