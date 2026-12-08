import 'package:flutter/material.dart';

import '../logica/servicio_veterinaria.dart';
import 'pantalla_veterinaria.dart';
import 'pantalla_veterinario.dart';
import 'tema.dart';

class PantallaPerfiles extends StatefulWidget {
  const PantallaPerfiles({super.key});

  @override
  State<PantallaPerfiles> createState() => _PantallaPerfilesState();
}

class _PantallaPerfilesState extends State<PantallaPerfiles> {
  // La misma agenda para los dos perfiles
  final _vet = ServicioVeterinaria();

  Widget _perfil(
    IconData icono,
    String titulo,
    String descripcion,
    Widget pantalla,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GestureDetector(
        onTap: () => Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => pantalla)),
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: caja(),
          child: Row(
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: verdeClaro,
                child: Icon(icono, size: 32, color: verde),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      descripcion,
                      style: const TextStyle(color: textoSuave),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 18, color: verde),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 32),
            const Icon(Icons.pets, size: 48, color: verde),
            const SizedBox(height: 16),
            const Text(
              'Bienvenido',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text(
              '¿Cómo quieres entrar?',
              textAlign: TextAlign.center,
              style: TextStyle(color: textoSuave),
            ),
            const SizedBox(height: 36),
            _perfil(
              Icons.person,
              'Dueño',
              'Agenda la cita de tu mascota',
              PantallaDueno(vet: _vet),
            ),
            _perfil(
              Icons.medical_services,
              'Veterinario',
              'Atiende las citas del día',
              PantallaVeterinario(vet: _vet),
            ),
          ],
        ),
      ),
    );
  }
}
