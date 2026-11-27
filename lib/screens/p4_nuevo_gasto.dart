import 'package:flutter/material.dart';

import '../datos/almacen.dart';
import '../datos/balance.dart';
import '../datos/dinero.dart';
import '../datos/modelo.dart';
import '../routes.dart';
import '../theme/app_colors.dart';
import '../widgets/aviso.dart';
import '../widgets/pantalla.dart';

/// P4 · Nuevo gasto (R1) y edición de un gasto (RF-06).
///
/// - Solo el importe es obligatorio; pagador (tú) y reparto (todos) vienen
///   rellenos (RF-02, B7).
/// - Teclado numérico; acepta coma y punto (RF-04, B9).
/// - El gasto a medias se guarda solo y se recupera al volver (RF-05).
/// - Un error no borra nada de lo escrito (RNF-A07).
class PantallaNuevoGasto extends StatefulWidget {
  const PantallaNuevoGasto({super.key, required this.args});
  final ArgsGasto args;

  @override
  State<PantallaNuevoGasto> createState() => _EstadoNuevoGasto();
}

class _EstadoNuevoGasto extends State<PantallaNuevoGasto> {
  final _importe = TextEditingController();
  final _concepto = TextEditingController();
  final _focoImporte = FocusNode();
  late String _pagadorId;
  late List<String> _repartoIds;
  String? _errorImporte;
  bool _intentoFallido = false;
  bool _borradorRecuperado = false;
  bool _iniciado = false;

