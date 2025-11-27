import '../entities/product_entity.dart';
import '../../data/repositories/base_repository.dart';

class GetProductosUseCase {
  final BaseRepository repository;

  GetProductosUseCase(this.repository);

  Future<List<ProductoEntity>> call() {
    return repository.getProductos();
  }
}