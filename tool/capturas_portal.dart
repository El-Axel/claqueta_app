// Arranque SOLO para tomar capturas del portal del cliente (documentación).
// Abre el espacio del cliente con datos de ejemplo, sin nube ni código real:
//   flutter build apk --debug -t tool/capturas_portal.dart
import 'package:flutter/material.dart';

import 'package:claqueta/pantallas/cliente/principal_cliente.dart';
import 'package:claqueta/servicios/portal_ejemplo.dart';
import 'package:claqueta/tema.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  llenarPortalEjemplo();
  runApp(MaterialApp(
    title: 'Claqueta',
    debugShowCheckedModeBanner: false,
    theme: crearTema(),
    home: const PrincipalCliente(),
  ));
}
