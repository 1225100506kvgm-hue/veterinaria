class TipoServicio {
  static const consulta = TipoServicio('Consulta', 200, 'consulta');
  static const vacuna = TipoServicio('Vacuna', 150, 'vacuna');
  static const bano = TipoServicio('Baño', 180, 'bano');
  static const desparasitacion =
      TipoServicio('Desparasitación', 100, 'desparasitacion');

  final String nombre;
  final int precio; // pesos

  /// No cambia aunque se renombre; con ella se aplica el descuento.
  final String clave;

  const TipoServicio(this.nombre, this.precio, [this.clave = '']);
}
