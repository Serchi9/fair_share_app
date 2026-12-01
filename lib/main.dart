import 'package:flutter/material.dart';

import 'app.dart';
import 'datos/almacen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Los datos se cargan del propio móvil; mientras tanto P1 muestra
  // «Cargando tus viajes…» (estado de carga).
  final almacen = Almacen(PersistenciaLocal())..cargar();
  runApp(FairShareApp(almacen: almacen));
}
