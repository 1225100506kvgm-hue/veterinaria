import 'package:flutter/material.dart';

import '../logica/servicio_veterinaria.dart';
import '../modelos/cita.dart';
import 'formato.dart';
import 'tema.dart';

/// Perfil de veterinario: ve todas las citas, las atiende y ve el corte.
class PantallaVeterinario extends StatefulWidget {
  final ServicioVeterinaria vet;

  const PantallaVeterinario({super.key, required this.vet});

  @override
  State<PantallaVeterinario> createState() => _PantallaVeterinarioState();
}

class _PantallaVeterinarioState extends State<PantallaVeterinario> {
  Widget _dato(String titulo, int valor, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: caja(),
        child: Column(
          children: [
            Text(
              '$valor',
              style: TextStyle(
                fontSize: 24,
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(titulo, style: const TextStyle(color: textoSuave)),
          ],
        ),
      ),
    );
  }

  Widget _corte() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [Color(0xFF26A69A), Color(0xFF00695C)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Corte del día', style: TextStyle(color: Colors.white70)),
          TweenAnimationBuilder<double>(
            tween: Tween(end: widget.vet.corteDelDia.toDouble()),
            duration: const Duration(milliseconds: 600),
            builder: (context, valor, _) => Text(
              '\$${valor.round()}',
              style: const TextStyle(
                fontSize: 40,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tarjetaCita(Cita cita) {
    final color = cita.urgencia && !cita.atendida ? coral : verde;
    return AnimatedContainer(
      key: ValueKey(cita.id),
      duration: const Duration(milliseconds: 400),
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: caja(
        borde: cita.urgencia && !cita.atendida ? coral : null,
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color,
            foregroundColor: Colors.white,
            child: Icon(cita.atendida ? Icons.check : Icons.pets),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  cita.mascota,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${formatoHora(cita.inicio)} · ${cita.dueno}'
                  '${cita.urgencia ? ' · URGENCIA' : ''}',
                  style: TextStyle(color: color),
                ),
                Text(
                  cita.servicios.map((s) => s.nombre).join(', '),
                  style: const TextStyle(color: textoSuave),
                ),
              ],
            ),
          ),
          if (!cita.atendida)
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: color,
                padding: const EdgeInsets.symmetric(horizontal: 14),
              ),
              onPressed: () => setState(() => widget.vet.atender(cita.id)),
              child: const Text('Atender'),
            ),
        ],
      ),
    );
  }

  /// Primero las urgencias sin atender y después por hora.
  int _orden(Cita a, Cita b) {
    final urgenteA = a.urgencia && !a.atendida;
    final urgenteB = b.urgencia && !b.atendida;
    if (urgenteA != urgenteB) return urgenteA ? -1 : 1;
    return a.inicio.compareTo(b.inicio);
  }

  @override
  Widget build(BuildContext context) {
    final citas = [...widget.vet.citas]..sort(_orden);
    final atendidas = citas.where((c) => c.atendida).length;
    final urgencias =
        citas.where((c) => c.urgencia && !c.atendida).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Mi consultorio')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _corte(),
          const SizedBox(height: 12),
          Row(
            children: [
              _dato('Pendientes', citas.length - atendidas, verde),
              const SizedBox(width: 12),
              _dato('Urgencias', urgencias, coral),
              const SizedBox(width: 12),
              _dato('Atendidas', atendidas, verde),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Pacientes de hoy',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          if (citas.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Column(
                children: [
                  Icon(Icons.event_busy, size: 64, color: Colors.black26),
                  SizedBox(height: 12),
                  Text('Aún no hay citas'),
                ],
              ),
            ),
          for (final cita in citas) _tarjetaCita(cita),
        ],
      ),
    );
  }
}
