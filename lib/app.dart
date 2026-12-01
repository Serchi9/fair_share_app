import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'datos/almacen.dart';
import 'routes.dart';
import 'theme/app_theme.dart';

/// Raiz de la app. Importante para accesibilidad:
/// - NO se limita el escalado de texto del sistema (no hay textScaler fijo).
/// - El idioma es español para que TalkBack lea en español y los textos
///   del sistema (p. ej. los diálogos) salgan en español.
class FairShareApp extends StatelessWidget {
  const FairShareApp({super.key, required this.almacen});

  final Almacen almacen;

  @override
  Widget build(BuildContext context) {
    return AlmacenScope(
      almacen: almacen,
      child: MaterialApp(
        title: 'Fair Share',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.claro,
        locale: const Locale('es'),
        supportedLocales: const [Locale('es')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        initialRoute: AppRutas.misViajes,
        onGenerateRoute: AppRutas.generar,
      ),
    );
  }
}
