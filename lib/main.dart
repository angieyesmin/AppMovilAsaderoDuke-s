import 'package:flutter/material.dart';

import 'config/routes.dart';

import 'screens/auth/login_screen.dart';
import 'screens/menu/bebidas_screen.dart';
import 'screens/menu/guarniciones_extras_screen.dart';
import 'screens/menu/menu_screen.dart';
import 'screens/nosotros/nosotros_screen.dart';
import 'screens/profile/mis_pedidos_screen.dart';

void main() {
  runApp(const AsaderoDukesApp());
}

class AsaderoDukesApp extends StatelessWidget {
  const AsaderoDukesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Asadero Duke's",
      theme: ThemeData(useMaterial3: true, fontFamily: 'Roboto'),
      routes: {
        AppRoutes.menu: (context) => const MenuScreen(),
        AppRoutes.guarniciones: (context) => const GuarnicionesExtrasScreen(),
        AppRoutes.bebidas: (context) => const BebidasScreen(),
        AppRoutes.nosotros: (context) => const NosotrosScreen(),
        AppRoutes.misPedidos: (context) => const MisPedidosScreen(),
      },
      home: const LoginScreen(),
    );
  }
}
