import 'package:flutter/material.dart';

import '../logica/servicio_veterinaria.dart';
import '../modelos/cita.dart';
import 'formato.dart';
import 'horario_veterinario.dart';
import 'servicios_veterinario.dart';
import 'tema.dart';

/// Perfil de veterinario: citas por día, servicios y horario.
class PantallaVeterinario extends StatefulWidget {
  final ServicioVeterinaria vet;

  const PantallaVeterinario({super.key, required this.vet});

  @override
  State<PantallaVeterinario> createState() => _PantallaVeterinarioState();
}

class _PantallaVeterinarioState extends State<PantallaVeterinario> {
  int _seccion = 0;
  DateTime _fecha = soloDia(DateTime.now());

  Future<void> _elegirFecha() async {
    final hoy = soloDia(DateTime.now());
    final elegida = await showDatePicker(
      context: context,
      initialDate: _fecha,
      firstDate: hoy.subtract(const Duration(days: 90)),
      lastDate: hoy.add(const Duration(days: 90)),
    );
    if (elegida != null && mounted) {
      setState(() => _fecha = soloDia(elegida));
    }
  }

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
          Text(
            'Corte del ${formatoFecha(_fecha)}',
            style: const TextStyle(color: Colors.white70),
          ),
          TweenAnimationBuilder<double>(
            tween: Tween(end: widget.vet.corteDel(_fecha).toDouble()),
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
      child: Column(
        children: [
          Row(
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
            ],
          ),
          const SizedBox(height: 10),
          if (cita.atendida)
            const Text(
              'Atendida',
              style: TextStyle(color: verde, fontWeight: FontWeight.bold),
            )
          else
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: color),
                onPressed: () => setState(() => widget.vet.atender(cita.id)),
                icon: const Icon(Icons.check),
                label: const Text('Marcar como atendida'),
              ),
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

  Widget _citas() {
    final citas = widget.vet.citasDel(_fecha)..sort(_orden);
    final atendidas = citas.where((c) => c.atendida).length;
    final urgencias = citas.where((c) => c.urgencia && !c.atendida).length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        OutlinedButton.icon(
          onPressed: _elegirFecha,
          icon: const Icon(Icons.calendar_month),
          label: Text('Día: ${formatoFecha(_fecha)}'),
        ),
        const SizedBox(height: 12),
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
          'Pacientes del día',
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
                Text('No hay citas ese día'),
              ],
            ),
          ),
        for (final cita in citas) _tarjetaCita(cita),
      ],
    );
  }

  Widget _proximas() {
    final futuras = widget.vet.citasFuturas(DateTime.now());

    if (futuras.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.event_available, size: 72, color: Colors.black26),
            SizedBox(height: 12),
            Text('No hay citas para los siguientes días'),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (var i = 0; i < futuras.length; i++) ...[
          // El título del día solo va antes de su primera cita
          if (i == 0 || futuras[i].fecha != futuras[i - 1].fecha)
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 12),
              child: Text(
                formatoFecha(futuras[i].fecha),
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          _tarjetaCita(futuras[i]),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          ['Mi consultorio', 'Próximas citas', 'Servicios', 'Horario']
              [_seccion],
        ),
      ),
      body: switch (_seccion) {
        0 => _citas(),
        1 => _proximas(),
        2 => ServiciosVeterinario(vet: widget.vet),
        _ => HorarioVeterinario(vet: widget.vet),
      },
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        selectedIndex: _seccion,
        onDestinationSelected: (i) => setState(() => _seccion = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.event), label: 'Citas'),
          NavigationDestination(
            icon: Icon(Icons.upcoming),
            label: 'Próximas',
          ),
          NavigationDestination(
            icon: Icon(Icons.medical_services),
            label: 'Servicios',
          ),
          NavigationDestination(
            icon: Icon(Icons.schedule),
            label: 'Horario',
          ),
        ],
      ),
    );
  }
}
