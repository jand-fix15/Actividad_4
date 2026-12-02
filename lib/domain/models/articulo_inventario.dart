class ArticuloInventario {
  final int id;
  final String nombre;
  final String categoria;
  final double precio;
  final String urlImagen;
  int stock;

  ArticuloInventario({
    required this.id,
    required this.nombre,
    required this.categoria,
    required this.precio,
    required this.urlImagen,
    required this.stock,
  });
}
