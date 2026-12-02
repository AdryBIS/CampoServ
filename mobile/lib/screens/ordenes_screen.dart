import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'detalle_orden_screen.dart';

class OrdenesScreen extends StatefulWidget {
  const OrdenesScreen({super.key});

  @override
  State<OrdenesScreen> createState() => _OrdenesScreenState();
}

class _OrdenesScreenState extends State<OrdenesScreen> {
  List<Map<String, dynamic>> _ordenes = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final uid = Supabase.instance.client.auth.currentUser!.id;
      final data = await Supabase.instance.client
          .from('ordenes')
          .select('*, plantas(nombre, direccion, latitud, longitud, geocerca_metros)')
          .eq('tecnico_id', uid)
          .inFilter('estado', ['ASIGNADA', 'EN_SITIO'])
          .order('fecha_programada');
      setState(() => _ordenes = List<Map<String, dynamic>>.from(data));
    } catch (_) {
      setState(() => _error = 'No se pudieron cargar las órdenes. Desliza para reintentar.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _salir() async {
    await Supabase.instance.client.auth.signOut();
  }

  Color _colorEstado(String estado) {
    switch (estado) {
      case 'ASIGNADA':
        return Colors.blue.shade700;
      case 'EN_SITIO':
        return Colors.orange.shade800;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('dd/MM/yyyy');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis órdenes'),
        actions: [
          IconButton(onPressed: _salir, icon: const Icon(Icons.logout), tooltip: 'Salir'),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _cargar,
        child: _loading
            ? ListView(children: const [SizedBox(height: 120), Center(child: CircularProgressIndicator())])
            : _error != null
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(_error!, style: const TextStyle(color: Colors.red)),
                      ),
                    ],
                  )
                : _ordenes.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: const [
                          SizedBox(height: 80),
                          Center(child: Text('No tienes órdenes abiertas.')),
                          SizedBox(height: 8),
                          Center(child: Text('Desliza hacia abajo para actualizar.', style: TextStyle(color: Colors.black54))),
                        ],
                      )
                    : ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(16),
                        itemCount: _ordenes.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, i) {
                          final o = _ordenes[i];
                          final planta = o['plantas'] as Map<String, dynamic>?;
                          final fecha = DateTime.tryParse('${o['fecha_programada']}');
                          return Material(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () async {
                                await Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => DetalleOrdenScreen(ordenId: o['id'] as String),
                                  ),
                                );
                                _cargar();
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            o['folio'] as String? ?? '',
                                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                                          ),
                                        ),
                                        Text(
                                          (o['estado'] as String).replaceAll('_', ' '),
                                          style: TextStyle(
                                            color: _colorEstado(o['estado'] as String),
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(planta?['nombre'] as String? ?? 'Planta', style: const TextStyle(fontSize: 15)),
                                    Text(
                                      fecha != null ? fmt.format(fecha) : '',
                                      style: const TextStyle(color: Colors.black54),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
      ),
    );
  }
}
