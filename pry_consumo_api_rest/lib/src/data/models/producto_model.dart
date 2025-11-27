import '../../domain/entities/product_entity.dart';

class ProductoModel extends ProductoEntity {
  ProductoModel({
    required super.id,
    required super.nombre,
    required super.precio,
    required super.stock,
    required super.categoria
  });

  factory ProductoModel.fromJson(Map<String, dynamic> json) {
    // El backend puede devolver _id (Mongo) o id; normalizamos.
    final rawId = json['_id'] ?? json['id'];
    final id = rawId != null ? rawId.toString() : '';
    final nombre = json['nombre']?.toString() ?? '';
    // precio puede venir como int o double o string; normalizamos a double
    final precioRaw = json['precio'];
    final double precio = precioRaw is num ? precioRaw.toDouble() : double.tryParse(precioRaw?.toString() ?? '') ?? 0.0;
    // stock puede venir como int o string; normalizamos a int
    final stockRaw = json['stock'];
    final int stock = stockRaw is num ? stockRaw.toInt() : int.tryParse(stockRaw?.toString() ?? '') ?? 0;
    final categoria = json['categoria']?.toString() ?? '';

    return ProductoModel(
      id: id,
      nombre: nombre,
      precio: precio,
      stock: stock,
      categoria: categoria,
    );
  }
}