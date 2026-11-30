import 'dart:async';


import 'package:flutter/material.dart';

import '../../models/pedido.dart';
import '../../services/pedido_service.dart';

class MisPedidosScreen extends StatefulWidget {
  const MisPedidosScreen({super.key});

  @override
  State<MisPedidosScreen> createState() =>
      _MisPedidosScreenState();
}

class _MisPedidosScreenState
    extends State<MisPedidosScreen> {

  // ==========================================
  // COLORES
  // ==========================================

  static const Color _background = Color(0xFFFFF8F5);
  static const Color _accent = Color(0xFFB52B1C);
  static const Color _brown = Color(0xFF3F2B24);
  static const Color _muted = Color(0xFF8A756D);

  // ==========================================
  // VARIABLES
  // ==========================================

  List<Pedido> _pedidos = [];

  bool _cargando = true;

  String? _error;

  Timer? _temporizador;
  bool _consultando = false;
  bool _datosCargados = false;

  @override
  void initState() {
    super.initState();
    unawaited(_cargarPedidos());
    _temporizador = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted && ModalRoute.of(context)?.isCurrent == true) {
        unawaited(_cargarPedidos(automatica: true));
      }
    });
  }

  @override
  void dispose() {
    _temporizador?.cancel();
    super.dispose();
  }

  Future<void> _cargarPedidos({bool automatica = false}) async {
    if (!mounted || _consultando) return;
    _consultando = true;
    if (!_datosCargados && !automatica) {
      setState(() {
        _cargando = true;
        _error = null;
      });
    }
    try {
      final pedidos = await PedidoService.obtenerPedidos();
      if (!mounted) return;
      setState(() {
        _pedidos = pedidos;
        _datosCargados = true;
        _cargando = false;
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;
      final mensaje = error.toString().replaceFirst('Exception: ', '');
      setState(() {
        _cargando = false;
        if (!_datosCargados) _error = mensaje;
      });
      if (!automatica && _datosCargados) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(mensaje)),
        );
      }
    } finally {
      _consultando = false;
    }
  }

  // ==========================================
  // FORMATEAR FECHA
  // ==========================================

  String _formatearFecha(DateTime? fecha) {

    if (fecha == null) {
      return 'Fecha no disponible';
    }

    final local = fecha.toLocal();

    final dia =
        local.day.toString().padLeft(2, '0');

    final mes =
        local.month.toString().padLeft(2, '0');

    final hora =
        local.hour.toString().padLeft(2, '0');

    final minuto =
        local.minute.toString().padLeft(2, '0');

    return '$dia/$mes/${local.year} • $hora:$minuto';
  }

  // ==========================================
  // COLORES SEGÚN ESTADO
  // ==========================================

  Color _colorEstado(String estado) {

    switch (estado.toLowerCase()) {

      case 'pendiente':
        return const Color(0xFFB77900);

      case 'en preparación':
        return const Color(0xFF1565C0);

      case 'listo':
        return const Color(0xFF2E7D32);

      case 'entregado':
        return const Color(0xFF2E7D32);

      case 'cancelado':
        return const Color(0xFFC62828);

      default:
        return _muted;
    }
  }

  bool _envioPendiente(Pedido pedido) {
    return pedido.esDomicilio &&
        (pedido.observaciones ?? '')
            .toLowerCase()
            .contains('costo de envío pendiente');
  }

  // ==========================================
  // ABRIR DETALLE DEL PEDIDO
  // ==========================================

  void _abrirDetalle(Pedido pedido) {

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DetallePedidoScreen(
          idPedido: pedido.idPedido,
        ),
      ),
    );
  }

  // ==========================================
  // INTERFAZ PRINCIPAL
  // ==========================================

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: _background,

      appBar: AppBar(

        backgroundColor: _background,
        foregroundColor: _brown,
        elevation: 0,

        title: const Text(
          'Mis pedidos',
          style: TextStyle(
            fontWeight: FontWeight.w800,
          ),
        ),

        actions: [

          IconButton(
            onPressed:
                _cargando ? null : _cargarPedidos,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Actualizar pedidos',
          ),

        ],
      ),

      body: _cargando

          ? const Center(
              child: CircularProgressIndicator(
                color: _accent,
              ),
            )

          : _error != null

              ? _buildError()

              : RefreshIndicator(

                  color: _accent,
                  onRefresh: _cargarPedidos,

                  child: ListView(

                    physics:
                        const AlwaysScrollableScrollPhysics(),

                    padding: const EdgeInsets.fromLTRB(
                      18, 12, 18, 28,
                    ),

                    children: [

                      _buildHeader(),

                      const SizedBox(height: 20),

                      if (_pedidos.isEmpty)
                        _buildEmpty()

                      else
                        ..._pedidos.map(
                          (pedido) => Padding(
                            padding:
                                const EdgeInsets.only(
                              bottom: 14,
                            ),
                            child:
                                _buildPedidoCard(pedido),
                          ),
                        ),

                    ],
                  ),
                ),
    );
  }

  // ==========================================
  // ENCABEZADO
  // ==========================================

  Widget _buildHeader() {

    return Container(

      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(

        gradient: const LinearGradient(
          colors: [
            Color(0xFF9F1D0B),
            Color(0xFFD23C1D),
          ],
        ),

        borderRadius: BorderRadius.circular(22),
      ),

      child: Column(

        crossAxisAlignment: CrossAxisAlignment.start,

        children: [

          const Icon(
            Icons.receipt_long_rounded,
            color: Colors.white,
            size: 35,
          ),

          const SizedBox(height: 12),

          const Text(
            "Tu historial Duke's",
            style: TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(height: 6),

          const Text(
            'Consulta tus compras y el estado de tus pedidos.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 14),

          Text(
            '${_pedidos.length} pedidos registrados',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),

        ],
      ),
    );
  }

  // ==========================================
  // TARJETA DE PEDIDO
  // ==========================================

  Widget _buildPedidoCard(Pedido pedido) {

    final colorEstado =
        _colorEstado(pedido.estado);

    final envioPendiente =
        _envioPendiente(pedido);

    return Container(

      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(

        color: Colors.white,

        borderRadius: BorderRadius.circular(20),

        border: Border.all(
          color: const Color(0xFFF1EAE6),
        ),

      ),

      child: Column(

        crossAxisAlignment: CrossAxisAlignment.start,

        children: [

          Row(

            children: [

              Container(

                width: 48,
                height: 48,

                decoration: BoxDecoration(
                  color: const Color(0xFFF9E8DF),
                  borderRadius: BorderRadius.circular(14),
                ),

                child: Icon(
                  pedido.esDomicilio
                      ? Icons.delivery_dining_rounded
                      : Icons.shopping_bag_outlined,
                  color: _accent,
                  size: 27,
                ),

              ),

              const SizedBox(width: 12),

              Expanded(

                child: Column(

                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [

                    Text(
                      'Pedido #${pedido.idPedido.toString().padLeft(4, '0')}',
                      style: const TextStyle(
                        color: _brown,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      pedido.esDomicilio
                          ? 'Servicio a domicilio'
                          : 'Para llevar',
                      style: const TextStyle(
                        color: _muted,
                        fontSize: 12,
                      ),
                    ),

                  ],
                ),
              ),

              Container(

                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),

                decoration: BoxDecoration(
                  color: colorEstado.withAlpha(25),
                  borderRadius: BorderRadius.circular(20),
                ),

                child: Text(
                  pedido.estado,
                  style: TextStyle(
                    color: colorEstado,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),

              ),

            ],
          ),

          const SizedBox(height: 14),

          const Divider(
            color: Color(0xFFF1EAE6),
          ),

          const SizedBox(height: 8),

          _buildInfoRow(
            Icons.calendar_today_outlined,
            _formatearFecha(
              pedido.fechaHoraCreacion,
            ),
          ),

          const SizedBox(height: 10),

          _buildInfoRow(
            Icons.payments_outlined,
            pedido.metodoPago ?? 'Sin especificar',
          ),

          if (pedido.esDomicilio &&
              (pedido.direccionEntrega ?? '').isNotEmpty)
            ...[

              const SizedBox(height: 10),

              _buildInfoRow(
                Icons.location_on_outlined,
                pedido.direccionEntrega!,
              ),

            ],

          if (envioPendiente) ...[

            const SizedBox(height: 14),

            Container(

              width: double.infinity,

              padding: const EdgeInsets.all(12),

              decoration: BoxDecoration(
                color: const Color(0xFFFFF3DF),
                borderRadius: BorderRadius.circular(12),
              ),

              child: const Text(
                'Costo de envío pendiente de confirmar.',
                style: TextStyle(
                  color: Color(0xFF986000),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),

            ),

          ],

          const SizedBox(height: 16),

          Row(

            children: [

              Expanded(

                child: Column(

                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [

                    Text(
                      envioPendiente
                          ? 'Subtotal de productos'
                          : 'Total del pedido',
                      style: const TextStyle(
                        color: _muted,
                        fontSize: 12,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      '${pedido.totalFormateado} MXN',
                      style: const TextStyle(
                        color: _accent,
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                      ),
                    ),

                  ],
                ),
              ),

              FilledButton(

                onPressed: () => _abrirDetalle(pedido),

                style: FilledButton.styleFrom(
                  backgroundColor: _accent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),

                child: const Text('Ver detalle'),

              ),

            ],
          ),

        ],
      ),
    );
  }

  Widget _buildInfoRow(
    IconData icono,
    String texto,
  ) {

    return Row(

      crossAxisAlignment: CrossAxisAlignment.start,

      children: [

        Icon(
          icono,
          color: _muted,
          size: 18,
        ),

        const SizedBox(width: 9),

        Expanded(
          child: Text(
            texto,
            style: const TextStyle(
              color: _brown,
              fontSize: 13,
            ),
          ),
        ),

      ],
    );
  }

  // ==========================================
  // SIN PEDIDOS
  // ==========================================

  Widget _buildEmpty() {

    return Padding(

      padding: const EdgeInsets.all(30),

      child: Column(

        children: [

          const Icon(
            Icons.receipt_long_outlined,
            size: 75,
            color: _muted,
          ),

          const SizedBox(height: 18),

          const Text(
            'Todavía no tienes pedidos',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _brown,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 10),

          const Text(
            "Realiza tu primer pedido y disfruta "
            "el sabor de Asadero Duke's.",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _muted,
            ),
          ),

          const SizedBox(height: 20),

          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: _accent,
            ),
            onPressed: () => Navigator.pop(context),
            child: const Text('Regresar'),
          ),

        ],
      ),
    );
  }

  // ==========================================
  // ERROR DE CONEXIÓN
  // ==========================================

  Widget _buildError() {

    return Center(

      child: Padding(

        padding: const EdgeInsets.all(25),

        child: Column(

          mainAxisSize: MainAxisSize.min,

          children: [

            const Icon(
              Icons.error_outline_rounded,
              color: _accent,
              size: 55,
            ),

            const SizedBox(height: 15),

            Text(
              _error ?? 'No se pudieron cargar los pedidos.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _brown,
              ),
            ),

            const SizedBox(height: 20),

            FilledButton.icon(

              style: FilledButton.styleFrom(
                backgroundColor: _accent,
              ),

              onPressed: _cargarPedidos,

              icon: const Icon(Icons.refresh),

              label: const Text('Reintentar'),

            ),

          ],
        ),
      ),
    );
  }
}

