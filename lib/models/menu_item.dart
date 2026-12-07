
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

  String? get imagenAssetLocal {
    final nombreNormalizado = name.toLowerCase();

    if (nombreNormalizado.contains('pollo')) {
      if (nombreNormalizado.contains('plus')) {
        return 'assets/images/platillos/pollo-plus.png';
      }
      if (nombreNormalizado.contains('1/2') ||
          nombreNormalizado.contains('medio')) {
        return 'assets/images/platillos/pollo-medio.png';
      }
      return 'assets/images/platillos/pollo_doble.png';
    }

    if (nombreNormalizado.contains('costilla')) {
      if (nombreNormalizado.contains('plus')) {
        return 'assets/images/platillos/costillas-plus.png';
      }
      if (nombreNormalizado.contains('1/2') ||
          nombreNormalizado.contains('medio')) {
        return 'assets/images/platillos/costillas-medio.png';
      }
      return 'assets/images/platillos/costillas.png';
    }

    if (nombreNormalizado.contains('frijol')) {
      return 'assets/images/guarniciones/frijoles-charros-refritos.png';
    }
    if (nombreNormalizado.contains('arroz')) {
      return 'assets/images/guarniciones/arroz-estilo-mexicano.png';
    }
    if (nombreNormalizado.contains('tortilla')) {
      return 'assets/images/guarniciones/tortillas-calientitas.png';
    }
    if (nombreNormalizado.contains('salsa')) {
      return nombreNormalizado.contains('verde')
          ? 'assets/images/guarniciones/salsa-tatemada-verde.png'
          : 'assets/images/guarniciones/salsa-tatemada-roja.png';
    }

    if (nombreNormalizado.contains('arizona')) {
      return 'assets/images/bebidas/te-arizona.png';
    }
    if (nombreNormalizado.contains('vidrio')) {
      return 'assets/images/bebidas/coca-vidrio.webp';
    }
    if (nombreNormalizado.contains('laton') ||
        nombreNormalizado.contains('latón')) {
      return 'assets/images/bebidas/coca-lata.png';
    }
    if (nombreNormalizado.contains('2.5')) {
      return 'assets/images/bebidas/coca-2.5.png';
    }
    if (nombreNormalizado.contains('1.35')) {
      return 'assets/images/bebidas/coca-1.35.png';
    }

    return null;
  }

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

    // Assets incluidos en la aplicación.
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
