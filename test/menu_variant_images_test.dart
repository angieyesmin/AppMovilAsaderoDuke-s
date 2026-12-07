import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:app_asadero_dukes/screens/menu/bebidas_screen.dart';
import 'package:app_asadero_dukes/screens/menu/guarniciones_extras_screen.dart';
import 'package:app_asadero_dukes/screens/menu/menu_screen.dart';
import 'package:app_asadero_dukes/screens/menu/pollos_costillas_screen.dart';

Finder _assetImage(String assetPath) {
  return find.byWidgetPredicate((widget) {
    if (widget is! Image) return false;
    final image = widget.image;
    return image is AssetImage && image.assetName == assetPath;
  });
}

Map<String, dynamic> _product(
  int id,
  int categoryId,
  String name,
  int price,
  String category,
) {
  return {
    'id_producto': id,
    'id_categoria': categoryId,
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
  testWidgets('Chicken and ribs show their own products without filter tabs', (
    tester,
  ) async {
    final products = [
      _product(1, 7, 'Pollo Doble', 120, 'Pollos Asados'),
      _product(2, 8, 'Costilla 1/2 kg', 180, 'Costillas a la Leña'),
      _product(
        3,
        9,
        'Frijoles Charros / Refritos',
        50,
        'Guarniciones y Extras',
      ),
      _product(4, 10, 'Coca-Cola 2.5 Litros', 60, 'Refrescos y Bebidas'),
      _product(5, 9, 'Marinado Extra', 20, 'Guarniciones y Extras'),
    ];

    final client = MockClient((request) async {
      if (request.url.path == '/api/categorias') {
        return http.Response(
          jsonEncode([
            {
              'id_categoria': 7,
              'nombre': 'Pollos Asados',
              'descripcion': '',
              'estado': 'Activo',
            },
            {
              'id_categoria': 8,
              'nombre': 'Costillas a la Leña',
              'descripcion': '',
              'estado': 'Activo',
            },
            {
              'id_categoria': 9,
              'nombre': 'Guarniciones y Extras',
              'descripcion': '',
              'estado': 'Activo',
            },
            {
              'id_categoria': 10,
              'nombre': 'Refrescos y Bebidas',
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
          jsonEncode(products),
          200,
          headers: const {'content-type': 'application/json; charset=utf-8'},
        );
      }

      if (request.url.path.startsWith('/api/productos/')) {
        final id = int.parse(request.url.path.split('/').last);
        final product = products.firstWhere(
          (product) => product['id_producto'] == id,
        );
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

      expect(find.text('Pollos Asados'), findsOneWidget);
      expect(find.text('Pollo Doble'), findsOneWidget);
      expect(find.text('Costilla 1/2 kg'), findsNothing);
      expect(
        _assetImage('assets/images/platillos/pollo_doble.png'),
        findsOneWidget,
      );
      expect(find.text('Todos (1)'), findsNothing);
      expect(find.byIcon(Icons.local_fire_department_outlined), findsNothing);

      await tester.tap(find.byKey(const ValueKey('dish-add-1')));
      await tester.tap(find.byKey(const ValueKey('dish-add-1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.shopping_bag_outlined));
      await tester.pumpAndSettle();
      expect(find.text('2 × Pollo Doble'), findsOneWidget);
      expect(find.text('Total: \$240.00 MXN'), findsOneWidget);
      await tester.tap(find.byTooltip('Quitar una unidad'));
      await tester.pumpAndSettle();
      expect(find.text('1 × Pollo Doble'), findsOneWidget);
      expect(find.text('Total: \$120.00 MXN'), findsOneWidget);
      await tester.tap(find.text('Seguir comprando'));
      await tester.pumpAndSettle();

      await tester.pumpWidget(
        const MaterialApp(
          home: PollosCostillasScreen(
            key: ValueKey('costillas-screen'),
            category: MenuCategory.costillasALaLena,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Costillas a la Leña'), findsOneWidget);
      expect(find.text('Costilla 1/2 kg'), findsOneWidget);
      expect(find.text('Pollo Doble'), findsNothing);
      expect(
        _assetImage('assets/images/platillos/costillas-medio.png'),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('dish-add-2')));
      await tester.tap(find.byKey(const ValueKey('dish-add-2')));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.shopping_bag_outlined));
      await tester.pumpAndSettle();
      expect(find.text('2 × Costilla 1/2 kg'), findsOneWidget);
      expect(find.text('Total: \$360.00 MXN'), findsOneWidget);
      await tester.tap(find.byTooltip('Quitar una unidad'));
      await tester.pumpAndSettle();
      expect(find.text('1 × Costilla 1/2 kg'), findsOneWidget);
      expect(find.text('Total: \$180.00 MXN'), findsOneWidget);
      await tester.tap(find.text('Seguir comprando'));
      await tester.pumpAndSettle();

      await tester.pumpWidget(
        const MaterialApp(
          home: MenuScreen(key: ValueKey('all-products-screen')),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Menú').first, findsOneWidget);
      expect(find.text('Pollo Doble'), findsOneWidget);
      expect(find.text('¡Sabor a la Leña!'), findsOneWidget);
      expect(find.text('Pollos Asados'), findsOneWidget);

      final menuScroll = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.text('Costillas a la Leña'),
        300,
        scrollable: menuScroll,
      );
      expect(find.text('Costillas a la Leña'), findsOneWidget);
      expect(find.text('Costilla 1/2 kg'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Guarniciones'),
        300,
        scrollable: menuScroll,
      );
      expect(find.text('Guarniciones'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Frijoles Charros / Refritos'),
        300,
        scrollable: menuScroll,
      );
      expect(find.text('Marinado Extra'), findsNothing);

      await tester.scrollUntilVisible(
        find.text('Bebidas'),
        300,
        scrollable: menuScroll,
      );
      expect(find.text('Bebidas'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('menu-add-1')),
        -300,
        scrollable: menuScroll,
      );

      await tester.tap(find.byKey(const ValueKey('menu-add-1')));
      await tester.tap(find.byKey(const ValueKey('menu-add-1')));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byTooltip('Abrir carrito'),
        -300,
        scrollable: menuScroll,
      );
      await tester.tap(find.byTooltip('Abrir carrito'));
      await tester.pumpAndSettle();
      expect(find.text('2 × Pollo Doble'), findsOneWidget);
      expect(
        find.textContaining('Marinado: Natural (Sal y pimienta base)'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Cocción: Doradito Crujiente'),
        findsOneWidget,
      );
      expect(find.text('Total: \$240.00 MXN'), findsOneWidget);
      await tester.tap(find.byTooltip('Quitar una unidad'));
      await tester.pumpAndSettle();
      expect(find.text('1 × Pollo Doble'), findsOneWidget);
      expect(find.text('Total: \$120.00 MXN'), findsOneWidget);
      await tester.tap(find.text('Seguir comprando'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Coca-Cola 2.5 Litros'),
        300,
        scrollable: menuScroll,
      );
      expect(find.text('Coca-Cola 2.5 Litros'), findsOneWidget);
      expect(_assetImage('assets/images/bebidas/coca-2.5.png'), findsOneWidget);
    }, () => client);
  });

  testWidgets('Cart keeps orders with different marinades separate', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final products = [_product(1, 7, 'Pollo Doble', 120, 'Pollos Asados')];
    final client = MockClient((request) async {
      if (request.url.path == '/api/categorias') {
        return http.Response(
          jsonEncode([
            {
              'id_categoria': 7,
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
          jsonEncode(products),
          200,
          headers: const {'content-type': 'application/json; charset=utf-8'},
        );
      }

      if (request.url.path == '/api/productos/1') {
        return http.Response(
          jsonEncode(products.first),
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
      await tester.ensureVisible(find.text('Mantequilla Especial'));
      await tester.tap(find.text('Mantequilla Especial'));
      await tester.tap(find.text('Agregar orden por \$120.00 MXN'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Pollo Doble'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('BBQ Ahumada'));
      await tester.tap(find.text('BBQ Ahumada'));
      await tester.tap(find.text('Agregar orden por \$120.00 MXN'));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.shopping_bag_outlined));
      await tester.pumpAndSettle();

      expect(find.text('1 × Pollo Doble'), findsNWidgets(2));
      expect(
        find.textContaining('Marinado: Mantequilla Especial'),
        findsOneWidget,
      );
      expect(find.textContaining('Marinado: BBQ Ahumada'), findsOneWidget);
      expect(find.text('Total: \$240.00 MXN'), findsOneWidget);
    }, () => client);
  });

  testWidgets('Side dish cart opens the order checkout', (tester) async {
    final products = [
      _product(
        4,
        9,
        'Frijoles Charros / Refritos',
        50,
        'Guarniciones y Extras',
      ),
    ];
    final client = MockClient((request) async {
      if (request.url.path == '/api/productos') {
        return http.Response(
          jsonEncode(products),
          200,
          headers: const {'content-type': 'application/json; charset=utf-8'},
        );
      }

      return http.Response('Not found', 404);
    });

    await http.runWithClient(() async {
      await tester.pumpWidget(
        const MaterialApp(home: GuarnicionesExtrasScreen()),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Agregar').first);
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.shopping_bag_outlined));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CONFIRMAR PEDIDO'));
      await tester.pumpAndSettle();

      expect(find.text('Resumen de tu pedido (1)'), findsOneWidget);
      expect(find.text('Frijoles Charros / Refritos'), findsOneWidget);
      expect(
        find.text('La confirmación de pedidos aún no está disponible.'),
        findsNothing,
      );
    }, () => client);
  });

  testWidgets('Beverage cart opens the order checkout', (tester) async {
    final products = [
      _product(6, 10, 'Coca-Cola 2.5 Litros', 60, 'Refrescos y Bebidas'),
    ];
    final client = MockClient((request) async {
      if (request.url.path == '/api/productos') {
        return http.Response(
          jsonEncode(products),
          200,
          headers: const {'content-type': 'application/json; charset=utf-8'},
        );
      }

      return http.Response('Not found', 404);
    });

    await http.runWithClient(() async {
      await tester.pumpWidget(const MaterialApp(home: BebidasScreen()));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('beverage-add-Coca-Cola 2.5 Litros')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(
        find.byKey(const ValueKey('beverage-add-Coca-Cola 2.5 Litros')),
      );
      await tester.pumpAndSettle();
      await tester.drag(find.byType(CustomScrollView), const Offset(0, 1000));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.shopping_bag_outlined));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CONFIRMAR PEDIDO'));
      await tester.pumpAndSettle();

      expect(find.text('Resumen de tu pedido (1)'), findsOneWidget);
      expect(find.text('Coca-Cola 2.5 Litros'), findsOneWidget);
    }, () => client);
  });

  testWidgets('Glass soda has no placeholder flavor option', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: BebidasScreen()));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Coca-Cola Vidrio'),
      300,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text('Sabor Vidrio'), findsNothing);
    expect(find.text('Coca-Cola Vidrio'), findsOneWidget);
  });

  testWidgets('Salsa image changes with the selected option', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: GuarnicionesExtrasScreen()),
    );

    await tester.tap(find.text('Salsas Tatemadas'));
    await tester.pumpAndSettle();

    expect(
      _assetImage('assets/images/guarniciones/salsa-tatemada-roja.png'),
      findsOneWidget,
    );

    await tester.tap(find.text('🥑 Verde Asada'));
    await tester.pumpAndSettle();

    expect(
      _assetImage('assets/images/guarniciones/salsa-tatemada-verde.png'),
      findsOneWidget,
    );
    expect(
      _assetImage('assets/images/guarniciones/salsa-tatemada-roja.png'),
      findsNothing,
    );
  });

  testWidgets('1.35 liter drink image changes with the selected flavor', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: BebidasScreen()));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -350));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Fanta'));

    expect(_assetImage('assets/images/bebidas/coca-1.35.png'), findsOneWidget);

    await tester.tap(find.text('Fanta'));
    await tester.pumpAndSettle();

    expect(
      _assetImage('assets/images/bebidas/fanta-1.35lt.webp'),
      findsOneWidget,
    );
    expect(_assetImage('assets/images/bebidas/coca-1.35.png'), findsNothing);
  });

  testWidgets('Glass Coke image is shown for the Coke glass variant', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: BebidasScreen()));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Coca-Cola Vidrio'));

    expect(
      _assetImage('assets/images/bebidas/coca-vidrio.webp'),
      findsOneWidget,
    );
  });
}
