import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DetalleOrdenScreen extends StatefulWidget {
  const DetalleOrdenScreen({super.key, required this.ordenId});
  final String ordenId;

  @override
  State<DetalleOrdenScreen> createState() => _DetalleOrdenScreenState();
}

class _DetalleOrdenScreenState extends State<DetalleOrdenScreen> {
  Map<String, dynamic>? _orden;
  bool _loading = true;
  String? _error;
  double? _distanciaM;
  bool _ubicando = false;
  bool _accionando = false;
  final _notas = TextEditingController();
  XFile? _fotoAntes;
  XFile? _fotoDespues;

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
      final data = await Supabase.instance.client
          .from('ordenes')
          .select('*, plantas(*)')
          .eq('id', widget.ordenId)
          .single();
      setState(() => _orden = Map<String, dynamic>.from(data));
      await _actualizarDistancia();
    } catch (_) {
      setState(() => _error = 'No se pudo cargar la orden.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<bool> _pedirPermisoUbicacion() async {
    var permiso = await Geolocator.checkPermission();
    if (permiso == LocationPermission.denied) {
      permiso = await Geolocator.requestPermission();
    }
    if (permiso == LocationPermission.denied || permiso == LocationPermission.deniedForever) {
      setState(() => _error = 'Activa el permiso de ubicación para registrar la llegada.');
      return false;
    }
    final servicio = await Geolocator.isLocationServiceEnabled();
    if (!servicio) {
      setState(() => _error = 'Activa el GPS del teléfono.');
      return false;
    }
    return true;
  }

  Future<void> _actualizarDistancia() async {
    final planta = _orden?['plantas'] as Map<String, dynamic>?;
    if (planta == null) return;
    setState(() => _ubicando = true);
    try {
      if (!await _pedirPermisoUbicacion()) return;
      final pos = await Geolocator.getCurrentPosition(locationSettings: const LocationSettings(accuracy: LocationAccuracy.high));
      final d = Geolocator.distanceBetween(
        pos.latitude,
        pos.longitude,
        (planta['latitud'] as num).toDouble(),
        (planta['longitud'] as num).toDouble(),
      );
      setState(() => _distanciaM = d);
    } catch (_) {
      setState(() => _error = 'No se pudo obtener tu ubicación. Reintenta.');
    } finally {
      if (mounted) setState(() => _ubicando = false);
    }
  }

  Future<void> _checkIn() async {
    final planta = _orden?['plantas'] as Map<String, dynamic>?;
    if (planta == null || _distanciaM == null) return;
    final radio = (planta['geocerca_metros'] as num?)?.toDouble() ?? 150;
    if (_distanciaM! > radio) return;

    setState(() => _accionando = true);
    try {
      final pos = await Geolocator.getCurrentPosition();
      await Supabase.instance.client.from('ordenes').update({
        'estado': 'EN_SITIO',
        'hora_llegada': DateTime.now().toUtc().toIso8601String(),
        'lat_llegada': pos.latitude,
        'lng_llegada': pos.longitude,
      }).eq('id', widget.ordenId);
      await _cargar();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Llegada registrada')));
      }
    } catch (_) {
      setState(() => _error = 'No se pudo registrar la llegada. Revisa la red e intenta de nuevo.');
    } finally {
      if (mounted) setState(() => _accionando = false);
    }
  }

  Future<void> _tomarFoto(String etiqueta) async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.camera, imageQuality: 70, maxWidth: 1600);
    if (file == null) return;
    setState(() {
      if (etiqueta == 'Antes') {
        _fotoAntes = file;
      } else {
        _fotoDespues = file;
      }
    });
  }

  Future<Uint8List> _comprimir(XFile file) async {
    final bytes = await file.readAsBytes();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return bytes;
    final resized = img.copyResize(decoded, width: min(1280, decoded.width));
    return Uint8List.fromList(img.encodeJpg(resized, quality: 70));
  }

  Future<void> _cerrar() async {
    if (_fotoAntes == null || _fotoDespues == null) {
      setState(() => _error = 'Toma las fotos Antes y Después.');
      return;
    }
    if (_notas.text.trim().isEmpty) {
      setState(() => _error = 'Escribe las notas del trabajo.');
      return;
    }

    setState(() {
      _accionando = true;
      _error = null;
    });

    try {
      final client = Supabase.instance.client;
      final uid = client.auth.currentUser!.id;

      for (final entry in [
        ('Antes', _fotoAntes!),
        ('Despues', _fotoDespues!),
      ]) {
        final etiqueta = entry.$1;
        final file = entry.$2;
        final bytes = await _comprimir(file);
        final path = '$uid/${widget.ordenId}/${etiqueta}_${DateTime.now().millisecondsSinceEpoch}.jpg';
        await client.storage.from('evidencias').uploadBinary(
              path,
              bytes,
              fileOptions: const FileOptions(contentType: 'image/jpeg', upsert: true),
            );
        await client.from('evidencias').insert({
          'orden_id': widget.ordenId,
          'etiqueta': etiqueta,
          'storage_path': path,
        });
      }

      await client.from('ordenes').update({
        'estado': 'COMPLETADA',
        'hora_cierre': DateTime.now().toUtc().toIso8601String(),
        'notas': _notas.text.trim(),
      }).eq('id', widget.ordenId);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Orden cerrada')));
        Navigator.of(context).pop();
      }
    } catch (_) {
      setState(() => _error = 'No se pudo cerrar la orden. Revisa la red e intenta de nuevo.');
    } finally {
      if (mounted) setState(() => _accionando = false);
    }
  }

  @override
  void dispose() {
    _notas.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final o = _orden;
    if (o == null) {
      return Scaffold(appBar: AppBar(), body: Center(child: Text(_error ?? 'Sin datos')));
    }
    final planta = o['plantas'] as Map<String, dynamic>;
    final radio = (planta['geocerca_metros'] as num?)?.toDouble() ?? 150;
    final dentro = _distanciaM != null && _distanciaM! <= radio;
    final estado = o['estado'] as String;

    return Scaffold(
      appBar: AppBar(title: Text(o['folio'] as String? ?? 'Orden')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_error != null)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              color: Colors.red.shade50,
              child: Text(_error!, style: TextStyle(color: Colors.red.shade800)),
            ),
          Text(planta['nombre'] as String, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(planta['direccion'] as String? ?? '', style: const TextStyle(color: Colors.black54)),
          const SizedBox(height: 12),
          Text(o['descripcion'] as String? ?? ''),
          const SizedBox(height: 12),
          if (o['clima_disponible'] == true)
            Text(
              'Clima: máx ${o['clima_temp_max']} °C · mín ${o['clima_temp_min']} °C · lluvia ${o['clima_prob_lluvia']}%',
              style: const TextStyle(fontWeight: FontWeight.w600),
            )
          else
            const Text('Pronóstico no disponible', style: TextStyle(color: Colors.black54)),
          const SizedBox(height: 20),
          if (estado == 'ASIGNADA') ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      _ubicando
                          ? 'Obteniendo ubicación…'
                          : _distanciaM == null
                              ? 'Distancia desconocida'
                              : 'Estás a ${_distanciaM!.round()} m de la planta',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton(onPressed: _ubicando ? null : _actualizarDistancia, child: const Text('Actualizar distancia')),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: (!_accionando && dentro) ? _checkIn : null,
                      child: Text(dentro ? 'Registrar llegada' : 'Fuera de geocerca (≤ ${radio.round()} m)'),
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (estado == 'EN_SITIO') ...[
            const Text('Evidencias', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _accionando ? null : () => _tomarFoto('Antes'),
              child: Text(_fotoAntes == null ? 'Tomar foto ANTES' : 'Foto ANTES lista ✓'),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _accionando ? null : () => _tomarFoto('Despues'),
              child: Text(_fotoDespues == null ? 'Tomar foto DESPUÉS' : 'Foto DESPUÉS lista ✓'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notas,
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'Notas del trabajo'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFC45C26)),
              onPressed: _accionando ? null : _cerrar,
              child: Text(_accionando ? 'Cerrando…' : 'Cerrar orden'),
            ),
          ],
          if (estado == 'COMPLETADA')
            const Text('Esta orden ya está completada y no se puede editar.'),
        ],
      ),
    );
  }
}
