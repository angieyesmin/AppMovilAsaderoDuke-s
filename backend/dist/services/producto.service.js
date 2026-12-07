"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.obtenerProductoPorId = exports.obtenerProductos = void 0;
const database_1 = require("../config/database");
// ==========================================
// OBTENER TODOS LOS PRODUCTOS
// ==========================================
const obtenerProductos = async (idCategoria) => {
    let consulta = `
        SELECT
            p.id_producto,
            p.nombre,
            p.id_categoria,
            p.descripcion,
            p.precio,
            p.imagen_url,
            p.disponible AS activo,
            p.fecha_creacion,
            c.nombre AS categoria
        FROM public.productos p
        INNER JOIN public.categorias c
            ON p.id_categoria = c.id_categoria
        WHERE c.estado = TRUE
    `;
    const parametros = [];
    if (idCategoria !== undefined) {
        consulta += " AND p.id_categoria = $1";
        parametros.push(idCategoria);
    }
    consulta += " ORDER BY p.id_producto";
    const resultado = await database_1.pool.query(consulta, parametros);
    return resultado.rows;
};
exports.obtenerProductos = obtenerProductos;
// ==========================================
// OBTENER PRODUCTO POR ID
// ==========================================
const obtenerProductoPorId = async (idProducto) => {
    const resultado = await database_1.pool.query(`SELECT
            p.id_producto,
            p.nombre,
            p.id_categoria,
            p.descripcion,
            p.precio,
            p.imagen_url,
            p.disponible AS activo,
            p.fecha_creacion,
            c.nombre AS categoria
        FROM public.productos p
        INNER JOIN public.categorias c
            ON p.id_categoria = c.id_categoria
        WHERE p.id_producto = $1
          AND c.estado = TRUE`, [idProducto]);
    return resultado.rows[0] ?? null;
};
exports.obtenerProductoPorId = obtenerProductoPorId;
