
import 'package:flutter/material.dart';

import 'package:app_asadero_dukes/models/pedido.dart';
import 'package:app_asadero_dukes/services/auth_service.dart';
import 'package:app_asadero_dukes/services/pedido_service.dart';
import 'package:app_asadero_dukes/screens/menu/dish_detail_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({
    super.key,
    required this.orders,
  });

  final List<CustomizedDishOrder> orders;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  static const Color _background = Color(0xFFF8F1EE);
  static const Color _red = Color(0xFF9F1D0B);
  static const Color _orange = Color(0xFFFFB10A);
  static const Color _text = Color(0xFF241815);
  static const Color _muted = Color(0xFF7C655C);

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _direccionController =
      TextEditingController();

  final TextEditingController _observacionesController =
      TextEditingController();

  String _tipoPedido = 'Para llevar';
  String _metodoPago = 'Efectivo';

  bool _procesando = false;

  bool get _esDomicilio => _tipoPedido == 'Domicilio';

  num get _subtotal => widget.orders.fold<num>(
        0,
        (total, order) => total + order.totalPrice,
      );

  int get _cantidadProductos => widget.orders.fold<int>(
        0,
        (total, order) => total + order.quantity,
      );

  @override
  void dispose() {
    _direccionController.dispose();
    _observacionesController.dispose();
    super.dispose();
  }

  // ==========================================
  // MOSTRAR MENSAJES
  // ==========================================

  void _mostrarMensaje(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: _red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ==========================================
  // PREPARAR PRODUCTOS
  // ==========================================

  List<Map<String, dynamic>> _prepararProductos() {
    return widget.orders.map((order) {
      final notas = <String>[
        'Marinado: ${order.marinade}',
        'Cocción: ${order.cooking}',
        if (order.extras.isNotEmpty)
          'Extras: ${order.extras.entries.map(
                (extra) => '${extra.value} x ${extra.key}',
              ).join(', ')}',
        if (order.notes.trim().isNotEmpty)
          'Nota: ${order.notes.trim()}',
      ];

      return <String, dynamic>{
        'id_producto': order.dish.idProducto,
        'cantidad': order.quantity,
        'nota': notas.join(' | '),
      };
    }).toList();
  }

  // ==========================================
  // PREPARAR OBSERVACIONES
  // ==========================================

  String _prepararObservaciones() {
    final observaciones = <String>[
      if (_esDomicilio)
        'Costo de envío pendiente de confirmar.',
      if (_observacionesController.text.trim().isNotEmpty)
        _observacionesController.text.trim(),
    ];

    return observaciones.join(' | ');
  }

  // ==========================================
  // CONFIRMAR CONDICIONES DEL ENVÍO
  // ==========================================

  Future<bool> _confirmarEnvioPendiente() async {
    final respuesta = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Servicio a domicilio',
            style: TextStyle(
              color: _red,
              fontWeight: FontWeight.w800,
            ),
          ),
          content: Text(
            'El subtotal de tus productos es de '
            '\$${_subtotal.toStringAsFixed(2)} MXN.\n\n'
            'El costo de envío se confirmará contigo '
            'antes de realizar la entrega.\n\n'
            '¿Deseas registrar tu pedido?',
            style: const TextStyle(
              color: _text,
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Continuar'),
            ),
          ],
        );
      },
    );

    return respuesta ?? false;
  }

  // ==========================================
  // REGISTRAR PEDIDO EN POSTGRESQL
  // ==========================================

  Future<void> _confirmarPedido() async {
    if (_procesando) return;

    if (widget.orders.isEmpty) {
      _mostrarMensaje('Tu carrito está vacío.');
      return;
    }

    if (!AuthService.sesionActiva) {
      _mostrarMensaje(
        'Debes iniciar sesión para confirmar tu pedido.',
      );
      return;
    }

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    for (final order in widget.orders) {
      if (order.dish.idProducto <= 0) {
        _mostrarMensaje(
          'Hay productos que no están registrados '
          'en la base de datos.',
        );
        return;
      }

      final precioBase =
          order.dish.price * order.quantity;

      // Evitar diferencias de precios con PostgreSQL.
      if (order.extras.values.any(
            (cantidad) => cantidad > 0,
          ) ||
          (order.totalPrice - precioBase).abs() > 0.005) {
        _mostrarMensaje(
          'Los extras y marinados con costo adicional '
          'todavía no están disponibles para confirmar pedidos.',
        );
        return;
      }
    }

    final productos = _prepararProductos();

    for (final producto in productos) {
      if ((producto['nota'] as String).length > 200) {
        _mostrarMensaje(
          'Las notas de un producto son demasiado largas.',
        );
        return;
      }
    }

    final observaciones = _prepararObservaciones();

    if (observaciones.length > 200) {
      _mostrarMensaje(
        'Las observaciones son demasiado largas.',
      );
      return;
    }

    setState(() {
      _procesando = true;
    });

    try {
      // Permitir pedidos a domicilio con envío
      // pendiente de confirmar.
      if (_esDomicilio) {
        final aceptado = await _confirmarEnvioPendiente();

        if (!mounted || !aceptado) return;
      }

      final pedido = await PedidoService.registrarPedido(
        tipoPedido: _tipoPedido,
        metodoPago: _metodoPago,
        direccionEntrega: _esDomicilio
            ? _direccionController.text.trim()
            : null,
        observaciones: observaciones,
        productos: productos,
      );

      if (!mounted) return;

      await _mostrarConfirmacion(pedido);

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;

      _mostrarMensaje(
        error.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      if (mounted) {
        setState(() {
          _procesando = false;
        });
      }
    }
  }

  // ==========================================
  // VENTANA DE PEDIDO REGISTRADO
  // ==========================================

  Future<void> _mostrarConfirmacion(
    Pedido pedido,
  ) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: const BoxDecoration(
                  color: Color(0xFFE8F5E9),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: Color(0xFF2E7D32),
                  size: 56,
                ),
              ),

              const SizedBox(height: 18),

              const Text(
                '¡Pedido registrado!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _text,
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                'Pedido #${pedido.idPedido}',
                style: const TextStyle(
                  color: _red,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                'Estado: ${pedido.estado}',
                style: const TextStyle(
                  color: _muted,
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'Entrega: $_tipoPedido',
                style: const TextStyle(
                  color: _muted,
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                _esDomicilio
                    ? 'Subtotal: ${pedido.totalFormateado} MXN'
                    : 'Total: ${pedido.totalFormateado} MXN',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: _text,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),

              if (_esDomicilio) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF3E0),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'El costo de envío está pendiente '
                    'de confirmar y no está incluido '
                    'en el importe mostrado.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _red,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 12),

              const Text(
                "Gracias por elegir Asadero Duke's. "
                'Tu pedido está pendiente de atención y pago.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _muted,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(15),
                ),
                child: const Text('Aceptar'),
              ),
            ),
          ],
        );
      },
    );
  }

  // ==========================================
  // PANTALLA PRINCIPAL
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_procesando,
      child: Scaffold(
        backgroundColor: _background,
        appBar: AppBar(
          backgroundColor: _background,
          foregroundColor: _text,
          elevation: 0,
          centerTitle: true,
          automaticallyImplyLeading: false,
          leading: IconButton(
            onPressed: _procesando
                ? null
                : () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back),
          ),
          title: const Text(
            'Confirmar pedido',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        body: SafeArea(
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                20, 10, 20, 24,
              ),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  _buildEncabezado(),

                  const SizedBox(height: 22),

                  _buildResumenPedido(),

                  const SizedBox(height: 22),

                  _buildTipoPedido(),

                  if (_esDomicilio) ...[
                    const SizedBox(height: 18),
                    _buildDireccion(),
                    const SizedBox(height: 12),
                    _buildAvisoEnvio(),
                  ],

                  const SizedBox(height: 22),

                  _buildMetodosPago(),

                  const SizedBox(height: 22),

                  _buildObservaciones(),

                  const SizedBox(height: 22),

                  _buildTotal(),

                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: _buildBotonConfirmar(),
      ),
    );
  }

  // ==========================================
  // ENCABEZADO
  // ==========================================

  Widget _buildEncabezado() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _red,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Row(
        children: [
          Icon(
            Icons.shopping_bag_outlined,
            color: _orange,
            size: 42,
          ),

          SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  "Asadero Duke's",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                  ),
                ),

                SizedBox(height: 5),

                Text(
                  '¡Estás a un paso de disfrutar '
                  'el auténtico sabor a la leña!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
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

  Widget _tituloSeccion(String titulo) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        titulo,
        style: const TextStyle(
          color: _text,
          fontSize: 18,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  // ==========================================
  // RESUMEN DEL PEDIDO
  // ==========================================

  Widget _buildResumenPedido() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _tituloSeccion(
          'Resumen de tu pedido ($_cantidadProductos)',
        ),

        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              ...widget.orders.map(
                (order) => Padding(
                  padding: const EdgeInsets.only(
                    bottom: 14,
                  ),
                  child: Row(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7E7DF),
                          borderRadius:
                              BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: Text(
                            '${order.quantity}x',
                            style: const TextStyle(
                              color: _red,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              order.dish.name,
                              style: const TextStyle(
                                color: _text,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),

                            const SizedBox(height: 4),

                            Text(
                              '${order.marinade}\n'
                              '${order.cooking}',
                              style: const TextStyle(
                                color: _muted,
                                fontSize: 11,
                              ),
                            ),

                            if (order.extras.isNotEmpty)
                              Text(
                                order.extras.entries
                                    .map(
                                      (extra) =>
                                          '${extra.value}x ${extra.key}',
                                    )
                                    .join(', '),
                                style: const TextStyle(
                                  color: _muted,
                                  fontSize: 11,
                                ),
                              ),

                            if (order.notes.isNotEmpty)
                              Text(
                                'Nota: ${order.notes}',
                                style: const TextStyle(
                                  color: _muted,
                                  fontSize: 11,
                                ),
                              ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 8),

                      Text(
                        '\$${order.totalPrice.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: _red,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ==========================================
  // TIPO DE PEDIDO
  // ==========================================

  Widget _buildTipoPedido() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _tituloSeccion(
          '¿Cómo deseas recibir tu pedido?',
        ),

        _opcionSeleccion(
          titulo: 'Para llevar',
          descripcion:
              "Recoge tu pedido en Asadero Duke's.",
          icono: Icons.shopping_bag_outlined,
          seleccionado: !_esDomicilio,
          onTap: () {
            setState(() {
              _tipoPedido = 'Para llevar';
            });
          },
        ),

        const SizedBox(height: 10),

        _opcionSeleccion(
          titulo: 'Servicio a domicilio',
          descripcion:
              'Recibe tu pedido en tu dirección.',
          icono: Icons.delivery_dining,
          seleccionado: _esDomicilio,
          onTap: () {
            setState(() {
              _tipoPedido = 'Domicilio';
            });
          },
        ),
      ],
    );
  }

  // ==========================================
  // TARJETAS DE SELECCIÓN
  // ==========================================

  Widget _opcionSeleccion({
    required String titulo,
    required String descripcion,
    required IconData icono,
    required bool seleccionado,
    required VoidCallback onTap,
  }) {
    return Material(
      color: seleccionado
          ? const Color(0xFFFFF0E8)
          : Colors.white,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: _procesando ? null : onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: seleccionado
                  ? _red
                  : const Color(0xFFE5D8D2),
              width: seleccionado ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icono,
                color: _red,
                size: 30,
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: const TextStyle(
                        color: _text,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      descripcion,
                      style: const TextStyle(
                        color: _muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

              Icon(
                seleccionado
                    ? Icons.check_circle
                    : Icons.radio_button_unchecked,
                color: seleccionado ? _red : _muted,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // DIRECCIÓN DE ENTREGA
  // ==========================================

  Widget _buildDireccion() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _tituloSeccion('Dirección de entrega'),

        TextFormField(
          controller: _direccionController,
          enabled: !_procesando,
          maxLines: 4,
          maxLength: 300,
          textCapitalization:
              TextCapitalization.sentences,
          decoration: _inputDecoration(
            'Calle, número, colonia y referencias',
            Icons.location_on_outlined,
          ),
          validator: (value) {
            if (_esDomicilio &&
                (value == null ||
                    value.trim().isEmpty)) {
              return 'Ingresa tu dirección de entrega.';
            }

            return null;
          },
        ),
      ],
    );
  }

  // ==========================================
  // AVISO DEL COSTO DE ENVÍO
  // ==========================================

  Widget _buildAvisoEnvio() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3E0),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFFFCC80),
        ),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.delivery_dining,
            color: _red,
            size: 30,
          ),

          SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  'Costo de envío por confirmar',
                  style: TextStyle(
                    color: _red,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                SizedBox(height: 5),

                Text(
                  'Puedes registrar tu pedido. '
                  'El costo de entrega se confirmará '
                  'contigo antes del envío.',
                  style: TextStyle(
                    color: _muted,
                    fontSize: 12,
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

  // ==========================================
  // MÉTODOS DE PAGO
  // ==========================================

  Widget _buildMetodosPago() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _tituloSeccion('Método de pago'),

        _opcionSeleccion(
          titulo: 'Efectivo',
          descripcion: 'Pago al recibir tu pedido.',
          icono: Icons.payments_outlined,
          seleccionado: _metodoPago == 'Efectivo',
          onTap: () {
            setState(() {
              _metodoPago = 'Efectivo';
            });
          },
        ),

        const SizedBox(height: 10),

        _opcionSeleccion(
          titulo: 'Tarjeta',
          descripcion:
              'Método seleccionado, pendiente de cobro.',
          icono: Icons.credit_card,
          seleccionado: _metodoPago == 'Tarjeta',
          onTap: () {
            setState(() {
              _metodoPago = 'Tarjeta';
            });
          },
        ),

        const SizedBox(height: 10),

        _opcionSeleccion(
          titulo: 'Transferencia',
          descripcion:
              'Método seleccionado, pendiente de pago.',
          icono: Icons.account_balance_outlined,
          seleccionado:
              _metodoPago == 'Transferencia',
          onTap: () {
            setState(() {
              _metodoPago = 'Transferencia';
            });
          },
        ),
      ],
    );
  }

  // ==========================================
  // OBSERVACIONES
  // ==========================================

  Widget _buildObservaciones() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _tituloSeccion('Observaciones adicionales'),

        TextFormField(
          controller: _observacionesController,
          enabled: !_procesando,
          maxLines: 3,
          maxLength: _esDomicilio ? 150 : 200,
          decoration: _inputDecoration(
            '¿Algo más que debamos saber?',
            Icons.edit_note,
          ),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration(
    String hint,
    IconData icono,
  ) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: _muted,
        fontSize: 13,
      ),
      prefixIcon: Icon(
        icono,
        color: _red,
      ),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Color(0xFFE5D8D2),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Color(0xFFE5D8D2),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: _red,
          width: 2,
        ),
      ),
    );
  }

  // ==========================================
  // TOTAL DEL PEDIDO
  // ==========================================

  Widget _buildTotal() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          _filaTotal(
            'Subtotal',
            '\$${_subtotal.toStringAsFixed(2)}',
          ),

          const SizedBox(height: 10),

          _filaTotal(
            'Envío',
            _esDomicilio
                ? 'Por confirmar'
                : '\$0.00',
          ),

          const Divider(height: 26),

          _filaTotal(
            _esDomicilio
                ? 'Total sin envío'
                : 'Total a pagar',
            '\$${_subtotal.toStringAsFixed(2)} MXN',
            destacado: true,
          ),

          if (_esDomicilio) ...[
            const SizedBox(height: 12),
            const Text(
              'El importe final se confirmará '
              'cuando se determine el costo de entrega.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _muted,
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _filaTotal(
    String titulo,
    String valor, {
    bool destacado = false,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            titulo,
            style: TextStyle(
              color: destacado ? _text : _muted,
              fontSize: destacado ? 17 : 14,
              fontWeight: destacado
                  ? FontWeight.w800
                  : FontWeight.w500,
            ),
          ),
        ),

        Text(
          valor,
          style: TextStyle(
            color: destacado ? _red : _text,
            fontSize: destacado ? 20 : 14,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  // ==========================================
  // BOTÓN CONFIRMAR PEDIDO
  // ==========================================

  Widget _buildBotonConfirmar() {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          20, 14, 20, 14,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Color(0x15000000),
              blurRadius: 12,
              offset: Offset(0, -3),
            ),
          ],
        ),
        child: SizedBox(
          height: 54,
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _procesando
                ? null
                : _confirmarPedido,
            style: ElevatedButton.styleFrom(
              backgroundColor: _red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: _procesando
                ? const SizedBox(
                    width: 23,
                    height: 23,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Row(
                    mainAxisAlignment:
                        MainAxisAlignment.center,
                    children: [
                      Icon(
                        _esDomicilio
                            ? Icons.delivery_dining
                            : Icons.shopping_bag_outlined,
                      ),

                      const SizedBox(width: 10),

                      Flexible(
                        child: Text(
                          _esDomicilio
                              ? 'Confirmar pedido a domicilio'
                              : 'Confirmar pedido · '
                                  '\$${_subtotal.toStringAsFixed(2)}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
