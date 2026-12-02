import 'package:flutter/material.dart';

import '../../domain/models/articulo_inventario.dart';
import '../../domain/models/elemento_carrito.dart';
import 'monitor_sensores_view.dart';

/// Pantalla principal: catálogo de productos con carrito.
/// Desde el AppBar se accede al monitor de sensores (Actividad 4.1).
class CatalogoView extends StatefulWidget {
  const CatalogoView({super.key});

  @override
  State<CatalogoView> createState() => _CatalogoViewState();
}

class _CatalogoViewState extends State<CatalogoView> {
  String _categoriaSeleccionada = 'Todos';

  final List<ArticuloInventario> _inventario = [
    ArticuloInventario(
      id: 101,
      nombre: 'Laptop Pro',
      categoria: 'Electrónica',
      precio: 15499.99,
      urlImagen: 'https://picsum.photos/id/0/200/200',
      stock: 3,
    ),
    ArticuloInventario(
      id: 102,
      nombre: 'Silla Gamer',
      categoria: 'Hogar',
      precio: 3200.50,
      urlImagen: 'https://picsum.photos/id/1062/200/200',
      stock: 2,
    ),
    ArticuloInventario(
      id: 103,
      nombre: 'Mouse Óptico',
      categoria: 'Electrónica',
      precio: 450.00,
      urlImagen: 'https://picsum.photos/id/1060/200/200',
      stock: 0,
    ),
    ArticuloInventario(
      id: 104,
      nombre: 'Escritorio Madera',
      categoria: 'Hogar',
      precio: 2800.00,
      urlImagen: 'https://picsum.photos/id/1070/200/200',
      stock: 5,
    ),
  ];

  final List<ElementoCarrito> _carrito = [];

  List<String> get _categorias => [
    'Todos',
    ..._inventario.map((item) => item.categoria).toSet(),
  ];

  void _agregarAlCarrito(ArticuloInventario producto) {
    if (producto.stock <= 0) return;
    setState(() {
      producto.stock--;
      final index = _carrito.indexWhere((e) => e.articulo.id == producto.id);
      if (index != -1) {
        _carrito[index].cantidad++;
      } else {
        _carrito.add(ElementoCarrito(articulo: producto));
      }
    });
  }

  void _abrirMonitorSensores() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const MonitorSensoresView()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final productos = _categoriaSeleccionada == 'Todos'
        ? _inventario
        : _inventario
              .where((item) => item.categoria == _categoriaSeleccionada)
              .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Catálogo'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.sensors),
            tooltip: 'Monitor de sensores',
            onPressed: _abrirMonitorSensores,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFiltros(),
          const Divider(height: 1),
          Expanded(child: _buildCatalogo(productos)),
          const Divider(height: 1),
          _buildDesglose(),
        ],
      ),
    );
  }

  Widget _buildFiltros() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      child: Wrap(
        spacing: 8,
        alignment: WrapAlignment.center,
        children: _categorias.map((cat) {
          return ChoiceChip(
            label: Text(cat),
            selected: _categoriaSeleccionada == cat,
            onSelected: (selected) {
              if (selected) setState(() => _categoriaSeleccionada = cat);
            },
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCatalogo(List<ArticuloInventario> productos) {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 180,
        childAspectRatio: 0.65,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: productos.length,
      itemBuilder: (context, index) {
        final producto = productos[index];
        final tieneStock = producto.stock > 0;
        final colores = Theme.of(context).colorScheme;

        return Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Image.network(
                  producto.urlImagen,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => ColoredBox(
                    color: colores.surfaceContainerHighest,
                    child: const Icon(Icons.image_not_supported, size: 40),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      producto.nombre,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '\$${producto.precio.toStringAsFixed(2)}',
                      style: TextStyle(color: colores.primary),
                    ),
                    Text(
                      'Stock: ${producto.stock}',
                      style: TextStyle(
                        fontSize: 12,
                        color: tieneStock ? null : colores.error,
                      ),
                    ),
                    const SizedBox(height: 6),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: tieneStock
                            ? () => _agregarAlCarrito(producto)
                            : null,
                        child: Text(tieneStock ? 'Agregar' : 'Agotado'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDesglose() {
    final total = _carrito.fold<double>(0, (suma, e) => suma + e.subtotal);
    return Container(
      constraints: const BoxConstraints(maxHeight: 180),
      padding: const EdgeInsets.all(10),
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Carrito  •  Total: \$${total.toStringAsFixed(2)}',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: _carrito
                  .map(
                    (e) => ListTile(
                      dense: true,
                      title: Text('${e.cantidad} × ${e.articulo.nombre}'),
                      trailing: Text('\$${e.subtotal.toStringAsFixed(2)}'),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}
