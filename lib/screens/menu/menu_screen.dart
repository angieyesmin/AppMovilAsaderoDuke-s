
import 'dart:async';

import 'package:flutter/material.dart';

import '../../models/menu_item.dart';
import '../../services/menu_service.dart';
import '../../config/routes.dart';
import '../../widgets/app_bottom_navigation.dart';
import 'checkout_screen.dart';
import 'dish_detail_screen.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({
    super.key,
    this.idCategoria,
    this.titulo = 'Menú',
  });

  final int? idCategoria;
  final String titulo;

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  static const rojo = Color(0xFF9F1D0B);

  List<MenuItem> productos = [];

  final Map<int, int> cantidades = {};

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

    timer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => cargar(),
    );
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
      final categorias =
          await MenuService.obtenerCategorias();

      final ids = categorias
          .map((c) => c.idCategoria)
          .toSet();

      final lista =
          await MenuService.obtenerProductos(
        incluirInactivos: true,
      );

      if (!mounted) return;

      setState(() {
        productos = lista.where((p) {
          return ids.contains(p.idCategoria) &&
              (widget.idCategoria == null ||
                  p.idCategoria == widget.idCategoria);
        }).toList();

        cantidades.removeWhere(
          (id, _) => !productos.any(
            (p) => p.idProducto == id && p.activo,
          ),
        );

        error = null;
        cargando = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          error = 'No se pudo actualizar el catálogo.';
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

  num get total => productos.fold<num>(
        0,
        (s, p) =>
            s +
            p.price *
                (cantidades[p.idProducto] ?? 0),
      );

  // ==========================================
  // CONFIRMAR PEDIDO
  // ==========================================

  Future<void> comprar() async {
    if (confirmando ||
        error != null ||
        cantidades.isEmpty) {
      return;
    }

    setState(() => confirmando = true);

    try {
      final categorias =
          await MenuService.obtenerCategorias();

      final ids = categorias
          .map((c) => c.idCategoria)
          .toSet();

      final pedidos = <CustomizedDishOrder>[];

      for (final p in productos.where(
        (p) => cantidades.containsKey(p.idProducto),
      )) {
        final actual =
            await MenuService.obtenerProductoPorId(
          p.idProducto,
        );

        if (!actual.activo ||
            !ids.contains(actual.idCategoria) ||
            actual.price != p.price) {
          throw Exception(
            'La disponibilidad o el precio cambió. '
            'Revisa tu carrito.',
          );
        }

        final cantidad = cantidades[p.idProducto];

        if (cantidad == null || cantidad < 1) {
          continue;
        }

        pedidos.add(
          CustomizedDishOrder(
            dish: actual,
            quantity: cantidad,
            marinade: '',
            cooking: '',
            extras: const <String, int>{},
            notes: '',
            totalPrice: actual.price * cantidad,
          ),
        );
      }

      if (!mounted || pedidos.isEmpty) return;

      final ok = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => CheckoutScreen(
            orders: pedidos,
          ),
        ),
      );

      if (mounted && ok == true) {
        setState(cantidades.clear);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => confirmando = false);
        cargar();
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

      // ENCABEZADO

      appBar: AppBar(
        title: Text(widget.titulo),
        foregroundColor: rojo,
        actions: [
          IconButton(
            onPressed: cargar,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),

      // CONTENIDO

      body: Column(
        children: [
          // MENSAJE DE ERROR

          if (error != null)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                error!,
                style: const TextStyle(
                  color: rojo,
                ),
              ),
            ),

          // LISTADO DE PRODUCTOS

          Expanded(
            child: cargando
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : productos.isEmpty
                    ? const Center(
                        child: Text(
                          'No hay productos disponibles '
                          'en esta categoría.',
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: cargar,
                        child: ListView.builder(
                          padding:
                              const EdgeInsets.all(16),
                          itemCount: productos.length,
                          itemBuilder: (_, i) {
                            final p = productos[i];

                            final cantidad =
                                cantidades[p.idProducto] ??
                                    0;

                            final disponible =
                                p.activo &&
                                error == null &&
                                !confirmando;

                            return Card(
                              color: Colors.white,
                              margin:
                                  const EdgeInsets.only(
                                bottom: 12,
                              ),
                              child: Padding(
                                padding:
                                    const EdgeInsets.all(
                                  14,
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.restaurant_menu,
                                      color: rojo,
                                      size: 36,
                                    ),

                                    const SizedBox(
                                      width: 12,
                                    ),

                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment
                                                .start,
                                        children: [
                                          // NOMBRE

                                          Text(
                                            p.name,
                                            style:
                                                const TextStyle(
                                              fontWeight:
                                                  FontWeight
                                                      .bold,
                                              fontSize: 16,
                                            ),
                                          ),

                                          // DESCRIPCIÓN

                                          Text(
                                            p.description,
                                          ),

                                          // PRECIO

                                          Text(
                                            p.precioFormateado,
                                            style:
                                                const TextStyle(
                                              color: rojo,
                                              fontWeight:
                                                  FontWeight
                                                      .bold,
                                            ),
                                          ),

                                          // DISPONIBILIDAD

                                          Text(
                                            p.activo
                                                ? 'Disponible'
                                                : 'Agotado',
                                            style: TextStyle(
                                              color: p.activo
                                                  ? Colors
                                                      .green
                                                      .shade800
                                                  : rojo,
                                            ),
                                          ),

                                          // CANTIDAD

                                          Row(
                                            children: [
                                              IconButton(
                                                onPressed:
                                                    cantidad ==
                                                                0 ||
                                                            confirmando
                                                        ? null
                                                        : () {
                                                            setState(
                                                              () {
                                                                if (cantidad ==
                                                                    1) {
                                                                  cantidades
                                                                      .remove(
                                                                    p.idProducto,
                                                                  );
                                                                } else {
                                                                  cantidades[
                                                                      p.idProducto] =
                                                                      cantidad -
                                                                          1;
                                                                }
                                                              },
                                                            );
                                                          },
                                                icon:
                                                    const Icon(
                                                  Icons.remove,
                                                ),
                                              ),

                                              Text(
                                                '$cantidad',
                                              ),

                                              IconButton(
                                                onPressed:
                                                    disponible &&
                                                            cantidad <
                                                                100
                                                        ? () {
                                                            setState(
                                                              () {
                                                                cantidades[
                                                                    p.idProducto] =
                                                                    cantidad +
                                                                        1;
                                                              },
                                                            );
                                                          }
                                                        : null,
                                                icon:
                                                    const Icon(
                                                  Icons.add,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),

          // BOTÓN CONFIRMAR PEDIDO

          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: rojo,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: cantidades.isEmpty ||
                          error != null ||
                          confirmando
                      ? null
                      : comprar,
                  child: Text(
                    'Confirmar pedido · '
                    '\$${total.toStringAsFixed(2)}',
                  ),
                ),
              ),
            ),
          ),
        ],
      ),

      // ==========================================
      // BARRA DE NAVEGACIÓN INFERIOR
      // ==========================================

      bottomNavigationBar: AppBottomNavigation(
        currentIndex: 1,
        onTap: (index) {
          if (index == 0) {
            Navigator.pushReplacementNamed(
              context,
              AppRoutes.home,
            );
          }

          if (index == 1 &&
              widget.idCategoria != null) {
            Navigator.pushReplacementNamed(
              context,
              AppRoutes.menu,
            );
          }

          if (index == 2) {
            Navigator.pushReplacementNamed(
              context,
              AppRoutes.nosotros,
            );
          }
        },
      ),
    );
  }
}
