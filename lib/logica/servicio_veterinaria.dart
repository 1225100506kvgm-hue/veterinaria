import '../modelos/bloqueo.dart';
import '../modelos/cita.dart';
import '../modelos/tipo_servicio.dart';
import 'resultado_atencion.dart';
import 'resultado_cancelacion.dart';
import 'resultado_cita.dart';
import 'resultado_servicio.dart';

/// La fecha sin la hora, para comparar días.
DateTime soloDia(DateTime fecha) =>
    DateTime(fecha.year, fecha.month, fecha.day);

class ServicioVeterinaria {
  static const int duracion = 30;
  static const int urgenciaDesde = 7 * 60;
  static const int urgenciaHasta = 22 * 60;

  int apertura = 9 * 60;
  int cierre = 18 * 60;

  final List<TipoServicio> catalogo = [
    TipoServicio.consulta,
    TipoServicio.vacuna,
    TipoServicio.bano,
    TipoServicio.desparasitacion,
  ];

  final List<Cita> citas = [];
  final List<Bloqueo> bloqueos = [];
  int _siguienteId = 1;
  int _siguienteBloqueo = 1;

  // ---------- Citas ----------

  /// Si no se indica la fecha, la cita es para hoy. Con [ahora] también se
  /// rechazan las horas que ya pasaron.
  ResultadoCita agendar(
    String mascota,
    String dueno,
    int inicio,
    List<TipoServicio> servicios, {
    bool urgencia = false,
    DateTime? fecha,
    DateTime? ahora,
  }) {
    if (_faltanDatos(mascota, dueno, servicios)) {
      return ResultadoCita.datosIncompletos;
    }

    final dia = soloDia(fecha ?? ahora ?? DateTime.now());
    final disponibilidad = _revisar(dia, inicio, urgencia, ahora);
    if (disponibilidad != ResultadoCita.agendada) return disponibilidad;

    citas.add(Cita(
      id: _siguienteId++,
      mascota: mascota,
      dueno: dueno,
      fecha: dia,
      inicio: inicio,
      servicios: List.of(servicios),
      urgencia: urgencia,
    ));
    return ResultadoCita.agendada;
  }

  /// Horas libres para una cita normal.
  List<int> horasDisponibles(DateTime fecha, {DateTime? ahora}) {
    final dia = soloDia(fecha);
    return [
      for (var m = apertura; m + duracion <= cierre; m += duracion)
        if (_revisar(dia, m, false, ahora) == ResultadoCita.agendada) m,
    ];
  }

  /// Horas que puede pedir una urgencia. Las que ya tiene otra urgencia sí
  /// salen: al pedirlas se ofrece la siguiente.
  List<int> horasUrgencia(DateTime fecha, {DateTime? ahora}) {
    final dia = soloDia(fecha);
    return [
      for (var m = urgenciaDesde; m < urgenciaHasta; m += duracion)
        if (!_estaCerrado(dia, m) &&
            !(ahora != null && _yaPaso(dia, m, ahora)))
          m,
    ];
  }

  /// Primera hora libre para una urgencia, de hora en hora después de
  /// [inicio]. Devuelve null si ya no queda ninguna ese día.
  int? siguienteHoraUrgencia(DateTime fecha, int inicio) {
    final dia = soloDia(fecha);
    for (var m = inicio + 60; m < urgenciaHasta; m += 60) {
      if (_revisar(dia, m, true, null) == ResultadoCita.agendada) return m;
    }
    return null;
  }

  List<Cita> citasDel(DateTime fecha) =>
      citas.where((c) => c.fecha == soloDia(fecha)).toList()
        ..sort(_porFechaYHora);

  /// Citas de los días siguientes a [hoy].
  List<Cita> citasFuturas(DateTime hoy) =>
      citas.where((c) => c.fecha.isAfter(soloDia(hoy))).toList()
        ..sort(_porFechaYHora);

