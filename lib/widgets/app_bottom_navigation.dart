import 'package:flutter/material.dart';

import '../config/routes.dart';
import '../services/auth_service.dart';

class AppBottomNavigation extends StatelessWidget {
  const AppBottomNavigation({
    required this.currentIndex,
    required this.onTap,
    super.key,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const _labels = ['Menú', 'Nosotros', 'Mis pedidos'];

  static const _icons = [
    Icons.restaurant_menu,
    Icons.outdoor_grill_outlined,
    Icons.receipt_long_outlined,
  ];

  void _handleTap(BuildContext context, int index) {
    if (index != 2) {
      onTap(index);
      return;
    }

    if (currentIndex == 2) return;

    if (!AuthService.sesionActiva) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Debes iniciar sesión para consultar tus pedidos.'),
        ),
      );
      return;
    }

    Navigator.of(context).pushNamed(AppRoutes.misPedidos);
  }

  @override
  Widget build(BuildContext context) {
    const activeColor = Color(0xFF9F1D0B);
    const inactiveColor = Color(0xFF745B51);

    return Container(
      height: 62,
      decoration: const BoxDecoration(
        color: Color(0xFFFFFDFC),
        border: Border(top: BorderSide(color: Color(0xFFEFE3DD))),
      ),
      child: Row(
        children: List.generate(_labels.length, (index) {
          final selected = currentIndex == index;

          return Expanded(
            child: InkWell(
              onTap: () => _handleTap(context, index),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _icons[index],
                    color: selected ? activeColor : inactiveColor,
                    size: 18,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    _labels[index],
                    style: TextStyle(
                      color: selected ? activeColor : inactiveColor,
                      fontSize: 9,
                      fontWeight: selected ? FontWeight.w900 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
