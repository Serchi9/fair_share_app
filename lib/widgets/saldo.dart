import 'package:flutter/material.dart';

import '../datos/balance.dart';
import '../datos/dinero.dart';
import '../datos/modelo.dart';
import '../theme/app_colors.dart';
import 'pantalla.dart';

/// Frases del balance (RF-07). El sentido de la deuda se dice con palabras
/// («Debes», «te debe»), no con el signo ni con el color (B1, B4).
class FraseDeuda {
  FraseDeuda(Viaje viaje, this.t)
    : _deudor = viaje.persona(t.deudorId).nombre,
      _acreedor = viaje.persona(t.acreedorId).nombre,
      _yo = viaje.yoId;

  final Transferencia t;
  final String _deudor;
  final String _acreedor;
  final String _yo;

  bool get debo => t.deudorId == _yo;
  bool get meDeben => t.acreedorId == _yo;

  String _frase(String importe) {
    if (debo) return 'Debes $importe a $_acreedor';
    if (meDeben) return '$_deudor te debe $importe';
    return '$_deudor debe $importe a $_acreedor';
  }

  String get visible => _frase(formatoEuros(t.importe));
  String get hablada => _frase(formatoEurosHablado(t.importe));
}

/// Fila del bloque «En total»: icono + etiqueta + importe.
/// TalkBack la lee como una sola frase («En total debes 12,50 euros»); el
/// icono es decorativo y no se lee (H8).
class FilaTotal extends StatelessWidget {
  const FilaTotal({
    super.key,
    required this.icono,
    required this.etiqueta,
    required this.centimos,
    required this.color,
  });

  final IconData icono;
  final String etiqueta;
  final int centimos;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Semantics(
      label:
          'En total ${etiqueta.toLowerCase()} ${formatoEurosHablado(centimos)}',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Icon(icono, color: color, size: 28),
            const SizedBox(width: 12),
            Expanded(child: Text(etiqueta, style: textos.bodyLarge)),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                formatoEuros(centimos),
                textAlign: TextAlign.end,
                style: textos.headlineSmall?.copyWith(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bloque «En total» (RF-08): lo que debes y lo que te deben, ya sumado.
class BloqueTotal extends StatelessWidget {
  const BloqueTotal({super.key, required this.resumen});
  final ResumenBalance resumen;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final alDia = resumen.totalDebo == 0 && resumen.totalMeDeben == 0;
    return Tarjeta(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            headingLevel: 3,
            child: Text(
              'EN TOTAL',
              style: textos.bodySmall?.copyWith(
                color: AppColors.textoSecundario,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 4),
          if (alDia)
            Semantics(
              label: 'Estás al día. No debes nada y no te deben nada.',
              excludeSemantics: true,
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle,
                    color: AppColors.exito,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Estás al día',
                      style: textos.headlineSmall?.copyWith(
                        color: AppColors.exito,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else ...[
            FilaTotal(
              icono: Icons.arrow_upward,
              etiqueta: 'Debes',
              centimos: resumen.totalDebo,
              color: resumen.totalDebo > 0 ? AppColors.error : AppColors.texto,
            ),
            FilaTotal(
              icono: Icons.arrow_downward,
              etiqueta: 'Te deben',
              centimos: resumen.totalMeDeben,
              color: resumen.totalMeDeben > 0
                  ? AppColors.exito
                  : AppColors.texto,
            ),
          ],
        ],
      ),
    );
  }
}

/// Tarjeta de una deuda con su botón «Marcar pagada» (R3).
///
/// El botón tiene un nombre accesible completo: con varias deudas en
/// pantalla, «Marcar pagada» a secas no diría cuál (RNF-A04).
class TarjetaDeuda extends StatelessWidget {
  const TarjetaDeuda({super.key, required this.frase, required this.alMarcar});
  final FraseDeuda frase;
  final VoidCallback alMarcar;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final icono = frase.debo
        ? Icons.arrow_upward
        : frase.meDeben
        ? Icons.arrow_downward
        : Icons.swap_horiz;
    return Tarjeta(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            label: frase.hablada,
            excludeSemantics: true,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icono, color: AppColors.textoSecundario),
                const SizedBox(width: 12),
                Expanded(child: Text(frase.visible, style: textos.bodyLarge)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: OutlinedButton(
              onPressed: alMarcar,
              child: Text(
                'Marcar pagada',
                semanticsLabel: 'Marcar pagada: ${frase.hablada}',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
