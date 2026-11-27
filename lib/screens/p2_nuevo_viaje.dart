import 'package:flutter/material.dart';

import '../datos/almacen.dart';
import '../routes.dart';
import '../theme/app_colors.dart';
import '../widgets/aviso.dart';
import '../widgets/pantalla.dart';

/// P2 · Nuevo viaje (tarea de soporte, RF-01): nombre del viaje, tu nombre y
/// las demás personas; se puede corregir un nombre antes de crear el viaje.
class PantallaNuevoViaje extends StatefulWidget {
  const PantallaNuevoViaje({super.key});

  @override
  State<PantallaNuevoViaje> createState() => _EstadoNuevoViaje();
}

class _EstadoNuevoViaje extends State<PantallaNuevoViaje> {
  final _nombreViaje = TextEditingController();
  final _tuNombre = TextEditingController();
  final _otra = TextEditingController();
  final _focoNombreViaje = FocusNode();
  final _focoTuNombre = FocusNode();
  final _focoOtra = FocusNode();
  final List<String> _otros = [];

  String? _errorNombreViaje;
  String? _errorTuNombre;
  String? _errorOtra;
  String? _errorPersonas;
  bool _intentoFallido = false;

  @override
  void dispose() {
    for (final c in [_nombreViaje, _tuNombre, _otra]) {
      c.dispose();
    }
    for (final f in [_focoNombreViaje, _focoTuNombre, _focoOtra]) {
      f.dispose();
    }
    super.dispose();
  }

  bool _repetido(String nombre, {int? salvo}) {
    final n = nombre.trim().toLowerCase();
    if (_tuNombre.text.trim().toLowerCase() == n) return true;
    for (var i = 0; i < _otros.length; i++) {
      if (i != salvo && _otros[i].toLowerCase() == n) return true;
    }
    return false;
  }

  void _anadir() {
    final nombre = _otra.text.trim();
    setState(() {
      if (nombre.isEmpty) {
        _errorOtra = 'Escribe el nombre antes de pulsar «Añadir persona».';
      } else if (_repetido(nombre)) {
        _errorOtra =
            'Ya hay una persona llamada $nombre. '
            'Usa otro nombre, por ejemplo $nombre G.';
      } else {
        _errorOtra = null;
        _errorPersonas = null;
        _otros.add(nombre);
        _otra.clear();
      }
    });
    _focoOtra.requestFocus();
  }

  Future<void> _cambiarNombre(int i) async {
    final nuevo = await showDialog<String>(
      context: context,
      builder: (_) => _DialogoNombre(nombreActual: _otros[i]),
    );
    if (nuevo == null || nuevo.trim().isEmpty) return;
    if (_repetido(nuevo, salvo: i)) {
      setState(
        () => _errorPersonas =
            'No se ha cambiado el nombre: ya hay una persona llamada ${nuevo.trim()}.',
      );
      return;
    }
    setState(() {
      _errorPersonas = null;
      _otros[i] = nuevo.trim();
    });
  }

  void _crear() {
    setState(() {
      _errorNombreViaje = _nombreViaje.text.trim().isEmpty
          ? 'Escribe el nombre del viaje, por ejemplo Escapada a Lisboa.'
          : null;
      _errorTuNombre = _tuNombre.text.trim().isEmpty
          ? 'Escribe tu nombre para que el grupo sepa quién eres.'
          : null;
      // El error va en el propio campo «Otra persona», que es donde cae el
      // foco: así TalkBack lo lee (antes era un texto suelto y no se oía).
      if (_otros.isEmpty) {
        _errorOtra = 'Añade al menos a otra persona del grupo.';
      }
      _intentoFallido =
          _errorNombreViaje != null || _errorTuNombre != null || _otros.isEmpty;
    });
    if (_errorNombreViaje != null) {
      _focoNombreViaje.requestFocus();
    } else if (_errorTuNombre != null) {
      _focoTuNombre.requestFocus();
    } else if (_otros.isEmpty) {
      _focoOtra.requestFocus();
    }
    if (_intentoFallido) return;

    final id = AlmacenScope.of(context).crearViaje(
      nombre: _nombreViaje.text,
      tuNombre: _tuNombre.text,
      otros: _otros,
    );
    // Al crear el viaje se pasa a su resumen (P3); «Viajes» vuelve a P1.
    Navigator.of(
      context,
    ).pushReplacementNamed(AppRutas.resumenViaje, arguments: id);
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Pantalla(
      titulo: 'Nuevo viaje',
      contenido: [
        if (_intentoFallido)
          const Aviso(
            tipo: TipoAviso.error,
            titulo: 'No se ha creado el viaje',
            mensaje:
                'Revisa los campos marcados y vuelve a pulsar «Crear viaje».',
          ),
        TextField(
          controller: _nombreViaje,
          focusNode: _focoNombreViaje,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: 'Nombre del viaje',
            hintText: 'Por ejemplo, Escapada a Lisboa',
            // «Obligatorio» en la ayuda: en la etiqueta se cortaba con «…» al 200 %.
            helperText: 'Obligatorio.',
            errorText: _errorNombreViaje,
            errorMaxLines: 4,
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _tuNombre,
          focusNode: _focoTuNombre,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: 'Tu nombre',
            helperText: 'Obligatorio.',
            errorText: _errorTuNombre,
            errorMaxLines: 4,
          ),
        ),
        const TituloSeccion('Personas del grupo'),
        if (_otros.isEmpty)
          Text('Todavía no has añadido a nadie más.', style: textos.bodyMedium),
        for (var i = 0; i < _otros.length; i++)
          Tarjeta(
            padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                Text(_otros[i], style: textos.bodyLarge),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    TextButton(
                      onPressed: () => _cambiarNombre(i),
                      child: Text(
                        'Cambiar nombre',
                        semanticsLabel: 'Cambiar el nombre de ${_otros[i]}',
                      ),
                    ),
                    TextButton(
                      onPressed: () => setState(() => _otros.removeAt(i)),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.error,
                      ),
                      child: Text(
                        'Quitar',
                        semanticsLabel: 'Quitar a ${_otros[i]} del grupo',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        if (_errorPersonas != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Semantics(
              liveRegion: true,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.error, color: AppColors.error),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _errorPersonas!,
                      style: textos.bodyMedium?.copyWith(
                        color: AppColors.error,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 8),
        TextField(
          controller: _otra,
          focusNode: _focoOtra,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _anadir(),
          decoration: InputDecoration(
            labelText: 'Otra persona',
            helperText: 'Escribe su nombre y pulsa «Añadir persona».',
            helperMaxLines: 3,
            errorText: _errorOtra,
            errorMaxLines: 4,
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _anadir,
          icon: const Icon(Icons.person_add),
          label: const Text('Añadir persona'),
        ),
      ],
      accionesInferiores: [
        FilledButton(onPressed: _crear, child: const Text('Crear viaje')),
      ],
    );
  }
}

class _DialogoNombre extends StatefulWidget {
  const _DialogoNombre({required this.nombreActual});
  final String nombreActual;

  @override
  State<_DialogoNombre> createState() => _EstadoDialogoNombre();
}

class _EstadoDialogoNombre extends State<_DialogoNombre> {
  late final _c = TextEditingController(text: widget.nombreActual);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Cambiar nombre'),
      content: TextField(
        controller: _c,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(labelText: 'Nombre'),
        onSubmitted: (v) => Navigator.of(context).pop(v),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_c.text),
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}
