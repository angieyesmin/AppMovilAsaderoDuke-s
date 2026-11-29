
class Pedido {
  final int idPedido;
  final int? idCliente;
  final int? idMesero;
  final String tipoPedido;
  final String estado;
  final String? direccionEntrega;
  final String? metodoPago;
  final String? observaciones;
  final DateTime? fechaHoraCreacion;
  final num subtotal;
  final num total;
  final List<DetallePedido> detalles;

  const Pedido({
    required this.idPedido,
    this.idCliente,
    this.idMesero,
    required this.tipoPedido,
    required this.estado,
    this.direccionEntrega,
    this.metodoPago,
    this.observaciones,
    this.fechaHoraCreacion,
    required this.subtotal,
    required this.total,
    this.detalles = const [],
  });

  // Convertir la respuesta del backend en un pedido.
  factory Pedido.fromJson(Map<String, dynamic> json) {
    final detallesJson = json['detalles'];

    return Pedido(
      idPedido: int.parse(
        json['id_pedido'].toString(),
      ),

      idCliente: int.tryParse(
        json['id_cliente'].toString(),
      ),

      idMesero: int.tryParse(
        json['id_mesero'].toString(),
      ),

      tipoPedido:
          json['tipo_pedido']?.toString() ?? '',

      estado:
          json['estado']?.toString() ?? 'Pendiente',

      direccionEntrega:
          json['direccion_entrega']?.toString(),

      metodoPago:
          json['metodo_pago']?.toString(),

      observaciones:
          json['observaciones']?.toString(),

      fechaHoraCreacion: DateTime.tryParse(
        json['fecha_hora_creacion']?.toString() ?? '',
      ),

      subtotal: num.parse(
        json['subtotal'].toString(),
      ),

      total: num.parse(
        json['total'].toString(),
      ),

      detalles: detallesJson is List
          ? detallesJson.map<DetallePedido>((item) {
              return DetallePedido.fromJson(
                Map<String, dynamic>.from(item as Map),
              );
            }).toList()
          : <DetallePedido>[],
    );
  }

  // Convertir el pedido a JSON.
  Map<String, dynamic> toJson() {
    return {
      'id_pedido': idPedido,
      'id_cliente': idCliente,
      'id_mesero': idMesero,
      'tipo_pedido': tipoPedido,
      'estado': estado,
      'direccion_entrega': direccionEntrega,
      'metodo_pago': metodoPago,
      'observaciones': observaciones,
      'fecha_hora_creacion':
          fechaHoraCreacion?.toIso8601String(),
      'subtotal': subtotal,
      'total': total,
      'detalles': detalles
          .map((detalle) => detalle.toJson())
          .toList(),
    };
  }

  // Mostrar los importes en pesos mexicanos.
  String get subtotalFormateado =>
      '\$${subtotal.toStringAsFixed(2)}';

  String get totalFormateado =>
      '\$${total.toStringAsFixed(2)}';

  // Cantidad total de productos.
  int get cantidadProductos => detalles.fold<int>(
        0,
        (total, detalle) => total + detalle.cantidad,
      );

  // Tipo de entrega.
  bool get esDomicilio =>
      tipoPedido == 'Domicilio';

  bool get esParaLlevar =>
      tipoPedido == 'Para llevar';

  // Estado del pedido.
  bool get esPendiente =>
      estado == 'Pendiente';

  bool get enPreparacion =>
      estado == 'En preparación';

  bool get estaListo =>
      estado == 'Listo';

  bool get fueEntregado =>
      estado == 'Entregado';
}

// Modelo de los productos que pertenecen al pedido.
class DetallePedido {
  final int idDetalle;
  final int idPedido;
  final int idProducto;
  final String nombreProducto;
  final int cantidad;
  final num precioUnitario;
  final String? nota;
  final num subtotalDetalle;

  const DetallePedido({
    required this.idDetalle,
    required this.idPedido,
    required this.idProducto,
    required this.nombreProducto,
    required this.cantidad,
    required this.precioUnitario,
    this.nota,
    required this.subtotalDetalle,
  });

  // Convertir JSON del backend a DetallePedido.
  factory DetallePedido.fromJson(
    Map<String, dynamic> json,
  ) {
    return DetallePedido(
      idDetalle: int.parse(
        json['id_detalle'].toString(),
      ),

      idPedido: int.parse(
        json['id_pedido'].toString(),
      ),

      idProducto: int.parse(
        json['id_producto'].toString(),
      ),

      nombreProducto:
          json['nombre_producto']?.toString() ?? '',

      cantidad: int.parse(
        json['cantidad'].toString(),
      ),

      precioUnitario: num.parse(
        json['precio_unitario'].toString(),
      ),

      nota: json['nota']?.toString(),

      subtotalDetalle: num.parse(
        json['subtotal_detalle'].toString(),
      ),
    );
  }

  // Convertir el detalle a JSON.
  Map<String, dynamic> toJson() {
    return {
      'id_detalle': idDetalle,
      'id_pedido': idPedido,
      'id_producto': idProducto,
      'nombre_producto': nombreProducto,
      'cantidad': cantidad,
      'precio_unitario': precioUnitario,
      'nota': nota,
      'subtotal_detalle': subtotalDetalle,
    };
  }

  String get precioFormateado =>
      '\$${precioUnitario.toStringAsFixed(2)}';

  String get subtotalFormateado =>
      '\$${subtotalDetalle.toStringAsFixed(2)}';
}
