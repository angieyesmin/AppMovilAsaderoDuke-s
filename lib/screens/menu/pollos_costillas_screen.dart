import 'dart:async';
import 'package:flutter/material.dart';
import 'package:app_asadero_dukes/config/routes.dart';
import 'package:app_asadero_dukes/models/menu_item.dart';
import 'package:app_asadero_dukes/services/menu_service.dart';
import 'package:app_asadero_dukes/screens/menu/dish_detail_screen.dart';
import 'package:app_asadero_dukes/screens/menu/checkout_screen.dart';
import 'package:app_asadero_dukes/widgets/app_bottom_navigation.dart';

class PollosCostillasScreen extends StatefulWidget {
  const PollosCostillasScreen({super.key});

  @override
  State<PollosCostillasScreen> createState() =>
      _PollosCostillasScreenState();
}

class _PollosCostillasScreenState
    extends State<PollosCostillasScreen> {
  static const Color _background = Color(0xFFF8F1EE);
  static const Color _red = Color(0xFF9F1D0B);
  static const Color _redDark = Color(0xFFB7191B);
  static const Color _orange = Color(0xFFFFB10A);
  static const Color _text = Color(0xFF241815);
  static const Color _muted = Color(0xFF7C655C);

  // Productos obtenidos desde PostgreSQL.
  List<MenuItem> _platillos = [];

  Timer? _timer;
  bool _consultando = false;
  bool _confirmando = false;
  bool _cargando = true;
  String? _error;

  String _selectedFilter = 'Todos';

  final List<CustomizedDishOrder> _cartOrders = [];

  List<String> get _filters => [
        'Todos (${_platillos.length})',
        'Pollos Asados',
        'Costillas a la Leña',
      ];

  @override
  void initState() {
    super.initState();
    _cargarProductos();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted) _cargarProductos(silencioso: true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _cargarProductos({bool silencioso = false}) async {
    if (!mounted || _consultando) return;
    _consultando = true;
    if (!silencioso) {
      setState(() { _cargando = true; _error = null; });
    }
    try {
      final categorias = await MenuService.obtenerCategorias();
      final ids = categorias.map((c) => c.idCategoria).toSet();
      final productos = await MenuService.obtenerProductos(incluirInactivos: true);
      if (!mounted) return;
      setState(() {
        _platillos = productos.where((p) => ids.contains(p.idCategoria) &&
            (p.idCategoria == 1 || p.idCategoria == 2)).toList();
        _error = null;
        _cargando = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() { _error = error.toString(); _cargando = false; });
    } finally {
      _consultando = false;
    }
  }

  Future<MenuItem> _validarProducto(MenuItem dish) async {
    final actual = await MenuService.obtenerProductoPorId(dish.idProducto);
    final categorias = await MenuService.obtenerCategorias();
    if (!categorias.any((c) => c.idCategoria == actual.idCategoria)) {
      throw Exception('La categoría ya no está disponible.');
    }
    if (actual.price != dish.price) {
      throw Exception('El precio cambió. Elimina el producto del carrito y vuelve a seleccionarlo.');
    }
    return actual;
  }

  // Cantidad total de productos del carrito.
  int get _cartCount => _cartOrders.fold<int>(
        0,
        (total, order) => total + order.quantity,
      );

  // Precio total del carrito.
  num get _cartTotal => _cartOrders.fold<num>(
        0,
        (total, order) => total + order.totalPrice,
      );

  // Filtrar productos por categoría.
  List<MenuItem> get _filteredDishes {
    if (_selectedFilter.startsWith('Todos')) {
      return _platillos;
    }

    return _platillos.where((dish) {
      if (_selectedFilter == 'Pollos Asados') {
        return dish.idCategoria == 1;
      }

      if (_selectedFilter == 'Costillas a la Leña') {
        return dish.idCategoria == 2;
      }

      return false;
    }).toList();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: _red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // Abrir pantalla de personalización.
  Future<void> _openDishDetails(MenuItem dish) async {
    if (!dish.activo) { _showMessage('Producto agotado.'); return; }
    final order = await Navigator.of(context)
        .push<CustomizedDishOrder>(
      MaterialPageRoute(
        builder: (_) => DishDetailScreen(
          dish: dish,
          onNavigateToTab: (index) {
            if (index == 1) {
              Navigator.pop(context);
            } else {
              _navigateToTab(index);
            }
          },
        ),
      ),
    );

    if (!mounted || order == null) return;

    _addOrderToCart(order);
  }

  // Agregar producto directamente al carrito.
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
      ),
    );
  }

  Future<void> _addOrderToCart(CustomizedDishOrder order) async {
    try {
      await _validarProducto(order.dish);
    } catch (error) {
      if (mounted) _showMessage(error.toString());
      return;
    }
    if (!mounted) return;
    setState(() {
      _cartOrders.add(order);
    });

    _showMessage(
      '${order.quantity} ${order.dish.name} agregado(s) al carrito.',
    );
  }

  // ==========================================
  // CONFIRMAR PEDIDO
  // ==========================================

  Future<void> _confirmarPedido(
    BuildContext sheetContext,
  ) async {
    if (_cartOrders.isEmpty) {
      _showMessage('Tu carrito está vacío.');
      return;
    }

    if (_confirmando) return;
    _confirmando = true;
    final pedidos = List<CustomizedDishOrder>.of(
      _cartOrders,
    );

    try {
      for (final pedido in pedidos) {
        await _validarProducto(pedido.dish);
      }
    } catch (error) {
      if (mounted) _showMessage(error.toString());
      return;
    } finally {
      _confirmando = false;
    }
    if (!mounted || !sheetContext.mounted) return;
    // Cerrar la ventana del carrito.
    Navigator.pop(sheetContext);

    // Abrir la pantalla de confirmación.
    final confirmado = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => CheckoutScreen(
          orders: pedidos,
        ),
      ),
    );

    if (!mounted) return;

    // Vaciar el carrito solamente cuando
    // el pedido se haya registrado correctamente.
    if (confirmado == true) {
      setState(() {
        _cartOrders.clear();
      });

      _showMessage(
        '¡Tu pedido se registró correctamente!',
      );
    }
  }

  // Diseño del botón de confirmar pedido.
  Widget _buildConfirmOrderButton(
    BuildContext sheetContext,
  ) {
    return SizedBox(
      width: double.infinity,
      child: Material(
        color: const Color(0xFFBE2D13),
        borderRadius: BorderRadius.circular(16),
        elevation: 4,
        shadowColor: const Color(0x40BE2D13),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _confirmarPedido(sheetContext),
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
                    color: Colors.white.withValues(
                      alpha: 0.20,
                    ),
                    borderRadius:
                        BorderRadius.circular(12),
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
                    borderRadius:
                        BorderRadius.circular(8),
                  ),
                  child: Text(
                    '\$${_cartTotal.toStringAsFixed(2)} MXN',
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
    );
  }

  // ==========================================
  // CARRITO DE COMPRAS
  // ==========================================

  void _showCart() {
    if (_cartOrders.isEmpty) {
      _showMessage('Tu carrito está vacío.');
      return;
    }

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: _background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setModalState) {
          return SafeArea(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight:
                    MediaQuery.of(sheetContext).size.height *
                        0.75,
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  20, 0, 20, 20,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tu carrito ($_cartCount)',
                      style: const TextStyle(
                        color: _text,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 12),

                    if (_cartOrders.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(20),
                        child: Center(
                          child: Text(
                            'Tu carrito está vacío.',
                          ),
                        ),
                      )
                    else
                      Flexible(
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: _cartOrders.length,
                          itemBuilder: (context, index) {
                            final order =
                                _cartOrders[index];

                            return ListTile(
                              contentPadding:
                                  EdgeInsets.zero,
                              title: Text(
                                '${order.quantity} × ${order.dish.name}',
                                style: const TextStyle(
                                  fontWeight:
                                      FontWeight.w700,
                                ),
                              ),
                              subtitle: Text(
                                [
                                  '${order.marinade} · ${order.cooking}',

                                  if (order.extras.isNotEmpty)
                                    order.extras.entries
                                        .map(
                                          (extra) =>
                                              '${extra.value} × ${extra.key}',
                                        )
                                        .join(', '),

                                  if (order.notes.isNotEmpty)
                                    'Nota: ${order.notes}',
                                ].join('\n'),
                                maxLines: 3,
                                overflow:
                                    TextOverflow.ellipsis,
                              ),
                              trailing: Row(
                                mainAxisSize:
                                    MainAxisSize.min,
                                children: [
                                  Text(
                                    '\$${order.totalPrice.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      fontWeight:
                                          FontWeight.w700,
                                    ),
                                  ),

                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      color: _red,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _cartOrders
                                            .removeAt(index);
                                      });

                                      setModalState(() {});
                                    },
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
                        'Total: \$${_cartTotal.toStringAsFixed(2)} MXN',
                        style: const TextStyle(
                          color: _red,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Nuevo botón de confirmar pedido.
                    if (_cartOrders.isNotEmpty) ...[
                      _buildConfirmOrderButton(
                        sheetContext,
                      ),

                      const SizedBox(height: 12),
                    ],

                    // Botón de seguir comprando.
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.pop(sheetContext);
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _red,
                          backgroundColor: Colors.white,
                          side: const BorderSide(
                            color: _red,
                            width: 1.2,
                          ),
                          padding:
                              const EdgeInsets.all(14),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Seguir comprando',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                          ),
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

  // Navegación inferior.
  void _navigateToTab(int index) {
    final route = switch (index) {
      0 => AppRoutes.home,
      1 => AppRoutes.menu,
      2 => AppRoutes.nosotros,
      _ => null,
    };

    if (route != null && index != 1) {
      Navigator.pushReplacementNamed(context, route);
      return;
    }

    if (index == 3) {
      _showMessage('Próximamente: contacto.');
    }
  }

  // ==========================================
  // PANTALLA PRINCIPAL
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: RefreshIndicator(
          color: _red,
          onRefresh: _cargarProductos,
          child: SingleChildScrollView(
            physics:
                const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              20, 0, 20, 28,
            ),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 6),

                _buildTopBar(),

                const SizedBox(height: 16),

                Row(
                  children: [
                    Material(
                      color: const Color(0xFFF7EDE8),
                      shape: const CircleBorder(),
                      child: IconButton(
                        onPressed: () {
                          if (Navigator.canPop(context)) {
                            Navigator.pop(context);
                          }
                        },
                        icon: const Icon(
                          Icons.arrow_back,
                          size: 22,
                          color: _text,
                        ),
                      ),
                    ),

                    const SizedBox(width: 4),

                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Pollos & Costillas',
                            style: TextStyle(
                              color: _text,
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                            ),
                          ),

                          const SizedBox(height: 3),

                          Row(
                            children: [
                              const Icon(
                                Icons.circle,
                                color: _orange,
                                size: 9,
                              ),

                              const SizedBox(width: 5),

                              Flexible(
                                child: Text(
                                  _cargando
                                      ? 'Cargando productos...'
                                      : 'Al carbón • ${_platillos.length} opciones',
                                  maxLines: 1,
                                  overflow:
                                      TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: _muted,
                                    fontSize: 12,
                                    fontWeight:
                                        FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Icono del carrito.
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: const BoxDecoration(
                            color: Color(0xFFF7EDE8),
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            onPressed: _showCart,
                            icon: const Icon(
                              Icons.shopping_bag_outlined,
                              color: _text,
                              size: 20,
                            ),
                          ),
                        ),

                        if (_cartCount > 0)
                          Positioned(
                            right: -3,
                            top: -3,
                            child: Container(
                              padding:
                                  const EdgeInsets.all(4),
                              decoration:
                                  const BoxDecoration(
                                color: _red,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '$_cartCount',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight:
                                      FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                _buildPromoBanner(),

                const SizedBox(height: 16),

                _buildFilterTabs(),

                const SizedBox(height: 14),

                // Productos dinámicos.
                if (_cargando)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(40),
                      child: CircularProgressIndicator(
                        color: _red,
                      ),
                    ),
                  )
                else if (_error != null)
                  _buildError()
                else if (_filteredDishes.isEmpty)
                  _buildEmptyProducts()
                else
                  ..._filteredDishes.map(
                    (dish) => Padding(
                      padding: const EdgeInsets.only(
                        bottom: 16,
                      ),
                      child: _DishCard(
                        dish: dish,
                        onTap: () =>
                            _openDishDetails(dish),
                        onAdd: () =>
                            _addDishToCart(dish),
                      ),
                    ),
                  ),

                const SizedBox(height: 18),

                _buildInfoCard(),
              ],
            ),
          ),
        ),
      ),

      bottomNavigationBar: AppBottomNavigation(
        currentIndex: 1,
        onTap: _navigateToTab,
      ),
    );
  }

  // Mensaje de error de conexión.
  Widget _buildError() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.cloud_off_outlined,
            color: _red,
            size: 42,
          ),

          const SizedBox(height: 12),

          const Text(
            'No se pudieron cargar los productos',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _text,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            _error ?? 'Error de conexión.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: _muted,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 14),

          ElevatedButton.icon(
            onPressed: _cargarProductos,
            icon: const Icon(Icons.refresh),
            label: const Text('Reintentar'),
            style: ElevatedButton.styleFrom(
              backgroundColor: _red,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  // Mensaje cuando no existen productos.
  Widget _buildEmptyProducts() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.restaurant_menu,
            color: _muted,
            size: 42,
          ),

          SizedBox(height: 12),

          Text(
            'No hay productos disponibles.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _text,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // Barra superior.
  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              "Asadero Duke's",
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: _text,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),

          const Column(
            crossAxisAlignment:
                CrossAxisAlignment.center,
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

          const SizedBox(width: 20),

          const Icon(
            Icons.local_fire_department_outlined,
            color: _text,
            size: 20,
          ),

          const SizedBox(width: 16),

          Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
              color: _red,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person,
              color: Colors.white,
              size: 18,
            ),
          ),
        ],
      ),
    );
  }

  // Banner promocional.
  Widget _buildPromoBanner() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF4E8E2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: _redDark,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.local_fire_department_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Wrap(
                  crossAxisAlignment:
                      WrapCrossAlignment.center,
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    const Text(
                      '¡Sabor a la Leña!',
                      style: TextStyle(
                        color: _redDark,
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),

                    Container(
                      padding:
                          const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFE2A6),
                        borderRadius:
                            BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Marinado Artesanal',
                        style: TextStyle(
                          color: _text,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 6),

                const Text(
                  'Todas nuestras órdenes incluyen guarniciones caseras calientes y salsas tatemadas al carbón.',
                  style: TextStyle(
                    color: _muted,
                    fontSize: 11,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Filtros de productos.
  Widget _buildFilterTabs() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(
          _filters.length,
          (index) {
            final filter = _filters[index];

            final selected = filter.startsWith('Todos')
                ? _selectedFilter.startsWith('Todos')
                : filter == _selectedFilter;

            final icon = switch (filter) {
              'Pollos Asados' => '🍗',
              'Costillas a la Leña' => '🔥',
              _ => null,
            };

            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedFilter =
                        filter.startsWith('Todos')
                            ? 'Todos'
                            : filter;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? _red
                        : const Color(0xFFF7ECE6),
                    borderRadius:
                        BorderRadius.circular(22),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon != null) ...[
                        Text(
                          icon,
                          style: const TextStyle(
                            fontSize: 11,
                          ),
                        ),

                        const SizedBox(width: 4),
                      ],

                      Text(
                        filter,
                        style: TextStyle(
                          color: selected
                              ? Colors.white
                              : _text,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // Tarjeta de información.
  Widget _buildInfoCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF5EAE4),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: const BoxDecoration(
                  color: Color(0xFFFF9C2D),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.timer_outlined,
                  color: _red,
                  size: 20,
                ),
              ),

              const SizedBox(width: 8),

              const Expanded(
                child: Text(
                  'Hecho al momento con pasión',
                  style: TextStyle(
                    color: _text,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),

          const Padding(
            padding: EdgeInsets.only(
              left: 42,
              top: 2,
            ),
            child: Text(
              'Las costillas se meten a cocinar al momento para garantizar la máxima frescura y jugosidad al carbón. Por favor considera un tiempo estimado de 15 a 25 min.',
              style: TextStyle(
                color: _muted,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ),

          const SizedBox(height: 10),

          Padding(
            padding: const EdgeInsets.only(left: 42),
            child: Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                _infoTag('#ToqueDeLaCasa'),
                _infoTag('Carbón de Encino'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoTag(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFF0E1D9),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: _text,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

// ==========================================
// TARJETA DE PRODUCTO
// ==========================================

class _DishCard extends StatelessWidget {
  const _DishCard({
    required this.dish,
    required this.onTap,
    required this.onAdd,
  });

  final MenuItem dish;
  final VoidCallback onTap;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: dish.activo ? onTap : null,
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
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  _DishImage(dish: dish),

                  const SizedBox(width: 14),

                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                dish.name,
                                maxLines: 2,
                                overflow:
                                    TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color:
                                      Color(0xFF241815),
                                  fontSize: 17,
                                  height: 1.15,
                                  fontWeight:
                                      FontWeight.w800,
                                ),
                              ),
                            ),

                            const Icon(
                              Icons.chevron_right_rounded,
                              color: Color(0xFF806A61),
                              size: 22,
                            ),
                          ],
                        ),

                        const SizedBox(height: 5),

                        Text(
                          dish.description,
                          maxLines: 2,
                          overflow:
                              TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF7B6760),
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
                                overflow:
                                    TextOverflow.clip,
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text:
                                          '\$${dish.price.toStringAsFixed(2)}',
                                      style:
                                          const TextStyle(
                                        color: Color(
                                            0xFF9F1D0B),
                                        fontSize: 19,
                                        fontWeight:
                                            FontWeight.w900,
                                      ),
                                    ),

                                    const TextSpan(
                                      text: ' MXN',
                                      style: TextStyle(
                                        color: Color(
                                            0xFF241815),
                                        fontSize: 9,
                                        fontWeight:
                                            FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            SizedBox(
                              height: 32,
                              child: ElevatedButton.icon(
                                onPressed: dish.activo ? onAdd : null,
                                style:
                                    ElevatedButton.styleFrom(
                                  backgroundColor:
                                      const Color(
                                          0xFF9F1D0B),
                                  foregroundColor:
                                      Colors.white,
                                  elevation: 0,
                                  padding:
                                      const EdgeInsets
                                          .symmetric(
                                    horizontal: 10,
                                  ),
                                  shape:
                                      RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius
                                            .circular(9),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.add,
                                  size: 16,
                                ),
                                label: Text(
                                  dish.activo ? 'Agregar' : 'Agotado',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight:
                                        FontWeight.w800,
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

              const SizedBox(height: 12),

              if (dish.activo) _buildChoiceBar(),
              Text(dish.activo ? 'Disponible' : 'Agotado',
                style: TextStyle(color: dish.activo ? Colors.green.shade800 : Colors.red.shade800,
                  fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChoiceBar() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 9,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFFBF1EB),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Row(
        children: [
          Icon(
            Icons.palette_outlined,
            color: Color(0xFF783318),
            size: 14,
          ),

          SizedBox(width: 6),

          Text(
            'Marina...',
            style: TextStyle(
              color: Color(0xFF241815),
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),

          SizedBox(width: 8),

          Expanded(
            child: Text(
              'Mantequilla, Chimi, BBQ o Tama...',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Color(0xFF783318),
                fontSize: 9,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

          SizedBox(width: 6),

          Text(
            'A escoger',
            style: TextStyle(
              color: Color(0xFF241815),
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// IMAGEN DINÁMICA DEL PRODUCTO
// ==========================================

class _DishImage extends StatelessWidget {
  const _DishImage({
    required this.dish,
  });

  final MenuItem dish;

  bool get _isChicken =>
      dish.idCategoria == 1 ||
      dish.category == 'Pollos Asados';

  // Imagen alternativa cuando no existe imagen_url.
  Widget _placeholder() {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: _isChicken
              ? const [
                  Color(0xFFCA8D55),
                  Color(0xFF4A281C),
                ]
              : const [
                  Color(0xFF755146),
                  Color(0xFF2E211D),
                ],
        ),
      ),
      child: Center(
        child: Icon(
          _isChicken
              ? Icons.restaurant
              : Icons.outdoor_grill,
          color: const Color(0xFFFFD29A),
          size: 42,
        ),
      ),
    );
  }

  
  Widget _buildProductImage() {
    final imageUrl = (dish.imageUrl ?? '')
        .trim()
        .replaceAll('\\', '/');

    // Verificar la dirección recibida del backend.
    debugPrint(
      'Producto: ${dish.name} | Imagen: $imageUrl',
    );

    // Producto sin imagen.
    if (imageUrl.isEmpty) {
      return _placeholder();
    }

    // Imagen local de Flutter.
    if (imageUrl.startsWith('assets/')) {
      return Image.asset(
        imageUrl,
        width: 98,
        height: 98,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          debugPrint(
            'Error al cargar imagen local: $imageUrl',
          );

          debugPrint('Detalle del error: $error');

          return _placeholder();
        },
      );
    }

    // Imagen externa de un servidor.
    if (imageUrl.startsWith('http://') ||
        imageUrl.startsWith('https://')) {
      return Image.network(
        imageUrl,
        width: 98,
        height: 98,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          debugPrint(
            'Error al cargar imagen externa: $imageUrl',
          );

          debugPrint('Detalle del error: $error');

          return _placeholder();
        },
        loadingBuilder: (
          context,
          child,
          loadingProgress,
        ) {
          if (loadingProgress == null) {
            return child;
          }

          return _placeholder();
        },
      );
    }

    debugPrint('Dirección de imagen inválida: $imageUrl');

    return _placeholder();
  }


  @override
  Widget build(BuildContext context) {
    final badge = dish.badge.trim().isNotEmpty
        ? dish.badge
        : (_isChicken ? 'Pollo' : 'Costilla');

    return SizedBox(
      width: 98,
      height: 98,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Stack(
          fit: StackFit.expand,
          children: [
            _buildProductImage(),

            Positioned(
              left: 4,
              bottom: 4,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(
                    alpha: 0.92,
                  ),
                  borderRadius:
                      BorderRadius.circular(4),
                ),
                child: Text(
                  badge,
                  style: const TextStyle(
                    color: Color(0xFF241815),
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}