  int calcularTotal(List<TipoServicio> servicios) {
    var total = servicios.fold(0, (suma, s) => suma + s.precio);
    final consultas = servicios.where((s) => s.clave == 'consulta');
    if (consultas.isNotEmpty && servicios.any((s) => s.clave == 'vacuna')) {
      total -= consultas.first.precio ~/ 2;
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

  /// Quita la cita y su hora vuelve a quedar libre.
  ResultadoCancelacion cancelar(int id) {
    final posicion = citas.indexWhere((c) => c.id == id);
    if (posicion == -1) return ResultadoCancelacion.citaNoExiste;
    if (citas[posicion].atendida) return ResultadoCancelacion.yaAtendida;

    citas.removeAt(posicion);
    return ResultadoCancelacion.cancelada;
  }

  int get corteDelDia => corteDel(DateTime.now());

  int corteDel(DateTime fecha) {
    var corte = 0;
    for (final cita in citasDel(fecha).where((c) => c.atendida)) {
      corte += calcularTotal(cita.servicios);
      if (cita.urgencia) corte += 150;
    }
    return corte;
  }

  // ---------- Servicios ----------

  ResultadoServicio agregarServicio(String nombre, int precio) {
    final limpio = nombre.trim();
    if (limpio.isEmpty) return ResultadoServicio.nombreVacio;
    if (_existe(limpio)) return ResultadoServicio.nombreRepetido;
    if (precio <= 0) return ResultadoServicio.precioInvalido;

    catalogo.add(TipoServicio(limpio, precio));
    return ResultadoServicio.guardado;
  }

  /// Las citas ya agendadas conservan el nombre y precio que tenían.
  ResultadoServicio modificarServicio(
    String actual,
    String nombre,
    int precio,
  ) {
    final posicion = catalogo.indexWhere((s) => s.nombre == actual);
    if (posicion == -1) return ResultadoServicio.noExiste;
    final limpio = nombre.trim();
    if (limpio.isEmpty) return ResultadoServicio.nombreVacio;
    if (_existe(limpio, excepto: posicion)) {
      return ResultadoServicio.nombreRepetido;
    }
    if (precio <= 0) return ResultadoServicio.precioInvalido;

    catalogo[posicion] =
        TipoServicio(limpio, precio, catalogo[posicion].clave);
    return ResultadoServicio.guardado;
  }

  bool eliminarServicio(String nombre) {
    final antes = catalogo.length;
    catalogo.removeWhere((s) => s.nombre == nombre);
    return catalogo.length < antes;
  }

  // ---------- Horario ----------

  bool configurarHorario(int nuevaApertura, int nuevoCierre) {
    if (nuevaApertura >= nuevoCierre) return false;
    apertura = nuevaApertura;
    cierre = nuevoCierre;
    return true;
  }

  bool bloquear(DateTime fecha, int inicio, int fin) {
    if (inicio >= fin) return false;
    bloqueos.add(Bloqueo(
      id: _siguienteBloqueo++,
      fecha: soloDia(fecha),
      inicio: inicio,
      fin: fin,
    ));
    return true;
  }

  void desbloquear(int id) => bloqueos.removeWhere((b) => b.id == id);

  // ---------- Reglas ----------

  /// Devuelve [ResultadoCita.agendada] cuando se puede agendar.
  /// Una urgencia entra fuera de horario y sobre citas normales, pero no
  /// sobre otra urgencia ni en horas que el veterinario cerró.
  ResultadoCita _revisar(
    DateTime dia,
    int inicio,
    bool urgencia,
    DateTime? ahora,
  ) {
    if (ahora != null && _yaPaso(dia, inicio, ahora)) {
      return ResultadoCita.fechaPasada;
    }
    if (_estaCerrado(dia, inicio)) return ResultadoCita.horarioCerrado;
    if (urgencia) {
      return _seEmpalma(dia, inicio, soloUrgencias: true)
          ? ResultadoCita.urgenciaOcupada
          : ResultadoCita.agendada;
    }
    if (_estaFueraDeHorario(inicio)) return ResultadoCita.fueraDeHorario;
    if (_seEmpalma(dia, inicio)) return ResultadoCita.horarioOcupado;
    return ResultadoCita.agendada;
  }

  bool _faltanDatos(
          String mascota, String dueno, List<TipoServicio> servicios) =>
      mascota.trim().isEmpty || dueno.trim().isEmpty || servicios.isEmpty;

  bool _existe(String nombre, {int excepto = -1}) {
    for (var i = 0; i < catalogo.length; i++) {
      if (i != excepto &&
          catalogo[i].nombre.toLowerCase() == nombre.toLowerCase()) {
        return true;
      }
    }
    return false;
  }

  int _porFechaYHora(Cita a, Cita b) {
    final porFecha = a.fecha.compareTo(b.fecha);
    return porFecha != 0 ? porFecha : a.inicio.compareTo(b.inicio);
  }

  bool _yaPaso(DateTime dia, int inicio, DateTime ahora) {
    final hoy = soloDia(ahora);
    if (dia.isBefore(hoy)) return true;
    return dia == hoy && inicio < ahora.hour * 60 + ahora.minute;
  }

  bool _estaFueraDeHorario(int inicio) =>
      inicio < apertura || inicio + duracion > cierre;

  bool _estaCerrado(DateTime dia, int inicio) => bloqueos.any(
      (b) => b.fecha == dia && inicio < b.fin && inicio + duracion > b.inicio);

  bool _seEmpalma(DateTime dia, int inicio, {bool soloUrgencias = false}) =>
      citas.any((c) =>
          c.fecha == dia &&
          (!soloUrgencias || c.urgencia) &&
          (inicio - c.inicio).abs() < duracion);
}
