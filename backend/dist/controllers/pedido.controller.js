"use strict";
var __createBinding = (this && this.__createBinding) || (Object.create ? (function(o, m, k, k2) {
    if (k2 === undefined) k2 = k;
    var desc = Object.getOwnPropertyDescriptor(m, k);
    if (!desc || ("get" in desc ? !m.__esModule : desc.writable || desc.configurable)) {
      desc = { enumerable: true, get: function() { return m[k]; } };
    }
    Object.defineProperty(o, k2, desc);
}) : (function(o, m, k, k2) {
    if (k2 === undefined) k2 = k;
    o[k2] = m[k];
}));
var __setModuleDefault = (this && this.__setModuleDefault) || (Object.create ? (function(o, v) {
    Object.defineProperty(o, "default", { enumerable: true, value: v });
}) : function(o, v) {
    o["default"] = v;
});
var __importStar = (this && this.__importStar) || (function () {
    var ownKeys = function(o) {
        ownKeys = Object.getOwnPropertyNames || function (o) {
            var ar = [];
            for (var k in o) if (Object.prototype.hasOwnProperty.call(o, k)) ar[ar.length] = k;
            return ar;
        };
        return ownKeys(o);
    };
    return function (mod) {
        if (mod && mod.__esModule) return mod;
        var result = {};
        if (mod != null) for (var k = ownKeys(mod), i = 0; i < k.length; i++) if (k[i] !== "default") __createBinding(result, mod, k[i]);
        __setModuleDefault(result, mod);
        return result;
    };
})();
Object.defineProperty(exports, "__esModule", { value: true });
exports.detallePedido = exports.listarPedidos = exports.registrarPedido = void 0;
const jwt = __importStar(require("jsonwebtoken"));
const pedido_service_1 = require("../services/pedido.service");
// ==========================================
// OBTENER CLIENTE AUTENTICADO
// ==========================================
const obtenerIdCliente = (req) => {
    const authorization = req.headers.authorization;
    const secret = process.env.JWT_SECRET;
    if (!authorization ||
        !authorization.startsWith("Bearer ") ||
        !secret) {
        return null;
    }
    try {
        const token = authorization.substring(7);
        const decoded = jwt.verify(token, secret, { algorithms: ["HS256"] });
        if (typeof decoded === "string" ||
            decoded.rol !== "Cliente") {
            return null;
        }
        const idCliente = Number(decoded.id_usuario);
        if (!Number.isSafeInteger(idCliente) ||
            idCliente <= 0) {
            return null;
        }
        return idCliente;
    }
    catch {
        return null;
    }
};
// ==========================================
// REGISTRAR PEDIDO
// ==========================================
const registrarPedido = async (req, res) => {
    try {
        const idCliente = obtenerIdCliente(req);
        if (!idCliente) {
            res.status(401).json({
                mensaje: "Debes iniciar sesión como cliente."
            });
            return;
        }
        const { tipo_pedido, direccion_entrega, metodo_pago, observaciones, productos } = req.body ?? {};
        // Asadero Duke's únicamente tiene pedidos
        // para llevar y servicio a domicilio.
        const tiposPermitidos = [
            "Para llevar",
            "Domicilio"
        ];
        if (!tiposPermitidos.includes(tipo_pedido)) {
            res.status(400).json({
                mensaje: "Tipo de pedido inválido."
            });
            return;
        }
        // ==========================================
        // VALIDAR MÉTODO DE PAGO
        // ==========================================
        const metodosPermitidos = [
            "Efectivo",
            "Tarjeta",
            "Transferencia"
        ];
        if (!metodosPermitidos.includes(metodo_pago)) {
            res.status(400).json({
                mensaje: "Método de pago inválido."
            });
            return;
        }
        // ==========================================
        // VALIDAR DIRECCIÓN DE ENTREGA
        // ==========================================
        let direccionFinal;
        if (tipo_pedido === "Domicilio") {
            if (typeof direccion_entrega !== "string" ||
                direccion_entrega.trim().length === 0 ||
                direccion_entrega.trim().length > 300) {
                res.status(400).json({
                    mensaje: "Ingresa una dirección de entrega válida."
                });
                return;
            }
            direccionFinal = direccion_entrega.trim();
        }
        // ==========================================
        // VALIDAR OBSERVACIONES
        // ==========================================
        if (observaciones != null &&
            (typeof observaciones !== "string" ||
                observaciones.length > 200)) {
            res.status(400).json({
                mensaje: "Observaciones inválidas."
            });
            return;
        }
        let observacionesFinales = typeof observaciones === "string"
            ? observaciones.trim()
            : "";
        // Registrar que el costo de envío
        // todavía está pendiente de confirmar.
        if (tipo_pedido === "Domicilio") {
            const avisoEnvio = "Costo de envío pendiente de confirmar.";
            if (!observacionesFinales.includes(avisoEnvio)) {
                observacionesFinales = [
                    avisoEnvio,
                    observacionesFinales
                ]
                    .filter(Boolean)
                    .join(" | ");
            }
        }
        if (observacionesFinales.length > 200) {
            res.status(400).json({
                mensaje: "Las observaciones son demasiado largas."
            });
            return;
        }
        // ==========================================
        // VALIDAR CARRITO
        // ==========================================
        if (!Array.isArray(productos) ||
            productos.length === 0 ||
            productos.length > 100) {
            res.status(400).json({
                mensaje: "El carrito está vacío o no es válido."
            });
            return;
        }
        // ==========================================
        // VALIDAR PRODUCTOS
        // ==========================================
        for (const producto of productos) {
            if (!producto ||
                !Number.isSafeInteger(producto.id_producto) ||
                producto.id_producto <= 0 ||
                !Number.isSafeInteger(producto.cantidad) ||
                producto.cantidad <= 0 ||
                producto.cantidad > 100 ||
                (producto.nota != null &&
                    (typeof producto.nota !== "string" ||
                        producto.nota.length > 200))) {
                res.status(400).json({
                    mensaje: "Hay productos inválidos en el carrito."
                });
                return;
            }
        }
        // ==========================================
        // GUARDAR PEDIDO EN POSTGRESQL
        // ==========================================
        // Se permiten pedidos a domicilio.
        // El costo de envío queda pendiente
        // de confirmar con el cliente.
        const pedido = await (0, pedido_service_1.crearPedido)({
            id_cliente: idCliente,
            tipo_pedido,
            direccion_entrega: direccionFinal,
            metodo_pago,
            observaciones: observacionesFinales || undefined,
            productos
        });
        // ==========================================
        // RESPUESTA EXITOSA
        // ==========================================
        res.status(201).json({
            mensaje: tipo_pedido === "Domicilio"
                ? "Pedido a domicilio registrado. Costo de envío pendiente de confirmar."
                : "Pedido registrado correctamente.",
            pedido
        });
    }
    catch (error) {
        console.error("Error al registrar pedido:", error);
        if (error instanceof pedido_service_1.ErrorPedido) {
            res.status(400).json({
                mensaje: error.message
            });
            return;
        }
        res.status(500).json({
            mensaje: "No se pudo registrar el pedido."
        });
    }
};
exports.registrarPedido = registrarPedido;
// ==========================================
// LISTAR PEDIDOS DEL CLIENTE
// ==========================================
const listarPedidos = async (req, res) => {
    try {
        const idCliente = obtenerIdCliente(req);
        if (!idCliente) {
            res.status(401).json({
                mensaje: "Debes iniciar sesión."
            });
            return;
        }
        const pedidos = await (0, pedido_service_1.obtenerPedidosCliente)(idCliente);
        res.status(200).json(pedidos);
    }
    catch (error) {
        console.error("Error al consultar pedidos:", error);
        res.status(500).json({
            mensaje: "No se pudieron consultar los pedidos."
        });
    }
};
exports.listarPedidos = listarPedidos;
// ==========================================
// CONSULTAR DETALLE DE UN PEDIDO
// ==========================================
const detallePedido = async (req, res) => {
    try {
        const idCliente = obtenerIdCliente(req);
        if (!idCliente) {
            res.status(401).json({
                mensaje: "Debes iniciar sesión."
            });
            return;
        }
        const idPedido = Number(req.params.id);
        if (!Number.isSafeInteger(idPedido) ||
            idPedido <= 0) {
            res.status(400).json({
                mensaje: "Identificador de pedido inválido."
            });
            return;
        }
        const pedido = await (0, pedido_service_1.obtenerPedidoPorId)(idPedido, idCliente);
        if (!pedido) {
            res.status(404).json({
                mensaje: "Pedido no encontrado."
            });
            return;
        }
        res.status(200).json(pedido);
    }
    catch (error) {
        console.error("Error al consultar pedido:", error);
        res.status(500).json({
            mensaje: "No se pudo consultar el pedido."
        });
    }
};
exports.detallePedido = detallePedido;
