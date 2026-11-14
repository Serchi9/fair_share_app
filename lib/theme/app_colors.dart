import 'package:flutter/material.dart';

/// Paleta de Fair Share. Cada combinacion usada se ha MEDIDO
/// (ver docs/contrastes.csv, generado con tools/contraste.py).
/// Regla: ningun estado depende solo del color; siempre va con texto/icono.
class AppColors {
  AppColors._();

  static const Color superficie = Color(0xFFFFFFFF);
  static const Color fondo = Color(0xFFF5F7FA);

  static const Color primario = Color(0xFF1D4F91);
  static const Color primarioSuave = Color(0xFFDCE8F8);
  static const Color sobrePrimarioSuave = Color(0xFF0F2F5A);

  static const Color texto = Color(0xFF1A1D21);
  static const Color textoSecundario = Color(0xFF454E59);
  static const Color borde = Color(0xFF6B7480);

  static const Color error = Color(0xFFB3261E);
  static const Color errorFondo = Color(0xFFFBE9E7);
  static const Color exito = Color(0xFF0B6B4F);
  static const Color exitoFondo = Color(0xFFE3F3EC);

  static const Color deshabilitadoTexto = Color(0xFF6E7681);
  static const Color deshabilitadoFondo = Color(0xFFE4E7EB);

  static const Color foco = Color(0xFF0B3D91);
}
