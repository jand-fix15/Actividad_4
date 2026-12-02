import 'dart:async';

import 'package:actividad_4u3/presentation/views/monitor_sensores_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sensors_plus/sensors_plus.dart';

void main() {
  testWidgets('cambia de verde a rojo y espera a que termine el movimiento', (
    tester,
  ) async {
    final eventos = StreamController<UserAccelerometerEvent>();
    addTearDown(eventos.close);
    await tester.pumpWidget(
      MaterialApp(home: MonitorSensoresView(eventos: eventos.stream)),
    );
    expect(find.text('CONECTANDO'), findsOneWidget);

    void emitir(double x) =>
        eventos.add(UserAccelerometerEvent(x, 0, 0, DateTime.now()));
    emitir(0.05);
    await tester.pump();
    expect(find.text('QUIETO'), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('QUIETO')).style!.color,
      const Color(0xFF65E6A3),
    );
    emitir(2);
    await tester.pump();
    expect(find.text('EN MOVIMIENTO'), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('EN MOVIMIENTO')).style!.color,
      const Color(0xFFFF525B),
    );
    await tester.pump(const Duration(milliseconds: 600));
    emitir(2);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('EN MOVIMIENTO'), findsOneWidget);
    emitir(0);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('QUIETO'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -350));
    await tester.pumpAndSettle();
    expect(find.text('Movimientos detectados: 1'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('no muestra quieto si el sensor falla', (tester) async {
    final eventos = StreamController<UserAccelerometerEvent>();
    addTearDown(eventos.close);
    await tester.pumpWidget(
      MaterialApp(home: MonitorSensoresView(eventos: eventos.stream)),
    );
    eventos.addError(StateError('sin sensor'));
    await tester.pump();
    expect(find.text('SIN SENSOR'), findsOneWidget);
    expect(find.text('QUIETO'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });
}
