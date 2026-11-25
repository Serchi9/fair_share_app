# Fair Share (Grupo F) — app Flutter

Proyecto de la práctica final de Accesibilidad. Esta carpeta es el repositorio de la app.
Estado (semana 5): app funcional v1. Los tres recorridos críticos (R1 registrar un gasto, R2 consultar el balance, R3 marcar una deuda como pagada) funcionan de principio a fin con datos guardados en el móvil, semántica revisada para TalkBack y pruebas automáticas de lógica, recorridos, semántica, orden de lectura y guías de accesibilidad con la letra al 100 % y al 200 %.

Para probar sin teclear datos: en «Mis viajes» vacío, pulsa «Ver un viaje de ejemplo» (Escapada a Lisboa: Lucía, tú, debe 12,50 € a Ana).

## 1. Instalar en Windows (una sola vez)
1. Descarga el SDK de Flutter (estable) desde https://docs.flutter.dev/get-started/install/windows y descomprímelo en `C:\src\flutter` (ruta SIN espacios ni tildes, y no dentro de Program Files).
2. Añade `C:\src\flutter\bin` al PATH de Windows y abre una terminal nueva.
3. En Android Studio: Settings > Plugins > instala **Flutter** y **Dart**. Settings > Languages & Frameworks > Android SDK > pestaña SDK Tools > marca **Android SDK Command-line Tools**.
4. En la terminal: `flutter doctor --android-licenses` (acepta todo) y luego `flutter doctor`. Deben salir en verde Flutter y Android toolchain (Chrome y Visual Studio no hacen falta).
5. Crea un emulador en Android Studio (Device Manager > Create Device > un Pixel con Android 10 o superior, que es lo que dice RNF-C01).

## 2. Primera vez con este proyecto
Desde esta carpeta (`fair_share_app`):
```
flutter create --platforms=android --project-name fair_share .
flutter pub get
flutter analyze
flutter test
flutter run
```
- `flutter create .` solo añade lo que falta (carpeta `android/`, etc.) y NO sobrescribe `lib/` ni `pubspec.yaml`. Si crea `test/widget_test.dart`, bórralo (hace referencia a `MyApp`, que aquí no existe).
- `flutter test` ejecuta las guías de accesibilidad de Flutter (objetivos táctiles 48×48, etiquetas, contraste) sobre las 7 pantallas, con texto normal y al 200 %. Guarda la salida como evidencia.

## 3. Git
`git init`, primer commit, crea el repositorio en GitHub y súbelo. Los otros dos hacen `git clone` y trabajan cada uno en su rama (`git checkout -b nombre/tarea`) y abren Pull Request. Así queda commit con autor distinto para cada persona, y eso es evidencia individual real para el portafolio.

## 4. Estructura
```
lib/main.dart, app.dart        arranque, idioma es, sin limitar el escalado de texto
lib/routes.dart                rutas de P1–P7 y sus argumentos
lib/datos/dinero.dart          importes en céntimos; acepta coma y punto; mensajes de error
lib/datos/balance.dart         reparto sin perder céntimos, saldos y transferencias mínimas
lib/datos/modelo.dart          viaje, personas, gastos, liquidaciones y borrador
lib/datos/almacen.dart         estado de la app y guardado local (shared_preferences)
lib/theme/app_colors.dart      paleta (cada par medido)
lib/theme/app_theme.dart       sistema visual: tipografía, botones ≥48dp, campos, errores
lib/widgets/                   pantalla base, aviso (liveRegion) y filas de saldo
lib/screens/pN_*.dart          una pantalla por archivo (P1–P7)
test/logica_test.dart          importes, reparto, 10 casos de balance, deshacer, persistencia
test/recorridos_test.dart      R1–R3 de principio a fin al 100 % y 200 %, errores y estados
test/semantica_test.dart       nombres, roles, estados, liveRegion y orden de lectura
test/accesibilidad_test.dart   guías de Flutter en 12 pantallas/estados al 100 % y 200 %
test/navegacion_test.dart      botón de volver con texto y acciones en la mitad inferior
tools/contraste.py             calcula docs/contrastes.csv (ratio, criterio, PASS/FAIL)
docs/contrastes.csv            tabla de contrastes (29 pares)
```

## 5. Reglas del grupo para el código
- Widgets estándar antes que personalizados; `Semantics` solo si hace falta y dejando constancia (evidencia de la semana 5).
- Nada de colores sueltos: siempre `AppColors`. Si cambia un color, actualizar también `tools/contraste.py`.
- Nunca fijar `textScaler` ni bloquear el escalado del sistema.
- Todo control ≥ 48×48 dp, con texto visible; ningún estado solo por color.
