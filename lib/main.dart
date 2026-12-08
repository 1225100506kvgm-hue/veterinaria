import 'package:flutter/material.dart';

import 'presentation/pantalla_splash.dart';
import 'presentation/tema.dart';

void main() => runApp(const VeterinariaApp());

class VeterinariaApp extends StatelessWidget {
  const VeterinariaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Veterinaria',
      debugShowCheckedModeBanner: false,
      theme: temaVeterinaria(),
      home: const PantallaSplash(),
    );
  }
}
