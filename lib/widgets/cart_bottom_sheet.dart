import 'package:flutter/material.dart';

class CartSheetItem {
  const CartSheetItem({
    required this.name,
    required this.quantity,
    required this.totalPrice,
    this.details = const [],
  });

  final String name;
  final int quantity;
  final num totalPrice;
  final List<CartSheetDetail> details;
}

class CartSheetDetail {
  const CartSheetDetail({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;
}

void showCartBottomSheet({
  required BuildContext context,
  required List<CartSheetItem> items,
  required ValueChanged<int> onDecrease,
  required Future<void> Function() onConfirm,
}) {
  const background = Color(0xFFFFF8F5);
  const red = Color(0xFF9F1D0B);
  const text = Color(0xFF241815);
  const muted = Color(0xFF7C655C);
  final cartItems = List<CartSheetItem>.of(items);

  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) => StatefulBuilder(
      builder: (sheetContext, setModalState) {
        final itemCount = cartItems.fold<int>(
          0,
          (count, item) => count + item.quantity,
        );
        final total = cartItems.fold<num>(
          0,
          (amount, item) => amount + item.totalPrice,
        );

        void decreaseItem(int index) {
          final item = cartItems[index];
          onDecrease(index);
          setModalState(() {
            if (item.quantity <= 1) {
              cartItems.removeAt(index);
            } else {
              final unitPrice = item.totalPrice / item.quantity;
              cartItems[index] = CartSheetItem(
                name: item.name,
                quantity: item.quantity - 1,
                totalPrice: item.totalPrice - unitPrice,
                details: item.details,
              );
            }
          });
        }

        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(sheetContext).size.height * 0.75,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tu carrito ($itemCount)',
                    style: const TextStyle(
                      color: text,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (cartItems.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(child: Text('Tu carrito está vacío.')),
                    )
                  else
                    Flexible(
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: cartItems.length,
                        itemBuilder: (context, index) {
                          final item = cartItems[index];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: const Color(0xFFEFE3DD),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${item.quantity} × ${item.name}',
                                        style: const TextStyle(
                                          color: text,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: item.quantity > 1
                                          ? 'Quitar una unidad'
                                          : 'Quitar producto',
                                      icon: Icon(
                                        item.quantity > 1
                                            ? Icons.remove_circle_outline
                                            : Icons.delete_outline,
                                        color: red,
                                      ),
                                      onPressed: () => decreaseItem(index),
                                    ),
                                  ],
                                ),
                                for (final detail in item.details)
                                  _cartDetailLine(detail, muted, red),
                                const SizedBox(height: 8),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    '\$${item.totalPrice.toStringAsFixed(2)} MXN',
                                    style: const TextStyle(
                                      color: red,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  const Divider(),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'Total: \$${total.toStringAsFixed(2)} MXN',
                      style: const TextStyle(
                        color: red,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (cartItems.isNotEmpty) ...[
                    SizedBox(
                      width: double.infinity,
                      child: Material(
                        color: const Color(0xFFBE2D13),
                        borderRadius: BorderRadius.circular(16),
                        elevation: 4,
                        shadowColor: const Color(0x40BE2D13),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () async {
                            Navigator.pop(sheetContext);
                            await onConfirm();
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.20),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.check_rounded,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'CONFIRMAR PEDIDO',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                      SizedBox(height: 3),
                                      Text(
                                        'Para llevar o domicilio',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF9F210C),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '\$${total.toStringAsFixed(2)} MXN',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 5),
                                const Icon(
                                  Icons.chevron_right_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(sheetContext),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: red,
                        backgroundColor: Colors.white,
                        side: const BorderSide(color: red, width: 1.2),
                        padding: const EdgeInsets.all(14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Seguir comprando',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}

Widget _cartDetailLine(CartSheetDetail detail, Color muted, Color red) {
  return Padding(
    padding: const EdgeInsets.only(top: 5),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(detail.icon, size: 17, color: red),
        const SizedBox(width: 7),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '${detail.label}: ',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                TextSpan(text: detail.value),
              ],
            ),
            style: TextStyle(color: muted, fontSize: 13, height: 1.3),
          ),
        ),
      ],
    ),
  );
}
