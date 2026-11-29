
import '../models/promocion.dart';
import 'api_service.dart';

class PromocionService {
  // ==========================================
  // OBTENER PROMOCIONES ACTIVAS
  // ==========================================

  static Future<List<Promocion>>
      obtenerPromociones() async {
    final respuesta = await ApiService.get(
      '/api/promociones',
    );

    if (respuesta is! List) {
      throw Exception(
        'No se pudieron obtener las promociones.',
      );
    }

    return respuesta.map<Promocion>((item) {
      return Promocion.fromJson(
        Map<String, dynamic>.from(item as Map),
      );
    }).toList();
  }

  // ==========================================
  // OBTENER PROMOCIÓN POR ID
  // ==========================================

  static Future<Promocion> obtenerPromocionPorId(
    int idPromocion,
  ) async {
    final respuesta = await ApiService.get(
      '/api/promociones/$idPromocion',
    );

    if (respuesta is! Map) {
      throw Exception(
        'No se pudo consultar la promoción.',
      );
    }

    return Promocion.fromJson(
      Map<String, dynamic>.from(respuesta),
    );
  }
}
