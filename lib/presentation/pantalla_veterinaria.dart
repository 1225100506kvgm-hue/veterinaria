import 'package:flutter/material.dart';

import '../logica/resultado_cita.dart';
import '../logica/servicio_veterinaria.dart';
import '../modelos/tipo_servicio.dart';
import 'formato.dart';
import 'tema.dart';

/// Perfil de dueño: agenda citas y ve solo las de sus mascotas.
class PantallaDueno extends StatefulWidget {
  final ServicioVeterinaria vet;

  const PantallaDueno({super.key, required this.vet});

  @override
  State<PantallaDueno> createState() => _PantallaDuenoState();
}

class _PantallaDuenoState extends State<PantallaDueno> {
  static const _iconos = {
    TipoServicio.consulta: Icons.medical_services,
    TipoServicio.vacuna: Icons.vaccines,
    TipoServicio.bano: Icons.shower,
    TipoServicio.desparasitacion: Icons.medication,
  };

  final _nombre = TextEditingController();
  final _mascota = TextEditingController();
  final Set<TipoServicio> _elegidos = {};
  String? _dueno;
  int? _inicio;
  bool _urgencia = false;
  int _seccion = 0;

  @override
  void dispose() {
    _nombre.dispose();
    _mascota.dispose();
    super.dispose();
  }

