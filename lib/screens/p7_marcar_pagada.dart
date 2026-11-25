import 'package:flutter/material.dart';

import '../datos/almacen.dart';
import '../datos/dinero.dart';
import '../routes.dart';
import '../theme/app_colors.dart';
import '../widgets/pantalla.dart';
import '../widgets/saldo.dart';

/// P7 · Marcar como pagada (RF-09): paso de confirmación explícito.
/// La etiqueta dice «Marcar como pagada» y no «Pagar», porque la app no
/// mueve dinero (H2). El texto es corto (H7).
class PantallaMarcarPagada extends StatelessWidget {
  const PantallaMarcarPagada({super.key, required this.args});
  final ArgsMarcar args;

  @override
  Widget build(BuildContext context) {
    final almacen = AlmacenScope.of(context);
    final v = almacen.viaje(args.viajeId)!;
    final frase = FraseDeuda(v, args.transferencia);
    final textos = Theme.of(context).textTheme;
    final importe = formatoEuros(args.transferencia.importe);

    return Pantalla(
      titulo: 'Marcar como pagada',
      subtitulo: v.nombre,
      contenido: [
        Tarjeta(
          child: Semantics(
            label: frase.hablada,
            excludeSemantics: true,
            child: Text(frase.visible, style: textos.headlineSmall),
          ),
        ),
        Text(
          'La app no hace pagos: solo apunta que esta deuda ya está pagada. '
          'Podrás deshacerlo.',
          style: textos.bodyLarge,
        ),
      ],
      accionesInferiores: [
        FilledButton(
          onPressed: () {
            final l = almacen.marcarPagada(args.viajeId, args.transferencia);
            Navigator.of(context).pop(l);
          },
          child: Text(
            'Marcar como pagada ($importe)',
            semanticsLabel: 'Marcar como pagada: ${frase.hablada}',
          ),
        ),
        OutlinedButton(
          onPressed: () => Navigator.of(context).pop(),
          style: OutlinedButton.styleFrom(foregroundColor: AppColors.texto),
          child: const Text('Cancelar'),
        ),
      ],
    );
  }
}
