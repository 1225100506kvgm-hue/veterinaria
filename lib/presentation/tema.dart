import 'package:flutter/material.dart';

const verde = Color(0xFF00796B);
const verdeClaro = Color(0xFFE0F2F0);
const coral = Color(0xFFE5533D);
const fondo = Color(0xFFF4F8F7);
const textoSuave = Color(0xFF6B7C79);

ThemeData temaVeterinaria() {
  final colores = ColorScheme.fromSeed(seedColor: verde)
      .copyWith(primary: verde, onPrimary: Colors.white, surface: fondo);

  return ThemeData(
    useMaterial3: true,
    colorScheme: colores,
    scaffoldBackgroundColor: fondo,
    appBarTheme: const AppBarTheme(
      backgroundColor: fondo,
      surfaceTintColor: Colors.transparent,
      centerTitle: true,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    ),
  );
}

/// Tarjeta blanca redondeada que se usa en todas las pantallas.
BoxDecoration caja({Color? borde}) => BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: borde ?? Colors.transparent, width: 2),
      boxShadow: const [
        BoxShadow(
          color: Color(0x14000000),
          blurRadius: 12,
          offset: Offset(0, 4),
        ),
      ],
    );
