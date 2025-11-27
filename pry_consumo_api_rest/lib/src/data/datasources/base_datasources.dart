import '../models/producto_model.dart';

abstract class BaseDatasources {
  Future<List<ProductoModel>> fetchProductos();
  Future<ProductoModel> fetchProducto(String id);
  Future<ProductoModel> createProducto(Map<String, dynamic> data);
  Future<ProductoModel> updateProducto(String id, Map<String, dynamic> data);
  Future<void> deleteProducto(String id);
}