// ==========================================
// PANTALLA DE DETALLE DEL PEDIDO
// ==========================================

class DetallePedidoScreen extends StatefulWidget {

  const DetallePedidoScreen({
    super.key,
    required this.idPedido,
  });

  final int idPedido;

  @override
  State<DetallePedidoScreen> createState() =>
      _DetallePedidoScreenState();
}

class _DetallePedidoScreenState
    extends State<DetallePedidoScreen> {

  static const Color _background = Color(0xFFFFF8F5);
  static const Color _accent = Color(0xFFB52B1C);
  static const Color _brown = Color(0xFF3F2B24);
  static const Color _muted = Color(0xFF8A756D);

  Timer? _temporizador;
  Pedido? _pedido;
  String? _errorDetalle;
  bool _consultando = false;

  @override
  void initState() {
    super.initState();
    unawaited(_recargar());
    _temporizador = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted && ModalRoute.of(context)?.isCurrent == true) {
        unawaited(_recargar(automatica: true));
      }
    });
  }

  @override
  void dispose() {
    _temporizador?.cancel();
    super.dispose();
  }

  Future<void> _recargar({bool automatica = false}) async {
    if (!mounted || _consultando) return;
    _consultando = true;
    if (_pedido == null && !automatica) {
      setState(() => _errorDetalle = null);
    }
    try {
      final pedido = await PedidoService.obtenerPedidoPorId(widget.idPedido);
      if (!mounted) return;
      setState(() {
        _pedido = pedido;
        _errorDetalle = null;
      });
    } catch (error) {
      if (!mounted) return;
      final mensaje = error.toString().replaceFirst('Exception: ', '');
      if (_pedido == null) {
        setState(() => _errorDetalle = mensaje);
      } else if (!automatica) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(mensaje)),
        );
      }
    } finally {
      _consultando = false;
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: _background,

      appBar: AppBar(

        backgroundColor: _background,
        foregroundColor: _brown,
        elevation: 0,

        title: Text(
          'Pedido #${widget.idPedido.toString().padLeft(4, '0')}',
          style: const TextStyle(
            fontWeight: FontWeight.w800,
          ),
        ),

        actions: [

          IconButton(
            onPressed: _recargar,
            icon: const Icon(Icons.refresh_rounded),
          ),

        ],
      ),

      body: Builder(
        builder: (context) {

          if (_pedido == null && _errorDetalle == null) {

            return const Center(
              child: CircularProgressIndicator(
                color: _accent,
              ),
            );
          }

          if (_pedido == null) {

            return Center(

              child: Padding(

                padding: const EdgeInsets.all(24),

                child: Column(

                  mainAxisSize: MainAxisSize.min,

                  children: [

                    const Icon(
                      Icons.error_outline,
                      color: _accent,
                      size: 48,
                    ),

                    const SizedBox(height: 15),

                    Text(
                      _errorDetalle ??
                          'No se encontró el pedido.',
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 15),

                    FilledButton(
                      onPressed: _recargar,
                      style: FilledButton.styleFrom(
                        backgroundColor: _accent,
                      ),
                      child: const Text('Reintentar'),
                    ),

                  ],
                ),
              ),
            );
          }

          final pedido = _pedido!;

          return _buildDetalle(pedido);
        },
      ),
    );
  }

  Widget _buildDetalle(Pedido pedido) {

    final envioPendiente = pedido.esDomicilio &&
        (pedido.observaciones ?? '')
            .toLowerCase()
            .contains('costo de envío pendiente');

    return ListView(

      padding: const EdgeInsets.all(18),

      children: [

        // ==========================================
        // INFORMACIÓN DEL PEDIDO
        // ==========================================

        _buildCard(

          children: [

            const Icon(
              Icons.receipt_long_rounded,
              color: _accent,
              size: 45,
            ),

            const SizedBox(height: 12),

            const Text(
              'Información del pedido',
              style: TextStyle(
                color: _brown,
                fontSize: 19,
                fontWeight: FontWeight.w800,
              ),
            ),

            const SizedBox(height: 15),

            _buildRow(
              'Estado',
              pedido.estado,
            ),

            _buildRow(
              'Tipo de pedido',
              pedido.tipoPedido,
            ),

            _buildRow(
              'Método seleccionado',
              pedido.metodoPago ?? 'Sin especificar',
            ),

            if (pedido.esDomicilio)
              _buildRow(
                'Dirección',
                pedido.direccionEntrega ??
                    'Sin dirección',
              ),

            _buildRow(
              'Cantidad de productos',
              pedido.cantidadProductos.toString(),
            ),

          ],
        ),

        const SizedBox(height: 18),

        // ==========================================
        // PRODUCTOS
        // ==========================================

        const Text(
          'Productos del pedido',
          style: TextStyle(
            color: _brown,
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),

        const SizedBox(height: 12),

        if (pedido.detalles.isEmpty)

          const Text(
            'No hay productos disponibles.',
          )

        else

          ...pedido.detalles.map(
            (detalle) => Padding(
              padding: const EdgeInsets.only(
                bottom: 12,
              ),
              child: _buildProducto(detalle),
            ),
          ),

        const SizedBox(height: 6),

        // ==========================================
        // RESUMEN DEL PEDIDO
        // ==========================================

        _buildCard(

          children: [

            const Text(
              'Resumen del pedido',
              style: TextStyle(
                color: _brown,
                fontSize: 19,
                fontWeight: FontWeight.w800,
              ),
            ),

            const SizedBox(height: 15),

            _buildRow(
              'Subtotal',
              '${pedido.subtotalFormateado} MXN',
            ),

            if (envioPendiente)

              _buildRow(
                'Envío',
                'Por confirmar',
              ),

            const Divider(),

            _buildRow(
              envioPendiente
                  ? 'Total provisional'
                  : 'Total',
              '${pedido.totalFormateado} MXN',
              destacado: true,
            ),

            if (envioPendiente) ...[

              const SizedBox(height: 12),

              const Text(
                'El costo de envío no está incluido. '
                'El importe final se confirmará contigo.',
                style: TextStyle(
                  color: _muted,
                  fontSize: 12,
                ),
              ),

            ],

            const SizedBox(height: 12),

            const Text(
              'El método seleccionado no acredita '
              'que el pago haya sido realizado.',
              style: TextStyle(
                color: _muted,
                fontSize: 12,
              ),
            ),

          ],
        ),

        if ((pedido.observaciones ?? '').isNotEmpty)
          ...[

            const SizedBox(height: 16),

            _buildCard(

              children: [

                const Text(
                  'Observaciones',
                  style: TextStyle(
                    color: _brown,
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  pedido.observaciones!,
                  style: const TextStyle(
                    color: _muted,
                  ),
                ),

              ],
            ),

          ],

        const SizedBox(height: 24),

        SizedBox(

          height: 52,

          child: FilledButton(

            style: FilledButton.styleFrom(

              backgroundColor: _accent,

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),

            ),

            onPressed: () => Navigator.pop(context),

            child: const Text(
              'Regresar a mis pedidos',
              style: TextStyle(
                fontWeight: FontWeight.w800,
              ),
            ),

          ),
        ),

        const SizedBox(height: 15),

      ],
    );
  }

  // ==========================================
  // TARJETA DE PRODUCTO
  // ==========================================

  Widget _buildProducto(DetallePedido detalle) {

    return _buildCard(

      children: [

        Row(

          children: [

            Container(

              width: 48,
              height: 48,

              decoration: BoxDecoration(
                color: const Color(0xFFF9E8DF),
                borderRadius: BorderRadius.circular(12),
              ),

              child: const Icon(
                Icons.restaurant_rounded,
                color: _accent,
              ),

            ),

            const SizedBox(width: 12),

            Expanded(

              child: Column(

                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [

                  Text(
                    detalle.nombreProducto,
                    style: const TextStyle(
                      color: _brown,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    '${detalle.cantidad} x ${detalle.precioFormateado}',
                    style: const TextStyle(
                      color: _muted,
                      fontSize: 13,
                    ),
                  ),

                ],
              ),
            ),

            Text(
              detalle.subtotalFormateado,
              style: const TextStyle(
                color: _accent,
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),

          ],
        ),

        if ((detalle.nota ?? '').isNotEmpty) ...[

          const SizedBox(height: 12),

          const Divider(),

          const Text(
            'Personalización:',
            style: TextStyle(
              color: _brown,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            detalle.nota!,
            style: const TextStyle(
              color: _muted,
              fontSize: 13,
            ),
          ),

        ],

      ],
    );
  }

  Widget _buildCard({
    required List<Widget> children,
  }) {

    return Container(

      width: double.infinity,

      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(

        color: Colors.white,

        borderRadius: BorderRadius.circular(20),

        border: Border.all(
          color: const Color(0xFFF1EAE6),
        ),

      ),

      child: Column(

        crossAxisAlignment: CrossAxisAlignment.start,

        children: children,

      ),
    );
  }

  Widget _buildRow(
    String titulo,
    String valor, {
    bool destacado = false,
  }) {

    return Padding(

      padding: const EdgeInsets.symmetric(
        vertical: 8,
      ),

      child: Row(

        crossAxisAlignment: CrossAxisAlignment.start,

        children: [

          Expanded(

            child: Text(
              titulo,
              style: TextStyle(
                color: _brown,
                fontWeight: destacado
                    ? FontWeight.w800
                    : FontWeight.w500,
              ),
            ),

          ),

          const SizedBox(width: 12),

          Expanded(

            child: Text(

              valor,

              textAlign: TextAlign.end,

              style: TextStyle(
                color: destacado ? _accent : _muted,
                fontSize: destacado ? 19 : 14,
                fontWeight: destacado
                    ? FontWeight.w900
                    : FontWeight.w500,
              ),

            ),
          ),

        ],
      ),
    );
  }
}
