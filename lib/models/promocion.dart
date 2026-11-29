
class Promocion {
  final int idPromocion;
  final String nombre;
  final String descripcion;
  final String tipoDescuento;
  final num valorDescuento;
  final DateTime fechaInicio;
  final DateTime fechaFin;
  final bool estado;
  final DateTime? fechaCreacion;

  const Promocion({
    required this.idPromocion,
    required this.nombre,
    required this.descripcion,
    required this.tipoDescuento,
    required this.valorDescuento,
    required this.fechaInicio,
    required this.fechaFin,
    required this.estado,
    this.fechaCreacion,
  });

  // ==========================================
  // CONVERTIR JSON A PROMOCIÓN
  // ==========================================

  factory Promocion.fromJson(
    Map<String, dynamic> json,
  ) {
    return Promocion(
      idPromocion: int.parse(
        json['id_promocion'].toString(),
      ),

      nombre:
          json['nombre']?.toString() ?? '',

      descripcion:
          json['descripcion']?.toString() ?? '',

      tipoDescuento:
          json['tipo_descuento']?.toString() ?? '',

      valorDescuento: num.parse(
        json['valor_descuento'].toString(),
      ),

      fechaInicio: DateTime.parse(
        json['fecha_inicio'].toString(),
      ),

      fechaFin: DateTime.parse(
        json['fecha_fin'].toString(),
      ),

      estado: json['estado'] == true,

      fechaCreacion: DateTime.tryParse(
        json['fecha_creacion']?.toString() ?? '',
      ),
    );
  }

  // ==========================================
  // CONVERTIR PROMOCIÓN A JSON
  // ==========================================

  Map<String, dynamic> toJson() {
    return {
      'id_promocion': idPromocion,
      'nombre': nombre,
      'descripcion': descripcion,
      'tipo_descuento': tipoDescuento,
      'valor_descuento': valorDescuento,
      'fecha_inicio': fechaInicio.toIso8601String(),
      'fecha_fin': fechaFin.toIso8601String(),
      'estado': estado,
      'fecha_creacion':
          fechaCreacion?.toIso8601String(),
    };
  }

  // ==========================================
  // VERIFICAR VIGENCIA
  // ==========================================

  bool get vigente {
    final ahora = DateTime.now();

    return estado &&
        !ahora.isBefore(fechaInicio) &&
        !ahora.isAfter(fechaFin);
  }

  // ==========================================
  // VALOR FORMATEADO
  // ==========================================

  String get descuentoFormateado {
    final tipo = tipoDescuento.trim().toLowerCase();

    if (tipo == 'porcentaje' ||
        tipo == 'porcentual' ||
        tipo == '%') {
      return '${valorDescuento.toStringAsFixed(0)}%';
    }

    if (tipo == 'monto' ||
        tipo == 'fijo' ||
        tipo == 'monto fijo') {
      return '\$${valorDescuento.toStringAsFixed(2)} MXN';
    }

    return '${valorDescuento.toStringAsFixed(2)} $tipoDescuento';
  }
}
