import 'dart:async';

import 'package:flutter/material.dart';

import 'pantalla_perfiles.dart';
import 'tema.dart';

class PantallaSplash extends StatefulWidget {
  const PantallaSplash({super.key});

  @override
  State<PantallaSplash> createState() => _PantallaSplashState();
}

class _PantallaSplashState extends State<PantallaSplash> {
  Timer? _espera;

  @override
  void initState() {
    super.initState();
    _espera = Timer(const Duration(seconds: 3), () {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 600),
          pageBuilder: (_, _, _) => const PantallaPerfiles(),
          transitionsBuilder: (_, animacion, _, pantalla) =>
              FadeTransition(opacity: animacion, child: pantalla),
        ),
      );
    });
  }

  @override
  void dispose() {
    _espera?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: verde,
      body: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 1400),
          curve: Curves.easeOutBack,
          builder: (context, valor, hijo) => Opacity(
            opacity: valor.clamp(0.0, 1.0),
            child: Transform.scale(scale: valor, child: hijo),
          ),
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 64,
                backgroundColor: Colors.white,
                child: Icon(Icons.pets, size: 68, color: verde),
              ),
              SizedBox(height: 28),
              Text(
                'Veterinaria',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Cuidamos a quien te acompaña',
                style: TextStyle(color: Colors.white70),
              ),
              SizedBox(height: 40),
              SizedBox(
                width: 120,
                child: LinearProgressIndicator(
                  color: Colors.white,
                  backgroundColor: Colors.white24,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
