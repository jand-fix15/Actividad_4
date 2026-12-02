# Actividad 4.1 — Sensores y multimedia en Flutter

App de catálogo (`CatalogoView`) con un monitor de acelerómetro
(`MonitorSensoresView`) que detecta sacudidas (> 15.0 m/s² en cualquier eje),
reproduce `assets/audio/alerta_sacudida.mp3` con un cooldown de 1.5 s y libera
el sensor y el reproductor en `dispose()`.

## Estructura
```
assets/audio/alerta_sacudida.mp3
lib/
  main.dart
  domain/models/            # ArticuloInventario, ElementoCarrito
  presentation/views/
    catalogo_view.dart      # pantalla principal (botón de sensores en el AppBar)
    monitor_sensores_view.dart
```

## Demostración
- Teléfono físico: abrir el monitor (icono de sensores en el AppBar) y agitar.
- Emulador Android: `...` → Extended Controls → Virtual sensors → mover el
  modelo 3D rápido. También existe el botón **Probar audio**.