  bool get _editando => widget.args.gastoId != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_iniciado) return;
    _iniciado = true;
    final v = _viaje;
    _pagadorId = v.yoId;
    _repartoIds = [for (final p in v.personas) p.id];
    if (_editando) {
      final g = v.gastos.firstWhere((g) => g.id == widget.args.gastoId);
      _importe.text = formatoCampo(g.importeCentimos);
      _concepto.text = g.concepto;
      _pagadorId = g.pagadorId;
      _repartoIds = List.of(g.repartoIds);
    } else if (v.borrador != null) {
      final b = v.borrador!;
      _importe.text = b.importeTexto;
      _concepto.text = b.concepto;
      _pagadorId = b.pagadorId ?? _pagadorId;
      _repartoIds = b.repartoIds ?? _repartoIds;
      _borradorRecuperado = true;
    }
    _importe.addListener(_cambio);
    _concepto.addListener(_cambio);
  }

  @override
  void dispose() {
    _importe.dispose();
    _concepto.dispose();
    _focoImporte.dispose();
    super.dispose();
  }

  Viaje get _viaje => AlmacenScope.of(context).viaje(widget.args.viajeId)!;

  /// Cada cambio se guarda como borrador (solo en gastos nuevos).
  void _cambio() {
    if (_editando) return;
    final v = _viaje;
    final porDefecto =
        _pagadorId == v.yoId && _repartoIds.length == v.personas.length;
    AlmacenScope.of(context).guardarBorrador(
      widget.args.viajeId,
      BorradorGasto(
        importeTexto: _importe.text,
        concepto: _concepto.text,
        pagadorId: porDefecto ? null : _pagadorId,
        repartoIds: porDefecto ? null : _repartoIds,
      ),
    );
    setState(() {}); // Actualiza «A partes iguales: …».
  }

  void _empezarDeCero() {
    _importe.clear();
    _concepto.clear();
    final v = _viaje;
    setState(() {
      _pagadorId = v.yoId;
      _repartoIds = [for (final p in v.personas) p.id];
      _borradorRecuperado = false;
      _errorImporte = null;
      _intentoFallido = false;
    });
    _cambio();
  }

  Future<void> _elegirPersonas() async {
    final lectura = leerImporte(_importe.text);
    final seleccion = await Navigator.of(context).pushNamed(
      AppRutas.elegirPersonas,
      arguments: ArgsPersonas(
        viajeId: widget.args.viajeId,
        pagadorId: _pagadorId,
        repartoIds: _repartoIds,
        importeCentimos: lectura.centimos,
      ),
    );
    if (!mounted || seleccion is! SeleccionPersonas) return;
    setState(() {
      _pagadorId = seleccion.pagadorId;
      _repartoIds = seleccion.repartoIds;
    });
    _cambio();
  }

  void _guardar() {
    final lectura = leerImporte(_importe.text);
    if (!lectura.esValido) {
      // Error: se explica qué falla, se conserva todo y se vuelve al campo.
      setState(() {
        _errorImporte = lectura.error;
        _intentoFallido = true;
      });
      _focoImporte.requestFocus();
      return;
    }
    final gasto = AlmacenScope.of(context).guardarGasto(
      widget.args.viajeId,
      gastoId: widget.args.gastoId,
      importeCentimos: lectura.centimos!,
      concepto: _concepto.text,
      pagadorId: _pagadorId,
      repartoIds: _repartoIds,
    );
    Navigator.of(context).pop(gasto);
  }

  String _textoReparto(Viaje v) {
    if (_repartoIds.length == v.personas.length) {
      return 'Todos (${v.personas.length} personas)';
    }
    final nombres = [
      for (final id in enOrden(v, _repartoIds)) v.nombreVisible(id),
    ];
    return '${nombres.join(', ')} (${nombres.length} '
        '${nombres.length == 1 ? 'persona' : 'personas'})';
  }

  @override
  Widget build(BuildContext context) {
    final v = _viaje;
    final textos = Theme.of(context).textTheme;
    final lectura = leerImporte(_importe.text);
    final partes = lectura.esValido
        ? repartir(lectura.centimos!, enOrden(v, _repartoIds))
        : const <String, int>{};
    final minimo = partes.isEmpty
        ? 0
        : partes.values.reduce((a, b) => a < b ? a : b);
    final maximo = partes.isEmpty
        ? 0
        : partes.values.reduce((a, b) => a > b ? a : b);
    final cadaUno = minimo == maximo
        ? formatoEuros(minimo)
        : '${formatoEuros(minimo)} o ${formatoEuros(maximo)}';

    return Pantalla(
      titulo: _editando ? 'Editar gasto' : 'Nuevo gasto',
      subtitulo: v.nombre,
      contenido: [
        if (_intentoFallido && _errorImporte != null)
          const Aviso(
            tipo: TipoAviso.error,
            titulo: 'No se ha guardado el gasto',
            mensaje: 'Corrige el importe y vuelve a pulsar «Guardar gasto».',
          )
        else if (_borradorRecuperado)
          Aviso(
            tipo: TipoAviso.info,
            titulo: 'Gasto a medias recuperado',
            mensaje: 'Puedes seguir donde lo dejaste.',
            accion: TextButton(
              onPressed: _empezarDeCero,
              child: const Text('Empezar de cero'),
            ),
          ),
        // Widget estándar: TextField ya expone a TalkBack la etiqueta, el
        // texto escrito, el texto de ayuda y el error. No hace falta Semantics.
        TextField(
          controller: _importe,
          focusNode: _focoImporte,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textInputAction: TextInputAction.next,
          style: textos.titleLarge,
          decoration: InputDecoration(
            labelText: 'Importe',
            hintText: '0,00',
            hintStyle: textos.titleLarge?.copyWith(
              color: AppColors.textoSecundario,
              fontStyle: FontStyle.italic,
            ),
            // El «€» era un nodo suelto para TalkBack (se paraba en él).
            // Se excluye y «en euros» va en la ayuda, que se lee con el campo.
            suffix: ExcludeSemantics(
              child: Text('€', style: textos.titleLarge),
            ),
            // «Obligatorio» va en la ayuda (varias líneas): en la etiqueta se cortaba con «…» al 200 %.
            helperText:
                'Obligatorio. En euros. Puedes usar coma o punto: 12,50',
            helperMaxLines: 3,
            errorText: _errorImporte,
            errorMaxLines: 4,
          ),
          onChanged: (_) {
            if (_errorImporte != null) setState(() => _errorImporte = null);
          },
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _concepto,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(
            labelText: 'Concepto',
            hintText: 'Por ejemplo, Cena',
            helperText: 'Opcional.',
            hintStyle: textos.bodyLarge?.copyWith(
              color: AppColors.textoSecundario,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
        const SizedBox(height: 16),
        _FilaOpcion(
          etiqueta: 'Pagó',
          valor: v.nombreVisible(_pagadorId),
          pista: 'cambiar quién pagó',
          alTocar: _elegirPersonas,
        ),
        const SizedBox(height: 8),
        _FilaOpcion(
          etiqueta: 'Se reparte entre',
          valor: _textoReparto(v),
          pista: 'cambiar entre quién se reparte',
          alTocar: _elegirPersonas,
        ),
        const SizedBox(height: 12),
        Text(
          lectura.esValido
              ? 'A partes iguales: $cadaUno cada uno'
              : 'Escribe el importe para ver cuánto paga cada persona.',
          style: textos.bodyMedium?.copyWith(color: AppColors.textoSecundario),
        ),
      ],
      accionesInferiores: [
        FilledButton(
          onPressed: _guardar,
          child: Text(_editando ? 'Guardar cambios' : 'Guardar gasto'),
        ),
      ],
    );
  }
}

/// Fila de opción («Pagó», «Se reparte entre»): abre P5.
/// Lleva «Cambiar» visible y una pista para TalkBack («toca dos veces para
/// cambiar quién pagó»), porque en el walkthrough no parecía editable (H3).
class _FilaOpcion extends StatelessWidget {
  const _FilaOpcion({
    required this.etiqueta,
    required this.valor,
    required this.pista,
    required this.alTocar,
  });

  final String etiqueta;
  final String valor;
  final String pista;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: '$etiqueta: $valor',
      onTapHint: pista,
      onTap: alTocar,
      excludeSemantics: true,
      child: Material(
        color: Theme.of(context).colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.borde, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: alTocar,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          etiqueta,
                          style: textos.bodyMedium?.copyWith(
                            color: AppColors.textoSecundario,
                          ),
                        ),
                        Text(valor, style: textos.bodyLarge),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Cambiar',
                    style: textos.labelLarge?.copyWith(
                      color: AppColors.primario,
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: AppColors.primario),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
