import 'dart:async';

import 'package:flutter/material.dart';

import '../../models/menu_item.dart';
import '../../services/menu_service.dart';
import '../../config/routes.dart';
import '../../widgets/app_brand_widgets.dart';
import '../../widgets/app_bottom_navigation.dart';
import '../../widgets/cart_bottom_sheet.dart';
import '../../widgets/menu_product_image.dart';
import '../../widgets/menu_product_card.dart';
import 'checkout_screen.dart';
import 'dish_detail_screen.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key, this.idCategoria, this.titulo = 'Menú'});

  final int? idCategoria;
  final String titulo;

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  static const Color _red = Color(0xFF9F1D0B);
  static const Color _redDark = Color(0xFFB7191B);
  static const Color _text = Color(0xFF241815);
  static const Color _muted = Color(0xFF7C655C);

  List<MenuItem> productos = [];

  final List<CustomizedDishOrder> _cartOrders = [];

  Timer? timer;

  bool consultando = false;
  bool cargando = true;
  bool confirmando = false;

  String? error;

  // ==========================================
  // INICIALIZAR PANTALLA
  // ==========================================

  @override
  void initState() {
    super.initState();

    cargar();

    timer = Timer.periodic(const Duration(seconds: 5), (_) => cargar());
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  // ==========================================
  // CARGAR PRODUCTOS DESDE POSTGRESQL
  // ==========================================

  Future<void> cargar() async {
    if (consultando || !mounted) return;

    consultando = true;

    try {
      final categorias = await MenuService.obtenerCategorias();

      final ids = categorias.map((c) => c.idCategoria).toSet();

      final lista = await MenuService.obtenerProductos(incluirInactivos: true);

      if (!mounted) return;

      setState(() {
        productos = lista.where((p) {
          return ids.contains(p.idCategoria) &&
              (widget.idCategoria == null ||
                  p.idCategoria == widget.idCategoria);
        }).toList();

        _cartOrders.removeWhere(
          (order) => !productos.any(
            (product) =>
                product.idProducto == order.dish.idProducto && product.activo,
          ),
        );

        error = null;
        cargando = false;
      });
    } catch (loadError) {
      if (mounted) {
        setState(() {
          error = loadError.toString().replaceFirst('Exception: ', '');
          cargando = false;
        });
      }
    } finally {
      consultando = false;
    }
  }

  // ==========================================
  // CALCULAR TOTAL DEL CARRITO
  // ==========================================

  int get _cartCount =>
      _cartOrders.fold<int>(0, (count, order) => count + order.quantity);

  List<MenuItem> get _orderedProducts {
    final ordered = productos.where((product) {
      return widget.idCategoria != null ||
          product.name.trim().toLowerCase() != 'marinado extra';
    }).toList();
    ordered.sort((first, second) {
      final categoryComparison = _categoryRank(first.category)
          .compareTo(_categoryRank(second.category));
      if (categoryComparison != 0) return categoryComparison;
      return first.idProducto.compareTo(second.idProducto);
    });
    return ordered;
  }

  int _categoryRank(String category) {
    final normalized = category
        .toLowerCase()
        .replaceAll('á', 'a')
        .replaceAll('é', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ú', 'u');
    if (normalized.contains('pollo')) return 0;
    if (normalized.contains('costilla')) return 1;
    if (normalized.contains('guarnicion')) return 2;
    if (normalized.contains('bebida') || normalized.contains('refresco')) {
      return 3;
    }
    return 4;
  }

  String _sectionTitle(String category) {
    return switch (_categoryRank(category)) {
      0 => 'Pollos Asados',
      1 => 'Costillas a la Leña',
      2 => 'Guarniciones',
      3 => 'Bebidas',
      _ => category,
    };
  }

  List<Widget> _buildProductSections() {
    final sections = <Widget>[];
    String? currentSection;

    for (final product in _orderedProducts) {
      final section = _sectionTitle(product.category);
      if (section != currentSection) {
        currentSection = section;
        sections.add(_buildSectionHeading(section));
      }

      sections.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _MenuProductCard(
            product: product,
            quantity: _cartOrders
                .where((order) => order.dish.idProducto == product.idProducto)
                .fold<int>(0, (count, order) => count + order.quantity),
            onTap: _isCustomizable(product)
                ? () => _openDishDetails(product)
                : null,
            onAdd: () => _addDishToCart(product),
          ),
        ),
      );
    }

    return sections;
  }

  bool _isCustomizable(MenuItem product) {
    final category = product.category.toLowerCase();
    return category.contains('pollo') || category.contains('costilla');
  }

  void _addDishToCart(MenuItem dish) {
    _addOrderToCart(
      CustomizedDishOrder(
        dish: dish,
        quantity: 1,
        marinade: 'Natural (Sal y pimienta base)',
        cooking: 'Doradito Crujiente',
        extras: const <String, int>{},
        notes: '',
        totalPrice: dish.price,
        baseUnitPrice: dish.price,
      ),
    );
  }

  bool _canCombineOrders(
    CustomizedDishOrder first,
    CustomizedDishOrder second,
  ) {
    return first.dish.idProducto == second.dish.idProducto &&
        first.marinade == second.marinade &&
        first.cooking == second.cooking &&
        first.notes == second.notes &&
        first.baseUnitPrice == second.baseUnitPrice &&
        first.extras.length == second.extras.length &&
        first.extras.entries.every(
          (entry) => second.extras[entry.key] == entry.value,
        );
  }

  void _addOrderToCart(CustomizedDishOrder order) {
    final existingIndex = _cartOrders.indexWhere(
      (existing) => _canCombineOrders(existing, order),
    );
    if (order.quantity < 1 ||
        order.quantity > 100 ||
        (existingIndex >= 0 &&
            _cartOrders[existingIndex].quantity + order.quantity > 100)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Puedes agregar hasta 100 unidades por producto.'),
          backgroundColor: _red,
        ),
      );
      return;
    }

    setState(() {
      if (existingIndex == -1) {
        _cartOrders.add(order);
      } else {
        final existing = _cartOrders[existingIndex];
        _cartOrders[existingIndex] = CustomizedDishOrder(
          dish: existing.dish,
          quantity: existing.quantity + order.quantity,
          marinade: existing.marinade,
          cooking: existing.cooking,
          extras: existing.extras,
          notes: existing.notes,
          totalPrice: existing.totalPrice + order.totalPrice,
          baseUnitPrice: existing.baseUnitPrice ?? order.baseUnitPrice,
        );
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${order.dish.name} agregado al carrito.'),
        backgroundColor: _red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _removeOneOrder(int index) {
    if (index < 0 || index >= _cartOrders.length) return;
    setState(() {
      final order = _cartOrders[index];
      if (order.quantity <= 1) {
        _cartOrders.removeAt(index);
      } else {
        final unitPrice =
            order.baseUnitPrice ?? order.totalPrice / order.quantity;
        _cartOrders[index] = CustomizedDishOrder(
          dish: order.dish,
          quantity: order.quantity - 1,
          marinade: order.marinade,
          cooking: order.cooking,
          extras: order.extras,
          notes: order.notes,
          totalPrice: order.totalPrice - unitPrice,
          baseUnitPrice: order.baseUnitPrice,
        );
      }
    });
  }

  void _showCart() {
    if (_cartOrders.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tu carrito está vacío.'),
          backgroundColor: _red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    showCartBottomSheet(
      context: context,
      items: _cartOrders
          .map(
            (order) => CartSheetItem(
              name: order.dish.name,
              quantity: order.quantity,
              totalPrice: order.totalPrice,
              details: [
                if (order.marinade.isNotEmpty)
                  CartSheetDetail(
                    icon: Icons.restaurant_menu,
                    label: 'Marinado',
                    value: order.marinade,
                  ),
                if (order.cooking.isNotEmpty)
                  CartSheetDetail(
                    icon: Icons.outdoor_grill,
                    label: 'Cocción',
                    value: order.cooking,
                  ),
                if (order.extras.isNotEmpty)
                  CartSheetDetail(
                    icon: Icons.add_circle_outline,
                    label: 'Extras',
                    value: order.extras.entries
                        .map((extra) => '${extra.value} × ${extra.key}')
                        .join(', '),
                  ),
                if (order.notes.isNotEmpty)
                  CartSheetDetail(
                    icon: Icons.notes_outlined,
                    label: 'Nota',
                    value: order.notes,
                  ),
              ],
            ),
          )
          .toList(),
      onDecrease: _removeOneOrder,
      onConfirm: comprar,
    );
  }

  Future<void> _openDishDetails(MenuItem dish) async {
    if (!dish.activo) return;
    final order = await Navigator.of(context).push<CustomizedDishOrder>(
      MaterialPageRoute(
        builder: (_) =>
            DishDetailScreen(dish: dish, onNavigateToTab: _navigateToTab),
      ),
    );
    if (!mounted || order == null) return;
    _addOrderToCart(order);
  }

  void _navigateToTab(int index) {
    final route = switch (index) {
      0 => AppRoutes.menu,
      1 => AppRoutes.nosotros,
      _ => null,
    };
    if (route != null && index != 0) {
      Navigator.pushReplacementNamed(context, route);
    }
  }

  // ==========================================
  // CONFIRMAR PEDIDO
  // ==========================================

  Future<void> comprar() async {
    if (confirmando || _cartOrders.isEmpty) return;
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error!), backgroundColor: _red));
      return;
    }

    setState(() => confirmando = true);

    try {
      final categories = await MenuService.obtenerCategorias();
      final categoryIds = categories.map((c) => c.idCategoria).toSet();
      final orders = <CustomizedDishOrder>[];

      for (final order in _cartOrders) {
        final actual = await MenuService.obtenerProductoPorId(
          order.dish.idProducto,
        );

        if (!actual.activo ||
            !categoryIds.contains(actual.idCategoria) ||
            actual.price != order.dish.price) {
          throw Exception(
            'La disponibilidad o el precio cambió. '
            'Revisa tu carrito.',
          );
        }

        orders.add(
          CustomizedDishOrder(
            dish: actual,
            quantity: order.quantity,
            marinade: order.marinade,
            cooking: order.cooking,
            extras: order.extras,
            notes: order.notes,
            totalPrice: order.totalPrice,
            baseUnitPrice: order.baseUnitPrice,
          ),
        );
      }

      if (!mounted || orders.isEmpty) return;

      final ok = await Navigator.push<bool>(
        context,
        MaterialPageRoute(builder: (_) => CheckoutScreen(orders: orders)),
      );

      if (mounted && ok == true) {
        setState(_cartOrders.clear);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceFirst('Exception: ', '')),
            backgroundColor: _red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => confirmando = false);
      }
    }
  }

  // ==========================================
  // DISEÑO DE LA PANTALLA
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F5),
      body: SafeArea(
        child: RefreshIndicator(
          color: _red,
          onRefresh: cargar,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
            children: [
              _buildBrandBar(),
              const SizedBox(height: 16),
              _buildTitleBar(),
              const SizedBox(height: 14),
              _buildPromoBanner(),
              const SizedBox(height: 18),
              if (error != null) _buildError(),
              if (cargando)
                const Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(child: CircularProgressIndicator(color: _red)),
                )
              else if (productos.isEmpty)
                _buildEmptyState()
              else
                ..._buildProductSections(),
              const SizedBox(height: 6),
              _buildInfoCard(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: 0,
        onTap: _navigateToTab,
      ),
    );
  }

  Widget _buildBrandBar() {
    return Row(
      children: [
        const AppBrandLogo(),
        const SizedBox(width: 9),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Duke's",
                style: TextStyle(
                  color: _red,
                  fontSize: 19,
                  height: 1.05,
                  fontWeight: FontWeight.w900,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'MENÚ',
                style: TextStyle(
                  color: _text,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Actualizar menú',
          onPressed: cargar,
          icon: const Icon(Icons.refresh, color: _text),
        ),
        AppProfileButton(onPressed: () => openUserProfile(context)),
      ],
    );
  }

  Widget _buildTitleBar() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.titulo,
                style: const TextStyle(
                  color: _text,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                cargando
                    ? 'Sabor a la leña • Cargando productos...'
                    : 'Sabor a la leña • ${productos.length} productos',
                style: const TextStyle(color: _muted, fontSize: 12),
              ),
            ],
          ),
        ),
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: Color(0xFFF7EDE8),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                tooltip: 'Abrir carrito',
                onPressed: _showCart,
                icon: const Icon(Icons.shopping_bag_outlined, color: _text),
              ),
            ),
            if (_cartCount > 0)
              Positioned(
                right: -3,
                top: -3,
                child: Container(
                  padding: const EdgeInsets.all(5),
                  decoration: const BoxDecoration(
                    color: _red,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$_cartCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildPromoBanner() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFFF4E8E2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _redDark,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.local_fire_department_rounded,
              color: Colors.white,
              size: 23,
            ),
          ),
          const SizedBox(width: 11),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '¡Sabor a la Leña!',
                  style: TextStyle(
                    color: _redDark,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Pollos, costillas, guarniciones y bebidas para disfrutar.',
                  style: TextStyle(color: _muted, fontSize: 12, height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeading(String title) {
    final (icon, caption) = switch (_categoryRank(title)) {
      0 => (Icons.restaurant, 'AL CARBÓN'),
      1 => (Icons.outdoor_grill, 'A LA LEÑA'),
      2 => (Icons.soup_kitchen_outlined, 'HECHO EN CASA'),
      3 => (Icons.local_drink_outlined, 'BIEN FRÍAS'),
      _ => (Icons.restaurant_menu, 'MENÚ'),
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 8, 2, 10),
      child: Row(
        children: [
          Icon(icon, color: _red, size: 19),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: _text,
                fontSize: 17,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          Text(
            caption,
            style: const TextStyle(
              color: _muted,
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(Icons.cloud_off_outlined, color: _red),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              error!,
              style: const TextStyle(color: _text, fontSize: 12),
            ),
          ),
          IconButton(
            tooltip: 'Reintentar',
            onPressed: cargar,
            icon: const Icon(Icons.refresh, color: _red),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Padding(
      padding: EdgeInsets.all(32),
      child: Column(
        children: [
          Icon(Icons.restaurant_menu, color: _muted, size: 42),
          SizedBox(height: 10),
          Text(
            'No hay productos disponibles en esta categoría.',
            textAlign: TextAlign.center,
            style: TextStyle(color: _text, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFFF5EAE4),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Row(
        children: [
          Icon(Icons.local_fire_department_outlined, color: _red, size: 26),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Preparamos nuestros productos al momento con ingredientes frescos y el auténtico toque de Duke’s.',
              style: TextStyle(color: _muted, fontSize: 12, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuProductCard extends StatelessWidget {
  const _MenuProductCard({
    required this.product,
    required this.quantity,
    required this.onTap,
    required this.onAdd,
  });

  final MenuItem product;
  final int quantity;
  final VoidCallback? onTap;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return MenuProductCard(
      name: product.name,
      description: product.description,
      price: product.price,
      image: MenuProductImage(product: product, width: 98, height: 98),
      onAdd: onAdd,
      addButtonKey: ValueKey('menu-add-${product.idProducto}'),
      onTap: onTap,
      available: product.activo,
      quantity: quantity,
    );
  }
}
