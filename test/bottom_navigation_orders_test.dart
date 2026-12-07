import 'dart:convert';

import 'package:app_asadero_dukes/config/routes.dart';
import 'package:app_asadero_dukes/screens/menu/menu_screen.dart';
import 'package:app_asadero_dukes/screens/profile/mis_pedidos_screen.dart';
import 'package:app_asadero_dukes/services/auth_service.dart';
import 'package:app_asadero_dukes/widgets/app_brand_widgets.dart';
import 'package:app_asadero_dukes/widgets/app_bottom_navigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Bottom navigation opens the existing orders screen', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    AuthService.cerrarSesion();
    addTearDown(AuthService.cerrarSesion);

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

      if (request.method == 'GET' && request.url.path == '/api/pedidos') {
        return http.Response(
          '[]',
          200,
          headers: const {'content-type': 'application/json; charset=utf-8'},
        );
      }

      if (request.method == 'GET' && request.url.path == '/api/auth/perfil') {
        return http.Response(
          jsonEncode({
            'usuario': {
              'id_usuario': 1,
              'correo': 'cliente@dukes.com',
              'nombre_completo': 'Cliente Duke',
            },
          }),
          200,
          headers: const {'content-type': 'application/json; charset=utf-8'},
        );
      }

      if (request.method == 'GET' &&
          (request.url.path == '/api/categorias' ||
              request.url.path == '/api/productos')) {
        return http.Response(
          '[]',
          200,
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

      await tester.pumpWidget(
        MaterialApp(
          home: const MenuScreen(),
          routes: {AppRoutes.misPedidos: (_) => const MisPedidosScreen()},
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Mis pedidos'));
      await tester.pumpAndSettle();

      expect(find.text("Tu historial Duke's"), findsOneWidget);
      expect(find.text('0 pedidos registrados'), findsOneWidget);
      expect(find.byType(AppBrandLogo), findsOneWidget);
      expect(find.byTooltip('Mi perfil'), findsOneWidget);
      expect(find.byType(AppBottomNavigation), findsOneWidget);

      await tester.tap(find.text('Mis pedidos'));
      await tester.pumpAndSettle();
      expect(find.byType(MisPedidosScreen), findsOneWidget);

      await tester.tap(find.byTooltip('Mi perfil'));
      await tester.pumpAndSettle();
      expect(find.text('Mi perfil'), findsOneWidget);
      expect(find.text('Mis compras'), findsNothing);
      expect(find.text('Mis pedidos'), findsNothing);
    }, () => client);
  });
}
