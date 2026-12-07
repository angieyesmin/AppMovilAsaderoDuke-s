import 'dart:convert';

import 'package:app_asadero_dukes/config/routes.dart';
import 'package:app_asadero_dukes/main.dart';
import 'package:app_asadero_dukes/screens/auth/login_screen.dart';
import 'package:app_asadero_dukes/screens/menu/menu_screen.dart';
import 'package:app_asadero_dukes/screens/menu/pollos_costillas_screen.dart';
import 'package:app_asadero_dukes/screens/nosotros/nosotros_screen.dart';
import 'package:app_asadero_dukes/services/auth_service.dart';
import 'package:app_asadero_dukes/widgets/app_bottom_navigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('App opens login and guest continues to menu', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    AuthService.cerrarSesion();
    addTearDown(AuthService.cerrarSesion);

    final client = MockClient((request) async {
      if (request.url.path == '/api/categorias' ||
          request.url.path == '/api/productos') {
        return http.Response(
          '[]',
          200,
          headers: const {'content-type': 'application/json; charset=utf-8'},
        );
      }
      return http.Response('Not found', 404);
    });

    await http.runWithClient(() async {
      await tester.pumpWidget(const AsaderoDukesApp());
      expect(find.text('¡Hola de nuevo!'), findsOneWidget);

      await tester.ensureVisible(find.text('Pedir a Domicilio como Invitado'));
      await tester.tap(find.text('Pedir a Domicilio como Invitado'));
      await tester.pumpAndSettle();

      expect(find.text('¡Sabor a la Leña!'), findsOneWidget);
      expect(find.text('Inicio'), findsNothing);
      expect(find.text('Menú'), findsWidgets);
    }, () => client);
  });

  testWidgets('Successful login redirects directly to menu', (
    WidgetTester tester,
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
      if (request.url.path == '/api/categorias' ||
          request.url.path == '/api/productos') {
        return http.Response(
          '[]',
          200,
          headers: const {'content-type': 'application/json; charset=utf-8'},
        );
      }
      return http.Response('Not found', 404);
    });

    await http.runWithClient(() async {
      await tester.pumpWidget(
        MaterialApp(
          home: const LoginScreen(),
          routes: {AppRoutes.menu: (_) => const MenuScreen()},
        ),
      );

      await tester.enterText(find.byType(TextField).first, 'cliente@dukes.com');
      await tester.enterText(find.byType(TextField).at(1), 'password');
      await tester.ensureVisible(find.text('Iniciar Sesión'));
      await tester.tap(find.text('Iniciar Sesión'));
      await tester.pumpAndSettle();

      expect(find.text('¡Sabor a la Leña!'), findsOneWidget);
      expect(find.text('Inicio'), findsNothing);
    }, () => client);
  });

  testWidgets('Bottom navigation has no home destination', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: AppBottomNavigation(
            currentIndex: 0,
            onTap: (_) {},
          ),
        ),
      ),
    );

    expect(find.text('Inicio'), findsNothing);
    expect(find.text('Menú'), findsOneWidget);
    expect(find.text('Nosotros'), findsOneWidget);
    expect(find.text('Mis pedidos'), findsOneWidget);
  });

  testWidgets('Menu and Nosotros profile buttons respond when signed out', (
    WidgetTester tester,
  ) async {
    AuthService.cerrarSesion();
    await tester.pumpWidget(
      MaterialApp(
        home: const MenuScreen(),
        routes: {AppRoutes.nosotros: (_) => const NosotrosScreen()},
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Mi perfil'));
    await tester.pumpAndSettle();
    expect(
      find.text('Inicia sesión para consultar tu perfil.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Nosotros'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Mi perfil'));
    await tester.pumpAndSettle();
    expect(
      find.text('Inicia sesión para consultar tu perfil.'),
      findsOneWidget,
    );
  });

  testWidgets('Dish customization updates its price and cart order', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final product = {
      'id_producto': 1,
      'id_categoria': 1,
      'nombre': 'Pollo Doble',
      'descripcion': 'Pollo asado para compartir',
      'precio': 235,
      'categoria': 'Pollos Asados',
      'badge': '',
      'imagen_url': null,
      'activo': true,
    };
    final client = MockClient((request) async {
      if (request.url.path == '/api/categorias') {
        return http.Response(
          jsonEncode([
            {
              'id_categoria': 1,
              'nombre': 'Pollos Asados',
              'descripcion': '',
              'estado': 'Activo',
            },
          ]),
          200,
          headers: const {'content-type': 'application/json; charset=utf-8'},
        );
      }
      if (request.url.path == '/api/productos') {
        return http.Response(
          jsonEncode([product]),
          200,
          headers: const {'content-type': 'application/json; charset=utf-8'},
        );
      }
      if (request.url.path == '/api/productos/1') {
        return http.Response(
          jsonEncode(product),
          200,
          headers: const {'content-type': 'application/json; charset=utf-8'},
        );
      }
      return http.Response('Not found', 404);
    });

    await http.runWithClient(() async {
      await tester.pumpWidget(const MaterialApp(home: PollosCostillasScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Pollo Doble'));
      await tester.pumpAndSettle();

      expect(find.text('¿Qué incluye tu orden?'), findsOneWidget);
      expect(find.text('Agregar orden por \$235.00 MXN'), findsOneWidget);

      await tester.ensureVisible(find.text('Mitad y Mitad'));
      await tester.tap(find.text('Mitad y Mitad'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(
        find.byKey(const ValueKey('extra-1/2 Frijol Charro Extra-add')),
      );
      await tester.tap(
        find.byKey(const ValueKey('extra-1/2 Frijol Charro Extra-add')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Agregar orden por \$295.00 MXN'), findsOneWidget);

      await tester.tap(find.text('Agregar orden por \$295.00 MXN'));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.shopping_bag_outlined));
      await tester.pumpAndSettle();

      expect(find.text('Tu carrito (1)'), findsOneWidget);
      expect(find.text('1 × Pollo Doble'), findsOneWidget);
      expect(
        find.textContaining('Extras: 1 × 1/2 Frijol Charro Extra'),
        findsOneWidget,
      );
      expect(find.text('Total: \$295.00 MXN'), findsOneWidget);
      expect(find.text('CONFIRMAR PEDIDO'), findsOneWidget);
      expect(find.text('Seguir comprando'), findsOneWidget);
    }, () => client);
  });
}
