import '../../domain/entities/product_entity.dart';

abstract class BaseRepository {
  Future<List<ProductoEntity>> getProductos();
  Future<ProductoEntity> getProducto(String id);
  Future<ProductoEntity> createProducto(Map<String, dynamic> data);
  Future<ProductoEntity> updateProducto(String id, Map<String, dynamic> data);
  Future<void> deleteProducto(String id);
}