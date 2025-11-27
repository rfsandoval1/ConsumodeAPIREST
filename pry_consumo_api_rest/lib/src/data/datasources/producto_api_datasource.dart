import 'dart:convert';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:http/http.dart' as http;
import 'base_datasources.dart';
import '../models/producto_model.dart';

class ProductoApiDatasource implements BaseDatasources {
  final String apiBase;
  final Duration timeout;

  ProductoApiDatasource({String? apiBaseUrl, Duration? timeoutDuration})
    : apiBase = apiBaseUrl ?? 'http://10.0.2.2:3000',
      timeout = timeoutDuration ?? const Duration(seconds: 10);

  String get baseUrl => '$apiBase/api/productos';

  Future<T> _handleResponse<T>(
    http.Response resp,
    T Function(dynamic json) onSuccess,
    List<int> okCodes,
  ) async {
    if (okCodes.contains(resp.statusCode)) {
      if (resp.body.isEmpty) return onSuccess(null);
      final decoded = json.decode(resp.body);
      return onSuccess(decoded);
    } else {
      String message = 'HTTP ${resp.statusCode}';
      try {
        final decoded = json.decode(resp.body);
        if (decoded is Map && decoded['error'] != null)
          message = decoded['error'].toString();
      } catch (_) {}
      throw Exception('Error en la API: $message');
    }
  }

  @override
  Future<List<ProductoModel>> fetchProductos() async {
    final url = Uri.parse(baseUrl);
    final resp = await http.get(url).timeout(timeout);
    return _handleResponse<List<ProductoModel>>(resp, (data) {
      if (data == null) return <ProductoModel>[];
      final List list = data as List;
      return list.map((e) => ProductoModel.fromJson(e)).toList();
    }, [200]);
  }

  @override
  Future<ProductoModel> createProducto(Map<String, dynamic> data) async {
    final uri = Uri.parse(baseUrl);
    final body = json.encode(data);

    debugPrint('POST -> $uri');
    debugPrint('Payload -> $body');

    final resp = await http
        .post(uri, headers: {"Content-Type": "application/json"}, body: body)
        .timeout(timeout);

    debugPrint('POST <- ${resp.statusCode}');
    debugPrint('Response body <- ${resp.body}');
    debugPrint('Response headers <- ${resp.headers}');

    if (resp.statusCode == 201 || resp.statusCode == 200) {
      if (resp.body.isNotEmpty) {
        return ProductoModel.fromJson(
          json.decode(resp.body) as Map<String, dynamic>,
        );
      }

      final location = resp.headers['location'];
      if (location != null && location.isNotEmpty) {
        final r2 = await http.get(Uri.parse(location)).timeout(timeout);
        if (r2.statusCode == 200 && r2.body.isNotEmpty) {
          return ProductoModel.fromJson(
            json.decode(r2.body) as Map<String, dynamic>,
          );
        }
      }

      final all = await fetchProductos();
      if (all.isNotEmpty) return all.last;

      throw Exception('Producto creado pero no se devolvió el recurso');
    }

    String message = 'HTTP ${resp.statusCode}';
    try {
      final decoded = json.decode(resp.body);
      if (decoded is Map && decoded['error'] != null)
        message = decoded['error'].toString();
    } catch (_) {}
    throw Exception('Error creando producto: $message');
  }

  @override
  Future<ProductoModel> fetchProducto(String id) async {
    final resp = await http.get(Uri.parse('$baseUrl/$id')).timeout(timeout);
    return _handleResponse<ProductoModel>(resp, (data) {
      return ProductoModel.fromJson(data as Map<String, dynamic>);
    }, [200]);
  }

  @override
  Future<ProductoModel> updateProducto(
    String id,
    Map<String, dynamic> data,
  ) async {
    final resp = await http
        .put(
          Uri.parse('$baseUrl/$id'),
          headers: {"Content-Type": "application/json"},
          body: json.encode(data),
        )
        .timeout(timeout);
    return _handleResponse<ProductoModel>(resp, (data) {
      return ProductoModel.fromJson(data as Map<String, dynamic>);
    }, [200]);
  }

  @override
  Future<void> deleteProducto(String id) async {
    final resp = await http.delete(Uri.parse('$baseUrl/$id')).timeout(timeout);
    return _handleResponse<void>(resp, (_data) => null, [200, 204]);
  }
}
