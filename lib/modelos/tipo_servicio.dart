enum TipoServicio {
  consulta('Consulta', 200),
  vacuna('Vacuna', 150),
  bano('Baño', 180),
  desparasitacion('Desparasitación', 100);

  final String nombre;
  final int precio; // pesos

  const TipoServicio(this.nombre, this.precio);
}
