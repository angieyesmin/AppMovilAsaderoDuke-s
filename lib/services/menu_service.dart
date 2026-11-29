import '../models/categoria.dart';
import '../models/menu_item.dart';
import 'api_service.dart';

class MenuService {
  // ==========================================
  // OBTENER TODAS LAS CATEGORÍAS
  // ==========================================

  static Future<List<Categoria>> obtenerCategorias() async {
    final data = await ApiService.get(
      '/api/categorias',
    );

    if (data is! List) {
      throw Exception(
        'Respuesta inválida al obtener las categorías.',
      );
    }

    return data.map<Categoria>((item) {
      return Categoria.fromJson(
        Map<String, dynamic>.from(item as Map),
      );
    }).toList();
  }

  // ==========================================
  // OBTENER TODOS LOS PRODUCTOS
  // ==========================================

  static Future<List<MenuItem>> obtenerProductos({
    int? idCategoria,
  }) async {
    String endpoint = '/api/productos';

    // Filtrar productos por categoría.
    if (idCategoria != null) {
      endpoint += '?categoria=$idCategoria';
    }

    final data = await ApiService.get(endpoint);

    if (data is! List) {
      throw Exception(
        'Respuesta inválida al obtener los productos.',
      );
    }

    return data.map<MenuItem>((item) {
      return MenuItem.fromJson(
        Map<String, dynamic>.from(item as Map),
      );
    }).toList();
  }

  // ==========================================
  // OBTENER PRODUCTO POR ID
  // ==========================================

  static Future<MenuItem> obtenerProductoPorId(
    int idProducto,
  ) async {
    final data = await ApiService.get(
      '/api/productos/$idProducto',
    );

    if (data is! Map<String, dynamic>) {
      throw Exception(
        'Respuesta inválida al consultar el producto.',
      );
    }

    return MenuItem.fromJson(data);
  }

  // ==========================================
  // OBTENER PRODUCTOS POR NOMBRE DE CATEGORÍA
  // ==========================================

  static Future<List<MenuItem>> obtenerProductosPorCategoria(
    String nombreCategoria,
  ) async {
    final categorias = await obtenerCategorias();

    final nombreBuscado =
        nombreCategoria.trim().toLowerCase();

    for (final categoria in categorias) {
      if (categoria.nombre.trim().toLowerCase() ==
          nombreBuscado) {
        return obtenerProductos(
          idCategoria: categoria.idCategoria,
        );
      }
    }

    return <MenuItem>[];
  }

  // ==========================================
  // OBTENER POLLOS ASADOS
  // ==========================================

  static Future<List<MenuItem>> obtenerPollos() {
    return obtenerProductosPorCategoria(
      'Pollos Asados',
    );
  }

  // ==========================================
  // OBTENER COSTILLAS
  // ==========================================

  static Future<List<MenuItem>> obtenerCostillas() {
    return obtenerProductosPorCategoria(
      'Costillas a la Leña',
    );
  }

  // ==========================================
  // OBTENER MARINADOS
  // ==========================================

  static Future<List<MenuItem>> obtenerMarinados() {
    return obtenerProductosPorCategoria(
      'Marinados de la Casa',
    );
  }

  // ==========================================
  // OBTENER GUARNICIONES
  // ==========================================

  static Future<List<MenuItem>> obtenerGuarniciones() {
    return obtenerProductosPorCategoria(
      'Guarniciones y Extras',
    );
  }

  // ==========================================
  // OBTENER BEBIDAS
  // ==========================================

  static Future<List<MenuItem>> obtenerBebidas() {
    return obtenerProductosPorCategoria(
      'Refrescos y Bebidas',
    );
  }

  // ==========================================
  // OBTENER COMBOS Y ESPECIALES
  // ==========================================

  static Future<List<MenuItem>> obtenerEspeciales() {
    return obtenerProductosPorCategoria(
      'Especial Domingo',
    );
  }
}