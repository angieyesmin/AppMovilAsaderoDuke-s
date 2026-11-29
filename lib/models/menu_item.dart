class MenuItem {
  // ==========================================
  // CONSTRUCTOR
  // ==========================================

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

  // ==========================================
  // ATRIBUTOS DEL PRODUCTO
  // ==========================================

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
  // CONVERTIR JSON A PRODUCTO
  // ==========================================

  factory MenuItem.fromJson(Map<String, dynamic> json) {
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

      imageUrl:
          json['imagen_url']?.toString(),

      activo:
          json['activo'] == true,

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
  // VERIFICAR SI ES UNA IMAGEN LOCAL
  // ==========================================

  bool get esImagenLocal =>
      imageUrl?.startsWith('assets/') ?? false;
}