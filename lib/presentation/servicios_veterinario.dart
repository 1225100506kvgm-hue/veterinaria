import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../logica/resultado_servicio.dart';
import '../logica/servicio_veterinaria.dart';
import '../modelos/tipo_servicio.dart';
import 'tema.dart';

/// El veterinario agrega, modifica y elimina servicios.
class ServiciosVeterinario extends StatefulWidget {
  final ServicioVeterinaria vet;

  const ServiciosVeterinario({super.key, required this.vet});

  @override
  State<ServiciosVeterinario> createState() => _ServiciosVeterinarioState();
}

class _ServiciosVeterinarioState extends State<ServiciosVeterinario> {
  void _avisar(String texto) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(texto), behavior: SnackBarBehavior.floating),
      );
  }

  String _mensaje(ResultadoServicio resultado) => switch (resultado) {
        ResultadoServicio.guardado => 'Guardado',
        ResultadoServicio.nombreVacio => 'Escribe el nombre',
        ResultadoServicio.nombreRepetido => 'Ese servicio ya existe',
        ResultadoServicio.precioInvalido => 'Escribe un precio mayor a 0',
        ResultadoServicio.noExiste => 'Ese servicio ya no existe',
      };

  /// Sin [servicio] es uno nuevo.
  Future<void> _formulario([TipoServicio? servicio]) async {
    var nombre = servicio?.nombre ?? '';
    var precio = servicio == null ? '' : '${servicio.precio}';

    final guardar = await showDialog<bool>(
      context: context,
      builder: (dialogo) => AlertDialog(
        title: Text(
          servicio == null ? 'Nuevo servicio' : 'Modificar servicio',
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                initialValue: nombre,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Nombre'),
                onChanged: (v) => nombre = v,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: precio,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Precio',
                  prefixText: '\$ ',
                ),
                onChanged: (v) => precio = v,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogo, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogo, true),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    if (guardar != true || !mounted) return;

    final valor = int.tryParse(precio) ?? 0;
    final resultado = servicio == null
        ? widget.vet.agregarServicio(nombre, valor)
        : widget.vet.modificarServicio(servicio.nombre, nombre, valor);
    setState(() {});
    _avisar(_mensaje(resultado));
  }

  Future<void> _eliminar(TipoServicio servicio) async {
    final seguro = await showDialog<bool>(
      context: context,
      builder: (dialogo) => AlertDialog(
        title: Text('¿Eliminar ${servicio.nombre}?'),
        content: const Text('Las citas ya agendadas no cambian.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogo, false),
            child: const Text('No'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogo, true),
            child: const Text('Sí, eliminar'),
          ),
        ],
      ),
    );
    if (seguro != true || !mounted) return;

    setState(() => widget.vet.eliminarServicio(servicio.nombre));
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        FilledButton.icon(
          onPressed: _formulario,
          icon: const Icon(Icons.add),
          label: const Text('Agregar servicio'),
        ),
        const SizedBox(height: 16),
        for (final s in widget.vet.catalogo)
          Container(
            key: ValueKey(s.nombre),
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
            decoration: caja(),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    s.nombre,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  '\$${s.precio}',
                  style: const TextStyle(fontSize: 18, color: verde),
                ),
                IconButton(
                  tooltip: 'Modificar',
                  onPressed: () => _formulario(s),
                  icon: const Icon(Icons.edit),
                ),
                IconButton(
                  tooltip: 'Eliminar',
                  onPressed: () => _eliminar(s),
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
