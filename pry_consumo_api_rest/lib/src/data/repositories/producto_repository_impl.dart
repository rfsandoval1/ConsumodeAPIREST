import '../../domain/entities/product_entity.dart';
import '../datasources/base_datasources.dart';
import 'base_repository.dart';

class ProductoRepositoryImpl implements BaseRepository {
  final BaseDatasources dataSource;

  ProductoRepositoryImpl(this.dataSource);

  @override
  Future<List<ProductoEntity>> getProductos() async {
    return dataSource.fetchProductos();
  }

  @override
  Future<ProductoEntity> getProducto(String id) async {
    final model = await dataSource.fetchProducto(id);
    return model;
  }

  @override
  Future<ProductoEntity> createProducto(Map<String, dynamic> data) async {
    final model = await dataSource.createProducto(data);
    return model;
  }

  @override
  Future<ProductoEntity> updateProducto(String id, Map<String, dynamic> data) async {
    final model = await dataSource.updateProducto(id, data);
    return model;
  }

  @override
  Future<void> deleteProducto(String id) async {
    await dataSource.deleteProducto(id);
  }
}