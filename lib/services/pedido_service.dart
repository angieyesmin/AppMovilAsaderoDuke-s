
import '../models/pedido.dart';
import 'api_service.dart';
import 'auth_service.dart';

class PedidoService {
  static String _obtenerToken() {
    final token = AuthService.token;

    if (token == null || token.isEmpty) {
      throw Exception(
        'Debes iniciar sesión para realizar un pedido.',
      );
    }

    return token;
  }

  // Registrar pedido.
  static Future<Pedido> registrarPedido({
    required String tipoPedido,
    required String metodoPago,
    required List<Map<String, dynamic>> productos,
    String? direccionEntrega,
    String? observaciones,
  }) async {
    final token = _obtenerToken();

    final respuesta = await ApiService.post(
      '/api/pedidos',
      {
        'tipo_pedido': tipoPedido,
        'metodo_pago': metodoPago,
        'direccion_entrega': direccionEntrega,
        'observaciones': observaciones,
        'productos': productos,
      },
      token: token,
    );

    if (respuesta is! Map ||
        respuesta['pedido'] is! Map) {
      throw Exception(
        'Respuesta inválida al registrar el pedido.',
      );
    }

    return Pedido.fromJson(
      Map<String, dynamic>.from(
        respuesta['pedido'] as Map,
      ),
    );
  }

  // Consultar historial de pedidos.
  static Future<List<Pedido>> obtenerPedidos() async {
    final token = _obtenerToken();

    final respuesta = await ApiService.get(
      '/api/pedidos',
      token: token,
    );

    if (respuesta is! List) {
      throw Exception(
        'No se pudieron obtener los pedidos.',
      );
    }

    return respuesta.map<Pedido>((item) {
      return Pedido.fromJson(
        Map<String, dynamic>.from(item as Map),
      );
    }).toList();
  }

  // Consultar un pedido específico.
  static Future<Pedido> obtenerPedidoPorId(
    int idPedido,
  ) async {
    final token = _obtenerToken();

    final respuesta = await ApiService.get(
      '/api/pedidos/$idPedido',
      token: token,
    );

    if (respuesta is! Map) {
      throw Exception(
        'No se pudo consultar el pedido.',
      );
    }

    return Pedido.fromJson(
      Map<String, dynamic>.from(respuesta),
    );
  }
}
