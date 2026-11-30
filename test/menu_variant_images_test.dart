import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_asadero_dukes/screens/menu/bebidas_screen.dart';
import 'package:app_asadero_dukes/screens/menu/guarniciones_extras_screen.dart';

Finder _assetImage(String assetPath) {
  return find.byWidgetPredicate((widget) {
    if (widget is! Image) return false;
    final image = widget.image;
    return image is AssetImage && image.assetName == assetPath;
  });
}

void main() {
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
