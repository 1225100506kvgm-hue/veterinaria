/// Horas de un día en las que el veterinario no recibe citas.
class Bloqueo {
  final int id;
  final DateTime fecha;
  final int inicio; // minutos desde las 00:00
  final int fin;

  const Bloqueo({
    required this.id,
    required this.fecha,
    required this.inicio,
    required this.fin,
  });
}
