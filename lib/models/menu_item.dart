
import '../config/api_config.dart';

class MenuItem {
  const MenuItem({
    this.idProducto = 0,
    this.idCategoria = 0,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    required this.badge,
    this.imageUrl,
    this.activo = true,
    this.fechaCreacion,
  });

  final int idProducto;
  final int idCategoria;
  final String name;
  final String description;
  final num price;
  final String category;
  final String badge;
  final String? imageUrl;
  final bool activo;
  final DateTime? fechaCreacion;

  // ==========================================
  // RESOLVER IMÁGENES DEL BACKEND
  // ==========================================

  static String? resolverImagen(dynamic valor) {
    if (valor == null) return null;

    final ruta = valor
        .toString()
        .trim()
        .replaceAll('\\', '/');

    if (ruta.isEmpty) return null;

    // Imágenes nuevas del servidor.
    if (ruta.startsWith('/uploads/')) {
      return '${ApiConfig.baseUrl}$ruta';
    }

    if (ruta.startsWith('uploads/')) {
      return '${ApiConfig.baseUrl}/$ruta';
    }

    // Imágenes antiguas trasladadas al backend.
    if (ruta.startsWith('assets/images/')) {
      final nombre = ruta.split('/').last;

      return '${ApiConfig.baseUrl}/uploads/productos/$nombre';
    }

    // Corregir direcciones localhost.
    final uri = Uri.tryParse(ruta);

    if (uri != null &&
        (uri.scheme == 'http' ||
            uri.scheme == 'https')) {
      if (uri.host == 'localhost' ||
          uri.host == '127.0.0.1') {
        final servidor = Uri.parse(ApiConfig.baseUrl);

        return uri.replace(
          scheme: servidor.scheme,
          host: servidor.host,
          port: servidor.port,
        ).toString();
      }

      return ruta;
    }

    // Otros assets locales.
    if (ruta.startsWith('assets/')) {
      return ruta;
    }

    return null;
  }

  // ==========================================
  // CONVERTIR JSON A PRODUCTO
  // ==========================================

  factory MenuItem.fromJson(
    Map<String, dynamic> json,
  ) {
    return MenuItem(
      idProducto: int.parse(
        json['id_producto'].toString(),
      ),

      idCategoria: int.parse(
        json['id_categoria'].toString(),
      ),

      name: json['nombre']?.toString() ?? '',

      description:
          json['descripcion']?.toString() ?? '',

      price: num.parse(
        json['precio'].toString(),
      ),

      category:
          json['categoria']?.toString() ?? '',

      badge:
          json['badge']?.toString() ?? '',

      imageUrl: resolverImagen(
        json['imagen_url'],
      ),

      activo: json['activo'] == true,

      fechaCreacion: DateTime.tryParse(
        json['fecha_creacion']?.toString() ?? '',
      ),
    );
  }

  // ==========================================
  // CONVERTIR PRODUCTO A JSON
  // ==========================================

  Map<String, dynamic> toJson() {
    return {
      'id_producto': idProducto,
      'id_categoria': idCategoria,
      'nombre': name,
      'descripcion': description,
      'precio': price,
      'categoria': category,
      'badge': badge,
      'imagen_url': imageUrl,
      'activo': activo,
      'fecha_creacion':
          fechaCreacion?.toIso8601String(),
    };
  }

  // ==========================================
  // PRECIO FORMATEADO
  // ==========================================

  String get precioFormateado =>
      '\$${price.toStringAsFixed(2)}';

  // ==========================================
  // VERIFICAR SI TIENE IMAGEN
  // ==========================================

  bool get tieneImagen =>
      imageUrl != null &&
      imageUrl!.trim().isNotEmpty;

  // ==========================================
  // VERIFICAR IMAGEN LOCAL
  // ==========================================

  bool get esImagenLocal =>
      imageUrl?.startsWith('assets/') ?? false;
}
