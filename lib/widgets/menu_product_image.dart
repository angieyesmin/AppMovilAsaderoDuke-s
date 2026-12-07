import 'package:flutter/material.dart';

import '../models/menu_item.dart';

class MenuProductImage extends StatelessWidget {
  const MenuProductImage({
    required this.product,
    required this.width,
    required this.height,
    this.placeholder,
    super.key,
  });

  final MenuItem product;
  final double width;
  final double height;
  final Widget? placeholder;

  Widget _placeholder() {
    return placeholder ??
        Container(
          width: width,
          height: height,
          color: const Color(0xFFF7ECE6),
          child: const Icon(
            Icons.restaurant_menu,
            color: Color(0xFF9F1D0B),
            size: 36,
          ),
        );
  }

  Widget _localImage(String assetPath) {
    return Image.asset(
      assetPath,
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => _placeholder(),
    );
  }

  Widget _fallback() {
    final assetPath = product.imagenAssetLocal;
    return assetPath == null ? _placeholder() : _localImage(assetPath);
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl = product.imageUrl?.trim() ?? '';

    if (imageUrl.startsWith('assets/')) {
      return _localImage(imageUrl);
    }

    if (imageUrl.startsWith('http://') || imageUrl.startsWith('https://')) {
      return Image.network(
        imageUrl,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _fallback(),
        loadingBuilder: (context, child, loadingProgress) =>
            loadingProgress == null ? child : _fallback(),
      );
    }

    return _fallback();
  }
}
