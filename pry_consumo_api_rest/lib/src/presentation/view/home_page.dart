import 'package:flutter/material.dart';

import '../../data/repositories/producto_repository_impl.dart';
import '../../domain/entities/product_entity.dart';

class HomePage extends StatefulWidget {
  final ProductoRepositoryImpl repository;

  const HomePage({Key? key, required this.repository}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<ProductoEntity> _productos = [];
  bool _isLoading = true;
  int? _selectedIndex;

  @override
  void initState() {
    super.initState();
    _loadProductos();
  }

  Future<void> _loadProductos() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final items = await widget.repository.getProductos();
      if (!mounted) return;
      setState(() {
        _productos.clear();
        _productos.addAll(items);
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error cargando productos: $e')));
    } finally {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  Future<void> _onDelete() async {
    if (_selectedIndex == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Seleccione un producto antes de eliminar'),
        ),
      );
      return;
    }

    final id = _productos[_selectedIndex!].id;
    try {
      await widget.repository.deleteProducto(id);
      if (!mounted) return;
      setState(() {
        _productos.removeAt(_selectedIndex!);
        _selectedIndex = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Producto eliminado')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error eliminando producto: $e')));
    }
  }

  Future<void> _onAdd() async {
    final producto = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) {
        final nombreCtl = TextEditingController();
        final precioCtl = TextEditingController();
        final stockCtl = TextEditingController();
        final categoriaCtl = TextEditingController();

        return AlertDialog(
          title: const Text('Agregar producto'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nombreCtl,
                  decoration: const InputDecoration(labelText: 'Nombre'),
                ),
                TextField(
                  controller: precioCtl,
                  decoration: const InputDecoration(labelText: 'Precio'),
                  keyboardType: TextInputType.number,
                ),
                TextField(
                  controller: stockCtl,
                  decoration: const InputDecoration(labelText: 'Stock'),
                  keyboardType: TextInputType.number,
                ),
                TextField(
                  controller: categoriaCtl,
                  decoration: const InputDecoration(labelText: 'Categoria'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                final nombre = nombreCtl.text.trim();
                final precio = double.tryParse(precioCtl.text) ?? 0.0;
                final stock = int.tryParse(stockCtl.text) ?? 0;
                final categoria = categoriaCtl.text.trim();

                if (nombre.isEmpty) return;

                Navigator.of(context).pop({
                  'nombre': nombre,
                  'precio': precio,
                  'stock': stock,
                  'categoria': categoria.isEmpty ? 'General' : categoria,
                });
              },
              child: const Text('Agregar'),
            ),
          ],
        );
      },
    );

    if (producto != null) {
      try {
        await widget.repository.createProducto(producto);
        // Recargar la lista desde la API para asegurar consistencia.
        await _loadProductos();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Producto agregado')));
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error agregando producto: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Productos'),
        actions: [
          IconButton(
            tooltip: 'Eliminar',
            icon: const Icon(Icons.delete_forever),
            onPressed: _onDelete,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadProductos,
              child: ListView.builder(
                itemCount: _productos.length,
                itemBuilder: (context, index) {
                  final p = _productos[index];
                  final selected = _selectedIndex == index;
                  return ListTile(
                    selected: selected,
                    leading: CircleAvatar(
                      child: Text(p.nombre.isNotEmpty ? p.nombre[0] : '?'),
                    ),
                    title: Text(p.nombre),
                    subtitle: Text(
                      '${p.categoria} • S/ ${p.precio.toStringAsFixed(2)} • stock: ${p.stock}',
                    ),
                    onTap: () => setState(
                      () => _selectedIndex = selected ? null : index,
                    ),
                  );
                },
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _onAdd,
        tooltip: 'Agregar',
        child: const Icon(Icons.add),
      ),
    );
  }
}
