import '../modelos/cita.dart';
import '../modelos/tipo_servicio.dart';
import 'resultado_atencion.dart';
import 'resultado_cita.dart';

class ServicioVeterinaria {
  static const int apertura = 9 * 60;
  static const int cierre = 18 * 60;
  static const int duracion = 30;

  final List<Cita> citas = [];
  int _siguienteId = 1;

  ResultadoCita agendar(
    String mascota,
    String dueno,
    int inicio,
    List<TipoServicio> servicios, {
    bool urgencia = false,
  }) {
    if (_faltanDatos(mascota, dueno, servicios)) {
      return ResultadoCita.datosIncompletos;
    }
    if (!urgencia) {
      if (_estaFueraDeHorario(inicio)) return ResultadoCita.fueraDeHorario;
      if (_seEmpalma(inicio)) return ResultadoCita.horarioOcupado;
    }

    citas.add(Cita(
      id: _siguienteId++,
      mascota: mascota,
      dueno: dueno,
      inicio: inicio,
      servicios: servicios,
      urgencia: urgencia,
    ));
    return ResultadoCita.agendada;
  }

  int calcularTotal(List<TipoServicio> servicios) {
    var total = servicios.fold(0, (suma, s) => suma + s.precio);
    if (servicios.contains(TipoServicio.vacuna) &&
        servicios.contains(TipoServicio.consulta)) {
      total -= TipoServicio.consulta.precio ~/ 2;
    }
    return total;
  }

  ResultadoAtencion atender(int id) {
    final posicion = citas.indexWhere((c) => c.id == id);
    if (posicion == -1) return ResultadoAtencion.citaNoExiste;

    final cita = citas[posicion];
    if (cita.atendida) return ResultadoAtencion.yaAtendida;

    cita.atendida = true;
    return ResultadoAtencion.atendida;
  }

  int get corteDelDia {
    var corte = 0;
    for (final cita in citas.where((c) => c.atendida)) {
      corte += calcularTotal(cita.servicios);
      if (cita.urgencia) corte += 150;
    }
    return corte;
  }

  bool _faltanDatos(
          String mascota, String dueno, List<TipoServicio> servicios) =>
      mascota.trim().isEmpty || dueno.trim().isEmpty || servicios.isEmpty;

  bool _estaFueraDeHorario(int inicio) =>
      inicio < apertura || inicio + duracion > cierre;

  bool _seEmpalma(int inicio) =>
      citas.any((c) => (inicio - c.inicio).abs() < duracion);
}
