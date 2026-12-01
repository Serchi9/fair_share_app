/// Modelo de datos de Fair Share. Datos locales en el dispositivo (RNF-F01,
/// RNF-S01): no hay cuentas ni servidor.
library;

class Persona {
  const Persona({required this.id, required this.nombre});

  final String id;
  final String nombre;

  Persona copiar({String? nombre}) =>
      Persona(id: id, nombre: nombre ?? this.nombre);

  Map<String, dynamic> aJson() => {'id': id, 'nombre': nombre};
  factory Persona.desdeJson(Map<String, dynamic> j) =>
      Persona(id: j['id'] as String, nombre: j['nombre'] as String);
}

class Gasto {
  const Gasto({
    required this.id,
    required this.importeCentimos,
    required this.concepto,
    required this.pagadorId,
    required this.repartoIds,
    required this.fecha,
  });

  final String id;
  final int importeCentimos;
  final String concepto;
  final String pagadorId;

  /// Personas entre las que se reparte a partes iguales (RF-03).
  final List<String> repartoIds;
  final DateTime fecha;

  Map<String, dynamic> aJson() => {
    'id': id,
    'importe': importeCentimos,
    'concepto': concepto,
    'pagador': pagadorId,
    'reparto': repartoIds,
    'fecha': fecha.toIso8601String(),
  };

  factory Gasto.desdeJson(Map<String, dynamic> j) => Gasto(
    id: j['id'] as String,
    importeCentimos: j['importe'] as int,
    concepto: j['concepto'] as String,
    pagadorId: j['pagador'] as String,
    repartoIds: (j['reparto'] as List).cast<String>(),
    fecha: DateTime.parse(j['fecha'] as String),
  );
}

/// Una deuda marcada como pagada (R3). La app no mueve dinero: solo apunta
/// que [deudorId] ha pagado [importeCentimos] a [acreedorId].
class Liquidacion {
  const Liquidacion({
    required this.id,
    required this.deudorId,
    required this.acreedorId,
    required this.importeCentimos,
    required this.fecha,
  });

  final String id;
  final String deudorId;
  final String acreedorId;
  final int importeCentimos;
  final DateTime fecha;

  Map<String, dynamic> aJson() => {
    'id': id,
    'deudor': deudorId,
    'acreedor': acreedorId,
    'importe': importeCentimos,
    'fecha': fecha.toIso8601String(),
  };

  factory Liquidacion.desdeJson(Map<String, dynamic> j) => Liquidacion(
    id: j['id'] as String,
    deudorId: j['deudor'] as String,
    acreedorId: j['acreedor'] as String,
    importeCentimos: j['importe'] as int,
    fecha: DateTime.parse(j['fecha'] as String),
  );
}

/// Gasto a medias que se guarda solo (RF-05): se recupera al volver a P4.
class BorradorGasto {
  const BorradorGasto({
    this.importeTexto = '',
    this.concepto = '',
    this.pagadorId,
    this.repartoIds,
  });

  final String importeTexto;
  final String concepto;
  final String? pagadorId;
  final List<String>? repartoIds;

  bool get estaVacio =>
      importeTexto.trim().isEmpty &&
      concepto.trim().isEmpty &&
      pagadorId == null &&
      repartoIds == null;

  Map<String, dynamic> aJson() => {
    'importe': importeTexto,
    'concepto': concepto,
    'pagador': pagadorId,
    'reparto': repartoIds,
  };

  factory BorradorGasto.desdeJson(Map<String, dynamic> j) => BorradorGasto(
    importeTexto: j['importe'] as String? ?? '',
    concepto: j['concepto'] as String? ?? '',
    pagadorId: j['pagador'] as String?,
    repartoIds: (j['reparto'] as List?)?.cast<String>(),
  );
}

class Viaje {
  const Viaje({
    required this.id,
    required this.nombre,
    required this.personas,
    required this.yoId,
    this.gastos = const [],
    this.liquidaciones = const [],
    this.borrador,
  });

  final String id;
  final String nombre;
  final List<Persona> personas;

  /// La persona que usa la app («tú»). Es el pagador por defecto (RF-02).
  final String yoId;
  final List<Gasto> gastos;
  final List<Liquidacion> liquidaciones;
  final BorradorGasto? borrador;

  Persona persona(String id) => personas.firstWhere((p) => p.id == id);

  /// Nombre para mostrar: la persona usuaria aparece como «Lucía (tú)».
  String nombreVisible(String id) {
    final nombre = persona(id).nombre;
    return id == yoId ? '$nombre (tú)' : nombre;
  }

  Viaje copiar({
    String? nombre,
    List<Persona>? personas,
    List<Gasto>? gastos,
    List<Liquidacion>? liquidaciones,
    BorradorGasto? borrador,
    bool quitarBorrador = false,
  }) => Viaje(
    id: id,
    nombre: nombre ?? this.nombre,
    personas: personas ?? this.personas,
    yoId: yoId,
    gastos: gastos ?? this.gastos,
    liquidaciones: liquidaciones ?? this.liquidaciones,
    borrador: quitarBorrador ? null : (borrador ?? this.borrador),
  );

  Map<String, dynamic> aJson() => {
    'id': id,
    'nombre': nombre,
    'personas': [for (final p in personas) p.aJson()],
    'yo': yoId,
    'gastos': [for (final g in gastos) g.aJson()],
    'liquidaciones': [for (final l in liquidaciones) l.aJson()],
    'borrador': borrador?.aJson(),
  };

  factory Viaje.desdeJson(Map<String, dynamic> j) => Viaje(
    id: j['id'] as String,
    nombre: j['nombre'] as String,
    personas: [
      for (final p in j['personas'] as List)
        Persona.desdeJson(p as Map<String, dynamic>),
    ],
    yoId: j['yo'] as String,
    gastos: [
      for (final g in j['gastos'] as List)
        Gasto.desdeJson(g as Map<String, dynamic>),
    ],
    liquidaciones: [
      for (final l in j['liquidaciones'] as List)
        Liquidacion.desdeJson(l as Map<String, dynamic>),
    ],
    borrador: j['borrador'] == null
        ? null
        : BorradorGasto.desdeJson(j['borrador'] as Map<String, dynamic>),
  );
}
