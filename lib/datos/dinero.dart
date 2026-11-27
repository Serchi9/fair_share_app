/// Importes en céntimos (int) para no perder céntimos al repartir (RNF-F02).
///
/// RF-04 / RNF-A07: el importe acepta coma o punto decimal («12,50», «12.50»,
/// «12,5») y, si no es válido, se devuelve un mensaje que dice qué falla y
/// qué formato se espera.
library;

/// Resultado de leer un importe escrito por la persona usuaria.
class LecturaImporte {
  const LecturaImporte.valido(int this.centimos) : error = null;
  const LecturaImporte.invalido(String this.error) : centimos = null;

  final int? centimos;
  final String? error;

  bool get esValido => centimos != null;
}

/// Importe máximo admitido: 100.000,00 €.
const int importeMaximoCentimos = 10000000;

const String mensajeImporteVacio =
    'Escribe el importe del gasto, por ejemplo 12,50.';
const String mensajeImporteNoValido =
    'El importe no es válido. Escribe solo números, por ejemplo 12,50.';
const String mensajeImporteDecimales =
    'El importe tiene más de dos decimales. Escribe, por ejemplo, 12,50.';
const String mensajeImporteCero = 'El importe tiene que ser mayor que 0.';
const String mensajeImporteMaximo =
    'El importe es demasiado alto. El máximo es 100.000,00 €.';

final RegExp _formato = RegExp(r'^\d+([.,]\d*)?$');

/// Lee un importe. Acepta coma o punto como separador decimal, espacios y el
/// símbolo «€». No acepta separadores de miles para no confundir «1.250»
/// (mil doscientos cincuenta o uno con veinticinco).
LecturaImporte leerImporte(String texto) {
  final limpio = texto
      .replaceAll('€', '')
      .replaceAll(' ', '')
      .replaceAll('\u00a0', '')
      .trim();
  if (limpio.isEmpty) return const LecturaImporte.invalido(mensajeImporteVacio);
  if (!_formato.hasMatch(limpio)) {
    return const LecturaImporte.invalido(mensajeImporteNoValido);
  }
  final partes = limpio.split(RegExp('[.,]'));
  final enteros = int.parse(partes[0]);
  var decimales = partes.length > 1 ? partes[1] : '';
  if (decimales.length > 2) {
    return const LecturaImporte.invalido(mensajeImporteDecimales);
  }
  decimales = decimales.padRight(2, '0');
  if (enteros > importeMaximoCentimos ~/ 100) {
    return const LecturaImporte.invalido(mensajeImporteMaximo);
  }
  final centimos = enteros * 100 + int.parse(decimales);
  if (centimos == 0) return const LecturaImporte.invalido(mensajeImporteCero);
  if (centimos > importeMaximoCentimos) {
    return const LecturaImporte.invalido(mensajeImporteMaximo);
  }
  return LecturaImporte.valido(centimos);
}

String _cifras(int centimos) {
  final abs = centimos.abs();
  final euros = abs ~/ 100;
  final cent = (abs % 100).toString().padLeft(2, '0');
  final grupos = <String>[];
  var resto = euros.toString();
  while (resto.length > 3) {
    grupos.insert(0, resto.substring(resto.length - 3));
    resto = resto.substring(0, resto.length - 3);
  }
  grupos.insert(0, resto);
  return '${grupos.join('.')},$cent';
}

/// Formato visible: «1.234,50 €» (siempre en valor absoluto: el sentido de la
/// deuda se dice con palabras, nunca con el signo ni con el color).
// Espacio que no se parte: con letra grande el «€» no salta de línea.
String formatoEuros(int centimos) => '${_cifras(centimos)}\u00a0€';

/// Formato para el lector de pantalla: «12,50 euros». Evita que TalkBack lea
/// el símbolo de forma distinta según la voz y deja la frase completa (B4).
String formatoEurosHablado(int centimos) => '${_cifras(centimos)} euros';

/// Texto que se muestra en el campo al editar un gasto: «12,50».
String formatoCampo(int centimos) => _cifras(centimos).replaceAll('.', '');
