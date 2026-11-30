import '../models/categoria.dart';
import '../models/menu_item.dart';
import 'api_service.dart';

class MenuService {
  static Future<List<Categoria>> obtenerCategorias() async {
    final data = await ApiService.get('/api/categorias');

    final dynamic categorias =
        data is List ? data : data is Map ? data['categorias'] : null;

    if (categorias is! List) {
      throw Exception('Respuesta inválida al obtener las categorías.');
    }

    return categorias.map<Categoria>((item) {
      return Categoria.fromJson(
        Map<String, dynamic>.from(item as Map),
      );
    }).where((categoria) {
      return categoria.estado == 'Activo';
    }).toList();
  }

  static Future<List<MenuItem>> obtenerProductos({
    int? idCategoria,
    bool incluirInactivos = false,
  }) async {
    String endpoint = '/api/productos';

    if (idCategoria != null) {
      endpoint += '?categoria=$idCategoria';
    }

    final data = await ApiService.get(endpoint);

    final dynamic productos =
        data is List ? data : data is Map ? data['productos'] : null;

    if (productos is! List) {
      throw Exception('Respuesta inválida al obtener los productos.');
    }

    final lista = productos.map<MenuItem>((item) {
      return MenuItem.fromJson(
        Map<String, dynamic>.from(item as Map),
      );
    }).toList();

    return lista.where((producto) {
      if (!incluirInactivos && !producto.activo) {
        return false;
      }

      if (idCategoria != null &&
          producto.idCategoria != idCategoria) {
        return false;
      }

      return true;
    }).toList();
  }

  static Future<MenuItem> obtenerProductoPorId(
    int idProducto, {
    bool incluirInactivos = false,
  }) async {
    final data = await ApiService.get(
      '/api/productos/$idProducto',
    );

    dynamic producto;

    if (data is Map) {
      producto = data.containsKey('producto')
          ? data['producto']
          : data;
    }

    if (producto is! Map) {
      throw Exception('Respuesta inválida al consultar el producto.');
    }

    final resultado = MenuItem.fromJson(
      Map<String, dynamic>.from(producto),
    );

    if (!incluirInactivos && !resultado.activo) {
      throw Exception('Este producto ya no está disponible.');
    }

    return resultado;
  }

  static Future<List<MenuItem>> obtenerProductosPorCategoria(
    String nombreCategoria, {
    bool incluirInactivos = false,
  }) async {
    final categorias = await obtenerCategorias();

    final nombreBuscado =
        nombreCategoria.trim().toLowerCase();

    for (final categoria in categorias) {
      if (categoria.nombre.trim().toLowerCase() ==
          nombreBuscado) {
        return obtenerProductos(
          idCategoria: categoria.idCategoria,
          incluirInactivos: incluirInactivos,
        );
      }
    }

    return <MenuItem>[];
  }

  static Future<List<MenuItem>> obtenerPollos({
    bool incluirInactivos = false,
  }) {
    return obtenerProductosPorCategoria(
      'Pollos Asados',
      incluirInactivos: incluirInactivos,
    );
  }

  static Future<List<MenuItem>> obtenerCostillas({
    bool incluirInactivos = false,
  }) {
    return obtenerProductosPorCategoria(
      'Costillas a la Leña',
      incluirInactivos: incluirInactivos,
    );
  }

  static Future<List<MenuItem>> obtenerMarinados() {
    return obtenerProductos(idCategoria: 3);
  }

  static Future<List<MenuItem>> obtenerGuarniciones({
    bool incluirInactivos = false,
  }) {
    return obtenerProductosPorCategoria(
      'Guarniciones y Extras',
      incluirInactivos: incluirInactivos,
    );
  }

  static Future<List<MenuItem>> obtenerBebidas({
    bool incluirInactivos = false,
  }) {
    return obtenerProductosPorCategoria(
      'Refrescos y Bebidas',
      incluirInactivos: incluirInactivos,
    );
  }

  static Future<List<MenuItem>> obtenerEspeciales({
    bool incluirInactivos = false,
  }) {
    return obtenerProductosPorCategoria(
      'Especial Domingo',
      incluirInactivos: incluirInactivos,
    );
  }
}