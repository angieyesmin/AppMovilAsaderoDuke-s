import 'package:flutter/material.dart';

class MenuProductCard extends StatelessWidget {
  const MenuProductCard({
    super.key,
    required this.name,
    required this.description,
    required this.price,
    required this.image,
    required this.onAdd,
    this.addButtonKey,
    this.onTap,
    this.options,
    this.badge,
    this.available = true,
    this.statusLabel,
    this.quantity = 0,
  });

  static const Color _red = Color(0xFF9F1D0B);
  static const Color _text = Color(0xFF241815);
  static const Color _muted = Color(0xFF7B6760);

  final String name;
  final String description;
  final num price;
  final Widget image;
  final VoidCallback onAdd;
  final Key? addButtonKey;
  final VoidCallback? onTap;
  final Widget? options;
  final String? badge;
  final bool available;
  final String? statusLabel;
  final int quantity;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: available ? onTap : null,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(
                color: Color(0x10000000),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 98,
                    height: 98,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: image,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: _text,
                                  fontSize: 17,
                                  height: 1.15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            if (badge?.isNotEmpty == true) ...[
                              const SizedBox(width: 5),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFE7CF),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  badge!,
                                  style: const TextStyle(
                                    color: Color(0xFF74451D),
                                    fontSize: 8,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                            if (onTap != null)
                              const Icon(
                                Icons.chevron_right_rounded,
                                color: Color(0xFF806A61),
                                size: 22,
                              ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: _muted,
                            fontSize: 11,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: RichText(
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: '\$${price.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                        color: _red,
                                        fontSize: 19,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    const TextSpan(
                                      text: ' MXN',
                                      style: TextStyle(
                                        color: _text,
                                        fontSize: 9,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (quantity > 0) ...[
                              Container(
                                margin: const EdgeInsets.only(right: 6),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF8EAE4),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '$quantity',
                                  style: const TextStyle(
                                    color: _red,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                            SizedBox(
                              height: 32,
                              child: ElevatedButton.icon(
                                key: addButtonKey,
                                onPressed: available ? onAdd : null,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _red,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(9),
                                  ),
                                ),
                                icon: const Icon(Icons.add, size: 16),
                                label: Text(
                                  available ? 'Agregar' : 'Agotado',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (options != null) ...[const SizedBox(height: 12), options!],
              const SizedBox(height: 4),
              Text(
                statusLabel ?? (available ? 'Disponible' : 'Agotado'),
                style: TextStyle(
                  color: available
                      ? Colors.green.shade800
                      : Colors.red.shade800,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
