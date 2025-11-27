class ProductoEntity {
  final String id;
  final String nombre;
  final String categoria;
  final double precio;
  final int stock;

  ProductoEntity({
    required this.id,
    required this.nombre,
    required this.categoria,
    required this.precio,
    required this.stock,
  });
}