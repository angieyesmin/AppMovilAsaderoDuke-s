import { Request, Response } from "express";

import {
    obtenerProductos,
    obtenerProductoPorId
} from "../services/producto.service";

// ==========================================
// LISTAR PRODUCTOS
// ==========================================

export const listarProductos = async (
    req: Request,
    res: Response
) => {
    try {

        let idCategoria: number | undefined;

        if (req.query.categoria !== undefined) {

            if (typeof req.query.categoria !== "string") {
                return res.status(400).json({
                    mensaje: "Categoría inválida."
                });
            }

            idCategoria = Number(req.query.categoria);

            if (
                !Number.isSafeInteger(idCategoria) ||
                idCategoria <= 0
            ) {
                return res.status(400).json({
                    mensaje: "Categoría inválida."
                });
            }
        }

        const productos = await obtenerProductos(
            idCategoria
        );

        return res.status(200).json(productos);

    } catch (error) {

        console.error(
            "Error al listar productos:",
            error
        );

        return res.status(500).json({
            mensaje: "No se pudieron obtener los productos."
        });
    }
};

// ==========================================
// OBTENER DETALLE DEL PRODUCTO
// ==========================================

export const detalleProducto = async (
    req: Request,
    res: Response
) => {
    try {

        const idProducto = Number(req.params.id);

        if (
            !Number.isSafeInteger(idProducto) ||
            idProducto <= 0
        ) {
            return res.status(400).json({
                mensaje: "Identificador de producto inválido."
            });
        }

        const producto = await obtenerProductoPorId(
            idProducto
        );

        if (!producto) {
            return res.status(404).json({
                mensaje: "Producto no encontrado."
            });
        }

        return res.status(200).json(producto);

    } catch (error) {

        console.error(
            "Error al consultar producto:",
            error
        );

        return res.status(500).json({
            mensaje: "No se pudo consultar el producto."
        });
    }
};