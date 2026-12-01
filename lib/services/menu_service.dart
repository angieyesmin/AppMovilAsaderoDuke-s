
import '../models/categoria.dart';
import '../models/menu_item.dart';
import 'api_service.dart';

class MenuService {
  // ==========================================
  // OBTENER CATEGORÍAS ACTIVAS
  // ==========================================

  static Future<List<Categoria>> obtenerCategorias() async {
    final data = await ApiService.get('/api/categorias');

    final dynamic categorias = data is List
        ? data
        : data is Map
            ? data['categorias']
            : null;

    if (categorias is! List) {
      throw Exception('Error al obtener las categorías.');
    }

    return categorias
        .map<Categoria>(
          (item) => Categoria.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .where(
          (categoria) => categoria.estado == 'Activo',
        )
        .toList();
  }

  // ==========================================
  // OBTENER TODOS LOS PRODUCTOS
  // ==========================================

  static Future<List<MenuItem>> obtenerProductos({
    int? idCategoria,
    bool incluirInactivos = false,
  }) async {
    String endpoint = '/api/productos';

    if (idCategoria != null) {
      endpoint += '?categoria=$idCategoria';
    }

    final data = await ApiService.get(endpoint);

    final dynamic productos = data is List
        ? data
        : data is Map
            ? data['productos']
            : null;

    if (productos is! List) {
      throw Exception('Error al obtener los productos.');
    }

    final lista = productos
        .map<MenuItem>(
          (item) => MenuItem.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .toList();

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

  // ==========================================
  // OBTENER PRODUCTO POR ID
  // ==========================================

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
      throw Exception('Producto no encontrado.');
    }

    final resultado = MenuItem.fromJson(
      Map<String, dynamic>.from(producto),
    );

    if (!incluirInactivos && !resultado.activo) {
      throw Exception('Este producto está agotado.');
    }

    return resultado;
  }

  // ==========================================
  // PRODUCTOS POR NOMBRE DE CATEGORÍA
  // ==========================================

  static Future<List<MenuItem>>
      obtenerProductosPorCategoria(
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

  // ==========================================
  // PRODUCTOS POR CATEGORÍA ACTIVA
  // ==========================================

  static Future<List<MenuItem>>
      obtenerProductosCategoriaActiva(
    int idCategoria, {
    bool incluirInactivos = false,
  }) async {
    final categorias = await obtenerCategorias();

    final categoriaActiva = categorias.any(
      (categoria) =>
          categoria.idCategoria == idCategoria,
    );

    if (!categoriaActiva) {
      return <MenuItem>[];
    }

    return obtenerProductos(
      idCategoria: idCategoria,
      incluirInactivos: incluirInactivos,
    );
  }

  // ==========================================
  // POLLOS ASADOS
  // ==========================================

  static Future<List<MenuItem>> obtenerPollos({
    bool incluirInactivos = false,
  }) {
    return obtenerProductosCategoriaActiva(
      1,
      incluirInactivos: incluirInactivos,
    );
  }

  // ==========================================
  // COSTILLAS A LA LEÑA
  // ==========================================

  static Future<List<MenuItem>> obtenerCostillas({
    bool incluirInactivos = false,
  }) {
    return obtenerProductosCategoriaActiva(
      2,
      incluirInactivos: incluirInactivos,
    );
  }

  // ==========================================
  // MARINADOS DE LA CASA
  // ==========================================

  static Future<List<MenuItem>> obtenerMarinados({
    bool incluirInactivos = false,
  }) {
    return obtenerProductos(
      idCategoria: 3,
      incluirInactivos: incluirInactivos,
    );
  }

  // ==========================================
  // GUARNICIONES Y EXTRAS
  // ==========================================

  static Future<List<MenuItem>> obtenerGuarniciones({
    bool incluirInactivos = false,
  }) {
    return obtenerProductosCategoriaActiva(
      4,
      incluirInactivos: incluirInactivos,
    );
  }

  // ==========================================
  // REFRESCOS Y BEBIDAS
  // ==========================================

  static Future<List<MenuItem>> obtenerBebidas({
    bool incluirInactivos = false,
  }) {
    return obtenerProductosCategoriaActiva(
      5,
      incluirInactivos: incluirInactivos,
    );
  }

  // ==========================================
  // ESPECIAL DOMINGO
  // ==========================================

  static Future<List<MenuItem>> obtenerEspeciales({
    bool incluirInactivos = false,
  }) {
    return obtenerProductosCategoriaActiva(
      6,
      incluirInactivos: incluirInactivos,
    );
  }
}
