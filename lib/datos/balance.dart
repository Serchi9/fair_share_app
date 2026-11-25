import 'modelo.dart';

/// Cálculo del balance (R2). Todo en céntimos: los saldos suman siempre 0 y
/// no se pierde ningún céntimo al repartir (RNF-F02).

/// Reparte [importe] a partes iguales entre [ids]. Los céntimos que sobran se
/// asignan, de uno en uno, a las primeras personas de la lista, para que la
/// suma de las partes sea exactamente el importe.
Map<String, int> repartir(int importe, List<String> ids) {
  if (ids.isEmpty) return const {};
  final base = importe ~/ ids.length;
  final resto = importe % ids.length;
  return {
    for (var i = 0; i < ids.length; i++) ids[i]: base + (i < resto ? 1 : 0),
  };
}

/// Ordena [ids] según el orden de las personas del viaje (reparto estable).
List<String> enOrden(Viaje viaje, Iterable<String> ids) {
  final conjunto = ids.toSet();
  return [
    for (final p in viaje.personas)
      if (conjunto.contains(p.id)) p.id,
  ];
}

/// Saldo de cada persona: positivo = le deben; negativo = debe.
Map<String, int> saldos(Viaje viaje) {
  final saldo = {for (final p in viaje.personas) p.id: 0};
  for (final g in viaje.gastos) {
    saldo[g.pagadorId] = saldo[g.pagadorId]! + g.importeCentimos;
    repartir(
      g.importeCentimos,
      enOrden(viaje, g.repartoIds),
    ).forEach((id, parte) => saldo[id] = saldo[id]! - parte);
  }
  for (final l in viaje.liquidaciones) {
    // Quien paga una deuda deja de deber; quien la cobra deja de tener crédito.
    saldo[l.deudorId] = saldo[l.deudorId]! + l.importeCentimos;
    saldo[l.acreedorId] = saldo[l.acreedorId]! - l.importeCentimos;
  }
  return saldo;
}

/// Una transferencia pendiente: [deudorId] debe [importe] a [acreedorId].
class Transferencia {
  const Transferencia(this.deudorId, this.acreedorId, this.importe);
  final String deudorId;
  final String acreedorId;
  final int importe;

  @override
  bool operator ==(Object other) =>
      other is Transferencia &&
      other.deudorId == deudorId &&
      other.acreedorId == acreedorId &&
      other.importe == importe;

  @override
  int get hashCode => Object.hash(deudorId, acreedorId, importe);

  @override
  String toString() => '$deudorId -> $acreedorId: $importe';
}

/// Transferencias para dejar el viaje a cero (B8, RF-07). Se empareja siempre
/// a quien más debe con quien más tiene que cobrar: con n personas salen como
/// máximo n − 1 transferencias y nadie tiene que sumar ni restar.
List<Transferencia> transferencias(Viaje viaje) {
  final saldo = saldos(viaje);
  final orden = {
    for (var i = 0; i < viaje.personas.length; i++) viaje.personas[i].id: i,
  };
  int compara(MapEntry<String, int> a, MapEntry<String, int> b) {
    final porImporte = b.value.abs().compareTo(a.value.abs());
    return porImporte != 0
        ? porImporte
        : orden[a.key]!.compareTo(orden[b.key]!);
  }

  final deudores = [
    for (final e in saldo.entries)
      if (e.value < 0) MapEntry(e.key, -e.value),
  ]..sort(compara);
  final acreedores = [
    for (final e in saldo.entries)
      if (e.value > 0) MapEntry(e.key, e.value),
  ]..sort(compara);

  final resultado = <Transferencia>[];
  var i = 0, j = 0;
  var debe = deudores.isEmpty ? 0 : deudores[0].value;
  var cobra = acreedores.isEmpty ? 0 : acreedores[0].value;
  while (i < deudores.length && j < acreedores.length) {
    final importe = debe < cobra ? debe : cobra;
    resultado.add(Transferencia(deudores[i].key, acreedores[j].key, importe));
    debe -= importe;
    cobra -= importe;
    if (debe == 0 && ++i < deudores.length) debe = deudores[i].value;
    if (cobra == 0 && ++j < acreedores.length) cobra = acreedores[j].value;
  }
  return resultado;
}

/// Resumen del viaje desde el punto de vista de la persona usuaria (RF-07,
/// RF-08): lo que debe, lo que le deben y el resto de deudas del grupo.
class ResumenBalance {
  ResumenBalance(Viaje viaje)
    : _todas = transferencias(viaje),
      _yo = viaje.yoId;

  final List<Transferencia> _todas;
  final String _yo;

  List<Transferencia> get loQueDebo => [
    for (final t in _todas)
      if (t.deudorId == _yo) t,
  ];
  List<Transferencia> get loQueMeDeben => [
    for (final t in _todas)
      if (t.acreedorId == _yo) t,
  ];
  List<Transferencia> get delResto => [
    for (final t in _todas)
      if (t.deudorId != _yo && t.acreedorId != _yo) t,
  ];

  int get totalDebo => loQueDebo.fold(0, (s, t) => s + t.importe);
  int get totalMeDeben => loQueMeDeben.fold(0, (s, t) => s + t.importe);
  bool get grupoAlDia => _todas.isEmpty;
}
