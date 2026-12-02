import 'articulo_inventario.dart';

class ElementoCarrito {
  final ArticuloInventario articulo;
  int cantidad;

  ElementoCarrito({required this.articulo, this.cantidad = 1});

  double get subtotal => articulo.precio * cantidad;
}
