import 'dart:convert';

import 'package:app_asadero_dukes/models/menu_item.dart';
import 'package:app_asadero_dukes/screens/menu/checkout_screen.dart';
import 'package:app_asadero_dukes/screens/menu/dish_detail_screen.dart';
import 'package:app_asadero_dukes/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Map<String, dynamic> _product(int id, String name, num price, String category) {
  return {
    'id_producto': id,
    'id_categoria': category == 'Pollos Asados' ? 1 : 3,
    'nombre': name,
    'descripcion': '',
    'precio': price,
    'categoria': category,
    'badge': '',
    'imagen_url': null,
    'activo': true,
  };
}

void main() {
  testWidgets('Checkout registers selected chicken extras as catalog items', (
    tester,
  ) async {
    AuthService.cerrarSesion();
    addTearDown(AuthService.cerrarSesion);
    final catalog = [
      _product(1, 'Pollo Doble', 235, 'Pollos Asados'),
      _product(4, 'Frijoles Charros / Refritos', 50, 'Guarniciones y Extras'),
      _product(10, 'Salsa Tatemada', 40, 'Guarniciones y Extras'),
      _product(11, 'Marinado Extra', 10, 'Guarniciones y Extras'),
      _product(8, 'Arroz Rojo Estilo Mexicano', 40, 'Guarniciones y Extras'),
      _product(9, 'Tortillas de Maiz Calientitas', 20, 'Guarniciones y Extras'),
      _product(13, 'Refresco de Vidrio (500 ml)', 20, 'Refrescos y Bebidas'),
    ];
    Map<String, dynamic>? submittedOrder;

    final client = MockClient((request) async {
      if (request.method == 'POST' && request.url.path == '/api/auth/login') {
        return http.Response(
          jsonEncode({
            'token': 'test-token',
            'usuario': {'id_usuario': 1, 'correo': 'cliente@dukes.com'},
          }),
          200,
          headers: const {'content-type': 'application/json; charset=utf-8'},
        );
      }

      if (request.method == 'GET' && request.url.path == '/api/productos') {
        return http.Response(
          jsonEncode(catalog),
          200,
          headers: const {'content-type': 'application/json; charset=utf-8'},
        );
      }

      if (request.method == 'POST' && request.url.path == '/api/pedidos') {
        submittedOrder = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(
          jsonEncode({
            'pedido': {
              'id_pedido': 3,
              'id_cliente': 1,
              'tipo_pedido': 'Para llevar',
              'estado': 'Pendiente',
              'metodo_pago': 'Efectivo',
              'subtotal': '455.00',
              'total': '455.00',
              'detalles': [],
            },
          }),
          201,
          headers: const {'content-type': 'application/json; charset=utf-8'},
        );
      }

      return http.Response('Not found', 404);
    });

    await http.runWithClient(() async {
      await AuthService.iniciarSesion(
        identificador: 'cliente@dukes.com',
        password: 'password',
      );

      final chicken = MenuItem(
        idProducto: 1,
        idCategoria: 1,
        name: 'Pollo Doble',
        description: '',
        price: 235,
        category: 'Pollos Asados',
        badge: '',
      );
      final order = CustomizedDishOrder(
        dish: chicken,
        quantity: 1,
        marinade: 'Mitad y Mitad',
        cooking: 'Doradito Crujiente',
        extras: const {
          '1/2 Frijol Charro Extra': 1,
          'Salsa Tatemada 10oz': 2,
          '1/2 Arroz Rojo Extra': 1,
          '1/2 Tortillas Extra': 1,
          'Refresco Vidrio 500ml': 1,
        },
        notes: '',
        totalPrice: 455,
        baseUnitPrice: 245,
      );

      await tester.pumpWidget(
        MaterialApp(home: CheckoutScreen(orders: [order])),
      );
      await tester.pumpAndSettle();
      expect(find.text('Resumen de tu pedido (8)'), findsOneWidget);
      await tester.tap(find.textContaining('Confirmar pedido · \$455.00'));
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('¡Pedido registrado!'), findsOneWidget);
      expect(submittedOrder, isNotNull);
      await tester.tap(find.text('Aceptar'));
      await tester.pumpAndSettle();
      final lines = submittedOrder!['productos'] as List<dynamic>;
      expect(
        lines.map((line) => (line as Map<String, dynamic>)['id_producto']),
        [1, 11, 4, 10, 8, 9, 13],
      );
      expect(lines.map((line) => (line as Map<String, dynamic>)['cantidad']), [
        1,
        1,
        1,
        2,
        1,
        1,
        1,
      ]);
      expect(
        (lines[0] as Map<String, dynamic>)['nota'],
        contains('Marinado: Mitad y Mitad'),
      );
      expect(
        (lines[3] as Map<String, dynamic>)['nota'],
        'Extra para Pollo Doble: Salsa Tatemada 10oz',
      );
      expect(
        (lines[6] as Map<String, dynamic>)['nota'],
        'Extra para Pollo Doble: Refresco Vidrio 500ml',
      );
    }, () => client);
  });
}
