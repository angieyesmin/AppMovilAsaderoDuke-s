"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.detalleProducto = exports.listarProductos = void 0;
const producto_service_1 = require("../services/producto.service");
// ==========================================
// LISTAR PRODUCTOS
// ==========================================
const listarProductos = async (req, res) => {
    try {
        let idCategoria;
        if (req.query.categoria !== undefined) {
            if (typeof req.query.categoria !== "string") {
                return res.status(400).json({
                    mensaje: "Categoría inválida."
                });
            }
            idCategoria = Number(req.query.categoria);
            if (!Number.isSafeInteger(idCategoria) ||
                idCategoria <= 0) {
                return res.status(400).json({
                    mensaje: "Categoría inválida."
                });
            }
        }
        const productos = await (0, producto_service_1.obtenerProductos)(idCategoria);
        return res.status(200).json(productos);
    }
    catch (error) {
        console.error("Error al listar productos:", error);
        return res.status(500).json({
            mensaje: "No se pudieron obtener los productos."
        });
    }
};
exports.listarProductos = listarProductos;
// ==========================================
// OBTENER DETALLE DEL PRODUCTO
// ==========================================
const detalleProducto = async (req, res) => {
    try {
        const idProducto = Number(req.params.id);
        if (!Number.isSafeInteger(idProducto) ||
            idProducto <= 0) {
            return res.status(400).json({
                mensaje: "Identificador de producto inválido."
            });
        }
        const producto = await (0, producto_service_1.obtenerProductoPorId)(idProducto);
        if (!producto) {
            return res.status(404).json({
                mensaje: "Producto no encontrado."
            });
        }
        return res.status(200).json(producto);
    }
    catch (error) {
        console.error("Error al consultar producto:", error);
        return res.status(500).json({
            mensaje: "No se pudo consultar el producto."
        });
    }
};
exports.detalleProducto = detalleProducto;
