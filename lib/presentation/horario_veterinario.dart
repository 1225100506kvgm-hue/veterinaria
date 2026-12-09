import 'package:flutter/material.dart';

import '../logica/servicio_veterinaria.dart';
import 'formato.dart';
import 'tema.dart';

/// El veterinario define su horario y cierra horas de fechas específicas.
class HorarioVeterinario extends StatefulWidget {
  final ServicioVeterinaria vet;

  const HorarioVeterinario({super.key, required this.vet});

  @override
  State<HorarioVeterinario> createState() => _HorarioVeterinarioState();
}

class _HorarioVeterinarioState extends State<HorarioVeterinario> {
  DateTime _fecha = soloDia(DateTime.now());
  bool _todoElDia = false;
  late int _desde = widget.vet.apertura;
  late int _hasta = widget.vet.cierre;

  void _avisar(String texto) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(texto), behavior: SnackBarBehavior.floating),
      );
  }

  void _cambiarHorario(int apertura, int cierre) {
    if (!widget.vet.configurarHorario(apertura, cierre)) {
      _avisar('La apertura debe ser antes del cierre');
      return;
    }
    setState(() {
      _desde = apertura;
      _hasta = cierre;
    });
  }

  Future<void> _elegirFecha() async {
    final hoy = soloDia(DateTime.now());
    final elegida = await showDatePicker(
      context: context,
      initialDate: _fecha,
      firstDate: hoy,
      lastDate: hoy.add(const Duration(days: 90)),
    );
    if (elegida != null && mounted) {
      setState(() => _fecha = soloDia(elegida));
    }
  }

  void _cerrar() {
    final desde = _todoElDia ? 0 : _desde;
    final hasta = _todoElDia ? 24 * 60 : _hasta;
    if (!widget.vet.bloquear(_fecha, desde, hasta)) {
      _avisar('La hora inicial debe ser antes de la final');
      return;
    }
    final yaAgendadas = widget.vet
        .citasDel(_fecha)
        .where((c) => c.inicio < hasta && c.inicio + ServicioVeterinaria.duracion > desde)
        .length;
    setState(() {});
    _avisar(
      yaAgendadas == 0
          ? 'Horario cerrado'
          : 'Cerrado. Ojo: ya había $yaAgendadas cita(s), se mantienen',
    );
  }

  Widget _hora(String etiqueta, int valor, ValueChanged<int> alCambiar) {
    return Row(
      children: [
        Text(etiqueta),
        const Spacer(),
        DropdownButton<int>(
          value: valor,
          items: [
            for (var m = 6 * 60; m <= 23 * 60; m += 30)
              DropdownMenuItem(value: m, child: Text(formatoHora(m))),
          ],
          onChanged: (m) => alCambiar(m!),
        ),
      ],
    );
  }

  Widget _titulo(String texto) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(
          texto,
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final vet = widget.vet;
    final hoy = soloDia(DateTime.now());
    final cerrados = vet.bloqueos
        .where((b) => !b.fecha.isBefore(hoy))
        .toList()
      ..sort((a, b) => a.fecha.compareTo(b.fecha));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _titulo('Horario de servicio'),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: caja(),
          child: Column(
            children: [
              _hora(
                'Abre',
                vet.apertura,
                (m) => _cambiarHorario(m, vet.cierre),
              ),
              _hora(
                'Cierra',
                vet.cierre,
                (m) => _cambiarHorario(vet.apertura, m),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _titulo('Cerrar horas'),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: caja(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OutlinedButton.icon(
                onPressed: _elegirFecha,
                icon: const Icon(Icons.calendar_month),
                label: Text('Fecha: ${formatoFecha(_fecha)}'),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Todo el día'),
                value: _todoElDia,
                onChanged: (v) => setState(() => _todoElDia = v),
              ),
              if (!_todoElDia) ...[
                _hora('Desde', _desde, (m) => setState(() => _desde = m)),
                _hora('Hasta', _hasta, (m) => setState(() => _hasta = m)),
              ],
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: _cerrar,
                icon: const Icon(Icons.lock),
                label: const Text('Cerrar'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        for (final b in cerrados)
          Container(
            key: ValueKey(b.id),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: caja(),
            child: ListTile(
              leading: const Icon(Icons.lock, color: verde),
              title: Text(formatoFecha(b.fecha)),
              subtitle: Text(
                b.inicio == 0 && b.fin == 24 * 60
                    ? 'Todo el día'
                    : '${formatoHora(b.inicio)} - ${formatoHora(b.fin)}',
              ),
              trailing: TextButton(
                onPressed: () => setState(() => vet.desbloquear(b.id)),
                child: const Text('Abrir'),
              ),
            ),
          ),
      ],
    );
  }
}
