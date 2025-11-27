import '../../domain/usecases/get_productos_usecase.dart';
import '../../domain/entities/product_entity.dart';
import 'base_viewmodel.dart';

class ProductoViewModel extends BaseViewModel {
  final GetProductosUseCase useCase;
  List<ProductoEntity> productos = [];

  ProductoViewModel(this.productos, this.useCase);

  Future<void> fetchProductos() async {
    setLoading(true);
    productos = await useCase();
    setLoading(false);
  }
}