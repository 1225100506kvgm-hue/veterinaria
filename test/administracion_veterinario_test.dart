import 'package:veterinaria/logica/resultado_cancelacion.dart';
import 'package:veterinaria/logica/resultado_cita.dart';
import 'package:veterinaria/logica/resultado_servicio.dart';
import 'package:veterinaria/logica/servicio_veterinaria.dart';
import 'package:veterinaria/modelos/tipo_servicio.dart';
import 'package:flutter_test/flutter_test.dart';

final lunes = DateTime(2027, 1, 11);
final martes = DateTime(2027, 1, 12);

int hora(int h, [int m = 0]) => h * 60 + m;

ResultadoCita agendar(
  ServicioVeterinaria vet,
  String mascota,
  int inicio, {
  DateTime? fecha,
  bool urgencia = false,
}) =>
    vet.agendar(mascota, 'Ana', inicio, [TipoServicio.consulta],
        fecha: fecha ?? lunes, urgencia: urgencia);

void main() {
  test('R10: la misma hora se puede usar en dias distintos', () {
    final vet = ServicioVeterinaria();
    agendar(vet, 'Firulais', hora(10));

    expect(agendar(vet, 'Michi', hora(10), fecha: martes),
        ResultadoCita.agendada);
    expect(vet.citasFuturas(lunes).length, 1);
  });

  test('R11: solo la primera urgencia obtiene la hora', () {
    final vet = ServicioVeterinaria();
    agendar(vet, 'Rocky', hora(11), urgencia: true);

    final resultado = agendar(vet, 'Michi', hora(11), urgencia: true);

    expect(resultado, ResultadoCita.urgenciaOcupada);
    expect(vet.citas.length, 1);
  });

  test('R11: se ofrece la siguiente hora libre', () {
    final vet = ServicioVeterinaria();
    agendar(vet, 'Rocky', hora(11), urgencia: true);

    expect(vet.siguienteHoraUrgencia(lunes, hora(11)), hora(12));

    agendar(vet, 'Max', hora(12), urgencia: true);
    expect(vet.siguienteHoraUrgencia(lunes, hora(11)), hora(13));
  });

  test('R12: el veterinario agrega un servicio', () {
    final vet = ServicioVeterinaria();

    expect(vet.agregarServicio('Corte de uñas', 80),
        ResultadoServicio.guardado);
    expect(vet.catalogo.length, 5);
    expect(vet.agregarServicio(' vacuna ', 80),
        ResultadoServicio.nombreRepetido);
  });

  test('R13: el veterinario modifica un servicio', () {
    final vet = ServicioVeterinaria();

    final resultado =
        vet.modificarServicio('Consulta', 'Consulta general', 300);

    expect(resultado, ResultadoServicio.guardado);
    final consulta = vet.catalogo.first;
    expect(consulta.nombre, 'Consulta general');
    expect(vet.calcularTotal([consulta, TipoServicio.vacuna]), 300);
  });

  test('R13: el veterinario elimina un servicio', () {
    final vet = ServicioVeterinaria();

    expect(vet.eliminarServicio('Baño'), isTrue);
    expect(vet.catalogo.length, 3);
  });

  test('R14: el veterinario cambia su horario', () {
    final vet = ServicioVeterinaria();

    expect(vet.configurarHorario(hora(8), hora(14)), isTrue);

    expect(agendar(vet, 'Firulais', hora(8)), ResultadoCita.agendada);
    expect(agendar(vet, 'Michi', hora(15)), ResultadoCita.fueraDeHorario);
  });

  test('R15: en una hora cerrada no entran ni urgencias', () {
    final vet = ServicioVeterinaria();
    vet.bloquear(lunes, hora(14), hora(16));

    expect(agendar(vet, 'Firulais', hora(15)), ResultadoCita.horarioCerrado);
    expect(agendar(vet, 'Rocky', hora(15), urgencia: true),
        ResultadoCita.horarioCerrado);
  });

  test('R16: al cancelar una cita su hora queda libre', () {
    final vet = ServicioVeterinaria();
    agendar(vet, 'Firulais', hora(10));

    final resultado = vet.cancelar(vet.citas.first.id);

    expect(resultado, ResultadoCancelacion.cancelada);
    expect(agendar(vet, 'Michi', hora(10)), ResultadoCita.agendada);
  });

  test('R16: una cita atendida no se puede cancelar', () {
    final vet = ServicioVeterinaria();
    agendar(vet, 'Firulais', hora(10));
    vet.atender(vet.citas.first.id);

    expect(vet.cancelar(vet.citas.first.id), ResultadoCancelacion.yaAtendida);
    expect(vet.citas.length, 1);
  });
}
