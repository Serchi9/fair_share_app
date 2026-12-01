import 'dart:async';

import 'package:flutter/material.dart';

import '../datos/almacen.dart';
import '../datos/balance.dart';
import '../datos/dinero.dart';
import '../datos/modelo.dart';
import '../routes.dart';
import '../widgets/aviso.dart';
import '../widgets/pantalla.dart';
import '../widgets/saldo.dart';

/// Tiempo para deshacer «Marcar como pagada» (RF-10).
const Duration tiempoDeshacer = Duration(seconds: 5);

/// P3 · Resumen del viaje. R2 se resuelve aquí; R1 y R3 empiezan y acaban
/// aquí, con su mensaje de confirmación (H1, H9).
class PantallaResumenViaje extends StatefulWidget {
  const PantallaResumenViaje({super.key, required this.viajeId});
  final String viajeId;

  @override
  State<PantallaResumenViaje> createState() => _EstadoResumenViaje();
}

class _EstadoResumenViaje extends State<PantallaResumenViaje> {
  /// Aviso visible (gasto guardado, deuda marcada como pagada…).
  Widget? _aviso;
  Liquidacion? _ultimaLiquidacion;
  Timer? _temporizador;

  @override
  void dispose() {
    _temporizador?.cancel();
    super.dispose();
  }

  Future<void> _anadirGasto() async {
    final gasto = await Navigator.of(
      context,
    ).pushNamed(AppRutas.nuevoGasto, arguments: ArgsGasto(widget.viajeId));
    if (!mounted || gasto is! Gasto) return;
    final v = AlmacenScope.of(context).viaje(widget.viajeId)!;
    final pagador = v.persona(gasto.pagadorId).nombre;
    _mostrar(
      Aviso(
        key: UniqueKey(),
        tipo: TipoAviso.exito,
        titulo: 'Gasto guardado',
        alCerrar: _cerrarAviso,
        mensaje:
            '${gasto.concepto} · ${formatoEuros(gasto.importeCentimos)} · Pagó $pagador',
        mensajeHablado:
            '${gasto.concepto}, ${formatoEurosHablado(gasto.importeCentimos)}, pagó $pagador',
      ),
    );
  }

  Future<void> _marcar(Viaje viaje, Transferencia t) async {
    final liquidacion = await Navigator.of(context).pushNamed(
      AppRutas.marcarPagada,
      arguments: ArgsMarcar(widget.viajeId, t),
    );
    if (!mounted || liquidacion is! Liquidacion) return;
    _ultimaLiquidacion = liquidacion;
    final frase = FraseDeuda(viaje, t);
    _mostrarPagada(frase, liquidacion.id, conDeshacer: true);

    // RF-10: «Deshacer» durante 5 s. Si TalkBack u otro servicio de
    // accesibilidad está activo (accessibleNavigation), no se retira: 5 s no
    // bastan para llegar al botón deslizando (WCAG 2.2.1, problema H6).
    _temporizador?.cancel();
    if (!MediaQuery.accessibleNavigationOf(context)) {
      _temporizador = Timer(tiempoDeshacer, () {
        if (mounted && _ultimaLiquidacion?.id == liquidacion.id) {
          _mostrarPagada(frase, liquidacion.id, conDeshacer: false);
        }
      });
    }
  }

  void _mostrarPagada(
    FraseDeuda frase,
    String id, {
    required bool conDeshacer,
  }) {
    _mostrar(
      Aviso(
        // Misma clave con y sin «Deshacer»: al retirarlo no se vuelve a
        // desplazar la pantalla.
        key: ValueKey('pagada-$id'),
        tipo: TipoAviso.exito,
        titulo: 'Marcada como pagada',
        alCerrar: _cerrarAviso,
        mensaje: frase.visible,
        mensajeHablado: frase.hablada,
        accion: conDeshacer
            ? TextButton.icon(
                onPressed: _deshacer,
                icon: const Icon(Icons.undo),
                label: Text(
                  'Deshacer',
                  semanticsLabel:
                      'Deshacer: la deuda «${frase.hablada}» vuelve a estar pendiente',
                ),
              )
            : null,
      ),
    );
  }