  void _avisar(String texto) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(texto), behavior: SnackBarBehavior.floating),
      );
  }

  /// Solo para pintar los botones; la regla la valida el servicio.
  bool _estaLibre(int inicio) {
    if (_urgencia) return true;
    return !widget.vet.citas.any(
      (c) => (inicio - c.inicio).abs() < ServicioVeterinaria.duracion,
    );
  }

  void _entrar() {
    final nombre = _nombre.text.trim();
    if (nombre.isEmpty) {
      _avisar('Escribe tu nombre');
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _dueno = nombre);
  }

  void _agendar() {
    FocusManager.instance.primaryFocus?.unfocus();
    final inicio = _inicio!;
    final resultado = widget.vet.agendar(
      _mascota.text.trim(),
      _dueno!,
      inicio,
      _elegidos.toList(),
      urgencia: _urgencia,
    );
    if (resultado != ResultadoCita.agendada) {
      _avisar(switch (resultado) {
        ResultadoCita.datosIncompletos => 'Falta la mascota o el servicio',
        ResultadoCita.fueraDeHorario => 'Se atiende de 09:00 a 18:00',
        _ => 'Ese horario ya está ocupado',
      });
      return;
    }
    setState(() {
      _mascota.clear();
      _elegidos.clear();
      _inicio = null;
      _urgencia = false;
      _seccion = 1;
    });
    _avisar('¡Listo! Los esperamos a las ${formatoHora(inicio)}');
  }

  @override
  Widget build(BuildContext context) {
    if (_dueno == null) return _bienvenida();

    return Scaffold(
      appBar: AppBar(title: Text('Hola, $_dueno')),
      body: _seccion == 0 ? _reserva() : _misCitas(),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_seccion == 0) _resumen(),
          NavigationBar(
            backgroundColor: Colors.white,
            selectedIndex: _seccion,
            onDestinationSelected: (i) => setState(() => _seccion = i),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.add_circle_outline),
                label: 'Agendar',
              ),
              NavigationDestination(
                icon: Icon(Icons.event),
                label: 'Mis citas',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _bienvenida() {
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const CircleAvatar(
            radius: 48,
            backgroundColor: verdeClaro,
            child: Icon(Icons.person, size: 52, color: verde),
          ),
          const SizedBox(height: 24),
          const Text(
            '¿Cómo te llamas?',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _nombre,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(hintText: 'Tu nombre'),
            onSubmitted: (_) => _entrar(),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _entrar, child: const Text('Continuar')),
        ],
      ),
    );
  }

  Widget _titulo(String texto) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(
          texto,
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),
      );

  Widget _reserva() {
    // Las urgencias se reciben aunque sea fuera del horario normal
    final desde = _urgencia ? 7 * 60 : ServicioVeterinaria.apertura;
    final hasta = _urgencia ? 22 * 60 : ServicioVeterinaria.cierre;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _titulo('Tu mascota'),
        TextField(
          controller: _mascota,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            hintText: '¿Cómo se llama?',
            prefixIcon: Icon(Icons.pets, color: verde),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 24),
        _titulo('¿Qué necesita?'),
        LayoutBuilder(
          builder: (context, limites) => Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final s in TipoServicio.values)
                SizedBox(
                  width: (limites.maxWidth - 12) / 2,
                  child: _tarjetaServicio(s),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          decoration: caja(borde: _urgencia ? coral : null),
          child: SwitchListTile(
            secondary: const Icon(Icons.emergency, color: coral),
            title: const Text('Es una urgencia'),
            subtitle: const Text('Cargo extra de \$150'),
            activeThumbColor: coral,
            value: _urgencia,
            onChanged: (v) => setState(() {
              _urgencia = v;
              _inicio = null;
            }),
          ),
        ),
        const SizedBox(height: 24),
        _titulo('Elige la hora'),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (var m = desde; m < hasta; m += ServicioVeterinaria.duracion)
              ChoiceChip(
                label: Text(formatoHora(m)),
                showCheckmark: false,
                selectedColor: verde,
                labelStyle: TextStyle(
                  color: _inicio == m ? Colors.white : null,
                ),
                selected: _inicio == m,
                onSelected: _estaLibre(m)
                    ? (_) => setState(() => _inicio = m)
                    : null,
              ),
          ],
        ),
      ],
    );
  }

  Widget _tarjetaServicio(TipoServicio servicio) {
    final elegido = _elegidos.contains(servicio);
    return GestureDetector(
      onTap: () => setState(() {
        if (!_elegidos.remove(servicio)) _elegidos.add(servicio);
      }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(16),
        decoration: caja(borde: elegido ? verde : null),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(_iconos[servicio], color: verde, size: 30),
                const Spacer(),
                Icon(
                  elegido ? Icons.check_circle : Icons.circle_outlined,
                  color: elegido ? verde : Colors.black26,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              servicio.nombre,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              '\$${servicio.precio}',
              style: const TextStyle(fontSize: 18, color: verde),
            ),
          ],
        ),
      ),
    );
  }

  Widget _resumen() {
    final listo = _mascota.text.trim().isNotEmpty &&
        _elegidos.isNotEmpty &&
        _inicio != null;
    final conDescuento = _elegidos.contains(TipoServicio.vacuna) &&
        _elegidos.contains(TipoServicio.consulta);
    final total = widget.vet.calcularTotal(_elegidos.toList()) +
        (_urgencia ? 150 : 0);

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '\$$total',
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  conDescuento
                      ? 'Consulta a mitad de precio'
                      : listo
                          ? 'A las ${formatoHora(_inicio!)}'
                          : 'Completa los datos',
                  style: const TextStyle(color: textoSuave),
                ),
              ],
            ),
          ),
          FilledButton(
            onPressed: listo ? _agendar : null,
            child: const Text('Agendar'),
          ),
        ],
      ),
    );
  }

  Widget _misCitas() {
    final mias = widget.vet.citas
        .where((c) => c.dueno.toLowerCase() == _dueno!.toLowerCase())
        .toList()
      ..sort((a, b) => a.inicio.compareTo(b.inicio));

    if (mias.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.pets, size: 72, color: Colors.black26),
            SizedBox(height: 12),
            Text('Todavía no tienes citas'),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final cita in mias)
          Container(
            key: ValueKey(cita.id),
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: caja(borde: cita.urgencia ? coral : null),
            child: Row(
              children: [
                Text(
                  formatoHora(cita.inicio),
                  style: const TextStyle(
                    fontSize: 22,
                    color: verde,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cita.mascota,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        cita.servicios.map((s) => s.nombre).join(', '),
                        style: const TextStyle(color: textoSuave),
                      ),
                    ],
                  ),
                ),
                Text(
                  cita.atendida ? 'Atendida' : 'Pendiente',
                  style: TextStyle(color: cita.atendida ? verde : textoSuave),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
