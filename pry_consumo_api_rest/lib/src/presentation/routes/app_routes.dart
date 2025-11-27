import 'package:flutter/widgets.dart';

import '../view/home_page.dart';
import '../../data/repositories/producto_repository_impl.dart';

class AppRoutes {
  static const String home = '/';

  /// Devuelve un mapa de rutas que inyecta el [repository] donde sea necesario.
  static Map<String, WidgetBuilder> routes(ProductoRepositoryImpl repository) {
    return {
      home: (context) => HomePage(repository: repository),
    };
  }
}