  void _deshacer() {
    final l = _ultimaLiquidacion;
    if (l == null) return;
    _temporizador?.cancel();
    AlmacenScope.of(context).deshacerLiquidacion(widget.viajeId, l.id);
    _ultimaLiquidacion = null;
    _mostrar(
      Aviso(
        key: UniqueKey(),
        tipo: TipoAviso.info,
        titulo: 'Se ha deshecho el cambio',
        alCerrar: _cerrarAviso,
        mensaje: 'La deuda vuelve a estar pendiente.',
      ),
    );
  }

  void _mostrar(Widget aviso) => setState(() => _aviso = aviso);

  void _cerrarAviso() {
    _temporizador?.cancel();
    setState(() => _aviso = null);
  }

  @override
  Widget build(BuildContext context) {
    final viaje = AlmacenScope.of(context).viaje(widget.viajeId);
    if (viaje == null) {
      return const Pantalla(
        titulo: 'Viaje no encontrado',
        textoVolver: 'Viajes',
        contenido: [
          Text('Este viaje ya no existe. Vuelve a la lista de viajes.'),
        ],
      );
    }
    final textos = Theme.of(context).textTheme;
    final resumen = ResumenBalance(viaje);
    final nombres = [for (final p in viaje.personas) viaje.nombreVisible(p.id)];

    Widget deudas(List<Transferencia> lista) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final t in lista)
          TarjetaDeuda(
            frase: FraseDeuda(viaje, t),
            alMarcar: () => _marcar(viaje, t),
          ),
      ],
    );

    return Pantalla(
      titulo: viaje.nombre,
      subtitulo: '${viaje.personas.length} personas: ${_lista(nombres)}',
      textoVolver: 'Viajes',
      contenido: [
        HuecoAviso(aviso: _aviso),
        BloqueTotal(resumen: resumen),
        if (viaje.gastos.isEmpty)
          Text(
            'Todavía no hay gastos. Añade el primero con «Añadir gasto».',
            style: textos.bodyLarge,
          )
        else ...[
          const TituloSeccion('Qué tienes que pagar'),
          if (resumen.loQueDebo.isEmpty)
            Text('No debes nada a nadie.', style: textos.bodyLarge)
          else
            deudas(resumen.loQueDebo),
          const TituloSeccion('Qué te tienen que pagar'),
          if (resumen.loQueMeDeben.isEmpty)
            Text('Nadie te debe dinero.', style: textos.bodyLarge)
          else
            deudas(resumen.loQueMeDeben),
          if (resumen.delResto.isNotEmpty) ...[
            const TituloSeccion('Otras deudas del grupo'),
            deudas(resumen.delResto),
          ],
        ],
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () {
            // En P6 se puede editar o eliminar el gasto del aviso: al volver,
            // el aviso ya no sería cierto (visto con TalkBack en el emulador).
            _cerrarAviso();
            Navigator.of(
              context,
            ).pushNamed(AppRutas.gastosViaje, arguments: widget.viajeId);
          },
          icon: const Icon(Icons.receipt_long),
          label: Text('Ver gastos del viaje (${viaje.gastos.length})'),
        ),
      ],
      accionesInferiores: [
        FilledButton.icon(
          onPressed: _anadirGasto,
          icon: const Icon(Icons.add),
          label: const Text('Añadir gasto'),
        ),
      ],
    );
  }
}

/// «Lucía (tú), Ana, Luis y Marta».
String _lista(List<String> nombres) => nombres.length < 2
    ? nombres.join()
    : '${nombres.sublist(0, nombres.length - 1).join(', ')} y ${nombres.last}';
