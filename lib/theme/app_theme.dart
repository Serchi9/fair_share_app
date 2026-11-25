import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Sistema visual minimo (semana 4).
/// Tipografia: Roboto (la de Flutter/Android por defecto, sin fuentes externas).
/// Escala: cuerpo 16-18 sp, titulos 20-24 sp. Todo escala con el texto del sistema.
/// Controles: minimo 48x48 dp. Espaciado base de 8 dp (usar multiplos).
class AppTheme {
  AppTheme._();

  static const double objetivoMinimo = 48;

  static ThemeData get claro {
    const esquema = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.primario,
      onPrimary: Colors.white,
      primaryContainer: AppColors.primarioSuave,
      onPrimaryContainer: AppColors.sobrePrimarioSuave,
      secondary: AppColors.primario,
      onSecondary: Colors.white,
      error: AppColors.error,
      onError: Colors.white,
      errorContainer: AppColors.errorFondo,
      onErrorContainer: AppColors.error,
      surface: AppColors.superficie,
      onSurface: AppColors.texto,
      onSurfaceVariant: AppColors.textoSecundario,
      outline: AppColors.borde,
    );

    final base = ThemeData(useMaterial3: true, colorScheme: esquema).textTheme;
    final textos = base
        .merge(
          const TextTheme(
            headlineSmall: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              height: 1.3,
            ),
            titleLarge: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              height: 1.3,
            ),
            titleMedium: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
            bodyLarge: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w400,
              height: 1.5,
            ),
            bodyMedium: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w400,
              height: 1.5,
            ),
            bodySmall: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              height: 1.4,
            ),
            labelLarge: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              height: 1.25,
            ),
          ),
        )
        .apply(bodyColor: AppColors.texto, displayColor: AppColors.texto);

    const tamanoBoton = Size(objetivoMinimo, objetivoMinimo);
    final forma = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );
    const relleno = EdgeInsets.symmetric(horizontal: 24, vertical: 12);

    return ThemeData(
      useMaterial3: true,
      colorScheme: esquema,
      scaffoldBackgroundColor: AppColors.fondo,
      textTheme: textos,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      focusColor: AppColors.foco,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.superficie,
        foregroundColor: AppColors.texto,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textos.titleLarge,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: tamanoBoton,
          padding: relleno,
          shape: forma,
          textStyle: textos.labelLarge,
          disabledBackgroundColor: AppColors.deshabilitadoFondo,
          disabledForegroundColor: AppColors.deshabilitadoTexto,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: tamanoBoton,
          padding: relleno,
          shape: forma,
          textStyle: textos.labelLarge,
          side: const BorderSide(color: AppColors.borde, width: 1.5),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: tamanoBoton,
          padding: relleno,
          shape: forma,
          textStyle: textos.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(minimumSize: tamanoBoton),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.superficie,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.borde, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.borde, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.foco, width: 3),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error, width: 2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error, width: 3),
        ),
        errorStyle: textos.bodyMedium?.copyWith(color: AppColors.error),
        labelStyle: textos.bodyMedium?.copyWith(
          color: AppColors.textoSecundario,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.texto,
        contentTextStyle: textos.bodyMedium?.copyWith(color: Colors.white),
        actionTextColor: Colors.white,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
