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

    dynamic categorias;

    if (data is List) {
      categorias = data;
    } else if (data is Map) {
      categorias = data['categorias'];
    }

    if (categorias is! List) {
      throw Exception(
        'Respuesta inválida al obtener las categorías.',
      );
    }

    return categorias.map<Categoria>((item) {
      return Categoria.fromJson(
        Map<String, dynamic>.from(item as Map),
      );
    }).where((categoria) {
      return categoria.estado == 'Activo';
    }).toList();
  }

  // ==========================================
  // OBTENER TODOS LOS PRODUCTOS
  // ==========================================

  static Future<List<MenuItem>> obtenerProductos({
    int? idCategoria,
  }) async {
    String endpoint = '/api/productos';

    if (idCategoria != null) {
      endpoint += '?categoria=$idCategoria';
    }

    final data = await ApiService.get(endpoint);

    dynamic productos;

    if (data is List) {
      productos = data;
    } else if (data is Map) {
      productos = data['productos'];
    }

    if (productos is! List) {
      throw Exception(
        'Respuesta inválida al obtener los productos.',
      );
    }

    final lista = productos.map<MenuItem>((item) {
      return MenuItem.fromJson(
        Map<String, dynamic>.from(item as Map),
      );
    }).toList();

    // Mostrar únicamente productos activos.
    // Filtrar por categoría aunque el backend
    // todavía no aplique ese filtro.

    return lista.where((producto) {
      if (!producto.activo) {
        return false;
      }

      if (idCategoria != null &&
          producto.idCategoria != idCategoria) {
        return false;
      }

      return true;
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

    dynamic producto;

    if (data is Map) {
      if (data.containsKey('producto')) {
        producto = data['producto'];
      } else {
        producto = data;
      }
    }

    if (producto is! Map) {
      throw Exception(
        'Respuesta inválida al consultar el producto.',
      );
    }

    final resultado = MenuItem.fromJson(
      Map<String, dynamic>.from(producto),
    );

    if (!resultado.activo) {
      throw Exception(
        'Este producto ya no está disponible.',
      );
    }

    return resultado;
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
    // La categoría 3 corresponde a los marinados.
    // No aparece en el menú principal, pero se
    // utiliza para personalizar los pedidos.

    return obtenerProductos(
      idCategoria: 3,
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