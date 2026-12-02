import 'dart:async';
import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

class MonitorSensoresView extends StatefulWidget {
  const MonitorSensoresView({super.key, this.eventos});

  final Stream<UserAccelerometerEvent>? eventos;

  @override
  State<MonitorSensoresView> createState() => _MonitorSensoresViewState();
}

class _MonitorSensoresViewState extends State<MonitorSensoresView> {
  static const _umbral = 1.2;
  static const _rojo = Color(0xFFFF525B);
  static const _verde = Color(0xFF65E6A3);
  StreamSubscription<UserAccelerometerEvent>? _suscripcion;
  AudioPlayer? _audio;
  Timer? _reposo;
  DateTime? _ultimaAlerta;
  bool _movimiento = false;
  bool _recibioDatos = false;
  bool _sonido = true;
  String? _error;
  double _x = 0, _y = 0, _z = 0, _intensidad = 0;
  int _episodios = 0;

  @override
  void initState() {
    super.initState();
    _suscripcion =
        (widget.eventos ??
                userAccelerometerEventStream(
                  samplingPeriod: SensorInterval.uiInterval,
                ))
            .listen(
              _actualizar,
              onError: (Object error) {
                if (!mounted) return;
                _reposo?.cancel();
                setState(() {
                  _error = 'No se puede leer el sensor de movimiento en este dispositivo.';
                  _movimiento = false;
                });
              },
              cancelOnError: true,
            );
  }

  void _actualizar(UserAccelerometerEvent evento) {
    if (!mounted) return;
    final intensidad = math.sqrt(
      evento.x * evento.x + evento.y * evento.y + evento.z * evento.z,
    );
    setState(() {
      _recibioDatos = true;
      _x = evento.x;
      _y = evento.y;
      _z = evento.z;
      _intensidad = intensidad;
      if (intensidad >= _umbral) {
        if (!_movimiento) _episodios++;
        _movimiento = true;
      }
    });
    if (intensidad >= _umbral) {
      // Cada nueva lectura de movimiento retrasa la vuelta a reposo.
      _reposo?.cancel();
      _reposo = Timer(const Duration(milliseconds: 800), () {
        if (mounted) setState(() => _movimiento = false);
      });
    }
    if (intensidad > 15 && _sonido) unawaited(_reproducirAlerta());
  }

  Future<void> _reproducirAlerta() async {
    final ahora = DateTime.now();
    if (_ultimaAlerta != null &&
        ahora.difference(_ultimaAlerta!) < const Duration(milliseconds: 1500)) {
      return;
    }
    _ultimaAlerta = ahora;
    try {
      final audio = _audio ??= AudioPlayer();
      await audio.stop();
      if (mounted && _sonido) {
        await audio.play(AssetSource('audio/alerta_sacudida.mp3'));
      }
    } catch (error) {
      debugPrint('No se pudo reproducir la alerta: $error');
    }
  }

  @override
  void dispose() {
    _suscripcion?.cancel();
    _reposo?.cancel();
    _audio?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disponible = _recibioDatos && _error == null;
    final color = !disponible
        ? const Color(0xFFADB8C7)
        : _movimiento
        ? _rojo
        : _verde;
    final estado = _error != null
        ? 'SIN SENSOR'
        : !_recibioDatos
        ? 'CONECTANDO'
        : _movimiento
        ? 'EN MOVIMIENTO'
        : 'QUIETO';
    return Scaffold(
      backgroundColor: const Color(0xFF101619),
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0.6, -0.5),
            radius: 1.3,
            colors: [color.withValues(alpha: 0.13), const Color(0xFF101619)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 26,
                  vertical: 24,
                ),
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(Icons.sensors, color: color),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'PULSO',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 5,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: _sonido
                            ? 'Silenciar alertas'
                            : 'Activar alertas',
                        onPressed: () {
                          setState(() => _sonido = !_sonido);
                          if (!_sonido) _audio?.stop();
                        },
                        icon: Icon(
                          _sonido
                              ? Icons.volume_up_outlined
                              : Icons.volume_off_outlined,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 42),
                  const Text(
                    'MONITOR DE MOVIMIENTO',
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 11,
                      letterSpacing: 2.6,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Cada movimiento,\nen tiempo real.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      height: 1.12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -1.2,
                    ),
                  ),
                  const SizedBox(height: 36),
                  AnimatedContainer(
                    key: const ValueKey('panel-estado'),
                    duration: const Duration(milliseconds: 300),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 30,
                    ),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(32),
                      border: Border.all(color: color.withValues(alpha: 0.5)),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 146,
                          height: 146,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: color.withValues(alpha: 0.2),
                              width: 16,
                            ),
                          ),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: color,
                            ),
                            child: Icon(
                              !disponible
                                  ? Icons.sensors_off
                                  : _movimiento
                                  ? Icons.vibration_rounded
                                  : Icons.check_rounded,
                              color: const Color(0xFF101619),
                              size: 62,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          estado,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: color,
                            fontSize: 26,
                            letterSpacing: 1.2,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _error ??
                              (!disponible
                                  ? 'Esperando la primera lectura del sensor…'
                                  : _movimiento
                                  ? 'El dispositivo se está moviendo.'
                                  : 'El dispositivo está en reposo.'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white70,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'ACELERACIÓN LINEAL',
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 11,
                          letterSpacing: 1.6,
                        ),
                      ),
                      Text(
                        '${_intensidad.toStringAsFixed(2)} m/s²',
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _Eje(nombre: 'X', valor: _x, color: color),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _Eje(nombre: 'Y', valor: _y, color: color),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _Eje(nombre: 'Z', valor: _z, color: color),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Icon(Icons.timeline_rounded, color: color, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Movimientos detectados: $_episodios',
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Mueve el teléfono para ver el cambio de estado.\nAl dejarlo quieto, el indicador volverá a verde.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Eje extends StatelessWidget {
  const _Eje({required this.nombre, required this.valor, required this.color});
  final String nombre;
  final double valor;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.04),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: Colors.white10),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'EJE $nombre',
          style: const TextStyle(
            color: Colors.white54,
            fontSize: 10,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 12),
        FittedBox(
          child: Text(
            valor.toStringAsFixed(2),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: (valor.abs() / 15).clamp(0.0, 1.0),
            minHeight: 4,
            color: color,
            backgroundColor: Colors.white10,
          ),
        ),
      ],
    ),
  );
}
