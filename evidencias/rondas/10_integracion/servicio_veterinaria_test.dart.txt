import 'package:veterinaria/logica/resultado_atencion.dart';
import 'package:veterinaria/logica/resultado_cita.dart';
import 'package:veterinaria/logica/servicio_veterinaria.dart';
import 'package:veterinaria/modelos/tipo_servicio.dart';
import 'package:flutter_test/flutter_test.dart';

int hora(int h, [int m = 0]) => h * 60 + m;

void main() {
  test('R1: agendar una cita la guarda', () {
    final vet = ServicioVeterinaria();

    final resultado =
        vet.agendar('Firulais', 'Ana', hora(10), [TipoServicio.consulta]);

    expect(resultado, ResultadoCita.agendada);
    expect(vet.citas.length, 1);
  });

  test('R2: no se agenda sin nombre de mascota o de dueno', () {
    final vet = ServicioVeterinaria();

    expect(vet.agendar('  ', 'Ana', hora(10), [TipoServicio.consulta]),
        ResultadoCita.datosIncompletos);
    expect(vet.agendar('Firulais', '', hora(10), [TipoServicio.consulta]),
        ResultadoCita.datosIncompletos);
    expect(vet.citas, isEmpty);
  });

  test('R2: no se agenda sin servicios', () {
    final vet = ServicioVeterinaria();

    final resultado = vet.agendar('Firulais', 'Ana', hora(10), []);

    expect(resultado, ResultadoCita.datosIncompletos);
  });

  test('R3: no se agenda antes de abrir', () {
    final vet = ServicioVeterinaria();

    final resultado =
        vet.agendar('Firulais', 'Ana', hora(8), [TipoServicio.consulta]);

    expect(resultado, ResultadoCita.fueraDeHorario);
  });

  test('R3: la cita no puede terminar despues del cierre', () {
    final vet = ServicioVeterinaria();

    final resultado =
        vet.agendar('Firulais', 'Ana', hora(17, 45), [TipoServicio.consulta]);

    expect(resultado, ResultadoCita.fueraDeHorario);
  });

  test('R4: dos citas no se pueden empalmar', () {
    final vet = ServicioVeterinaria();
    vet.agendar('Firulais', 'Ana', hora(10), [TipoServicio.consulta]);

    final resultado =
        vet.agendar('Michi', 'Luis', hora(10, 15), [TipoServicio.bano]);

    expect(resultado, ResultadoCita.horarioOcupado);
    expect(vet.citas.length, 1);
  });

  test('R5: el total es la suma de los servicios', () {
    final vet = ServicioVeterinaria();

    final total = vet.calcularTotal(
        [TipoServicio.bano, TipoServicio.desparasitacion]);

    expect(total, 280);
  });

  test('R6: con vacuna la consulta cuesta la mitad', () {
    final vet = ServicioVeterinaria();

    final total =
        vet.calcularTotal([TipoServicio.consulta, TipoServicio.vacuna]);

    expect(total, 250);
  });

  test('R7: atender una cita la marca como atendida', () {
    final vet = ServicioVeterinaria();
    vet.agendar('Firulais', 'Ana', hora(10), [TipoServicio.consulta]);

    expect(vet.atender(1), ResultadoAtencion.atendida);
    expect(vet.citas.first.atendida, true);
  });

  test('R7: no se atiende una cita que no existe', () {
    final vet = ServicioVeterinaria();

    expect(vet.atender(99), ResultadoAtencion.citaNoExiste);
  });

  test('R7: una cita no se atiende dos veces', () {
    final vet = ServicioVeterinaria();
    vet.agendar('Firulais', 'Ana', hora(10), [TipoServicio.consulta]);
    vet.atender(1);

    expect(vet.atender(1), ResultadoAtencion.yaAtendida);
  });

  test('R8: una urgencia entra aunque no haya horario', () {
    final vet = ServicioVeterinaria();

    final resultado = vet.agendar(
        'Rocky', 'Eva', hora(20), [TipoServicio.consulta],
        urgencia: true);

    expect(resultado, ResultadoCita.agendada);
  });

  test('R8: el corte suma las atendidas y el cargo de urgencia', () {
    final vet = ServicioVeterinaria();
    vet.agendar('Firulais', 'Ana', hora(10), [TipoServicio.bano]);
    vet.agendar('Rocky', 'Eva', hora(11), [TipoServicio.consulta],
        urgencia: true);

    vet.atender(2);

    expect(vet.corteDelDia, 350);
  });

  test('Integracion: un dia en la veterinaria', () {
    final vet = ServicioVeterinaria();

    expect(
        vet.agendar('Firulais', 'Ana', hora(10),
            [TipoServicio.consulta, TipoServicio.vacuna]),
        ResultadoCita.agendada);
    expect(vet.agendar('Michi', 'Luis', hora(10, 15), [TipoServicio.bano]),
        ResultadoCita.horarioOcupado);
    expect(vet.agendar('Michi', 'Luis', hora(10, 30), [TipoServicio.bano]),
        ResultadoCita.agendada);
    expect(
        vet.agendar('Rocky', 'Eva', hora(20), [TipoServicio.consulta],
            urgencia: true),
        ResultadoCita.agendada);

    expect(vet.atender(1), ResultadoAtencion.atendida);
    expect(vet.atender(3), ResultadoAtencion.atendida);
    expect(vet.atender(1), ResultadoAtencion.yaAtendida);

    expect(vet.citas.length, 3);
    expect(vet.corteDelDia, 600);
  });
}
