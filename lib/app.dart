import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'routes.dart';
import 'theme/app_theme.dart';

/// Raiz de la app. Importante para accesibilidad:
/// - NO se limita el escalado de texto del sistema (no hay textScaler fijo).
/// - El idioma es espanol para que TalkBack lea en espanol y los textos
///   del sistema (p. ej. "Atras" del boton de volver) salgan en espanol.
class FairShareApp extends StatelessWidget {
  const FairShareApp({super.key, this.rutaInicial = AppRutas.misViajes});

  /// Permite arrancar en cualquier pantalla (se usa en los tests).
  final String rutaInicial;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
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
      initialRoute: rutaInicial,
      routes: AppRutas.mapa,
    );
  }
}
