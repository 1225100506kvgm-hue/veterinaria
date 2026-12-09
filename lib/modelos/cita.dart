import 'tipo_servicio.dart';

class Cita {
  final int id;
  final String mascota;
  final String dueno;
  final DateTime fecha;
  final int inicio; // minutos desde las 00:00
  final List<TipoServicio> servicios;
  final bool urgencia;
  bool atendida = false;

  Cita({
    required this.id,
    required this.mascota,
    required this.dueno,
    required this.fecha,
    required this.inicio,
    required this.servicios,
    this.urgencia = false,
  });
}
