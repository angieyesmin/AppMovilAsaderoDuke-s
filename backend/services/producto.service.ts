import { pool } from "../config/database";

// ==========================================
// OBTENER TODOS LOS PRODUCTOS
// ==========================================

export const obtenerProductos = async (
    idCategoria?: number
) => {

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
        WHERE p.disponible = TRUE
          AND c.estado = TRUE
    `;

    const parametros: number[] = [];

    if (idCategoria !== undefined) {
        consulta += " AND p.id_categoria = $1";
        parametros.push(idCategoria);
    }

    consulta += " ORDER BY p.id_producto";

    const resultado = await pool.query(
        consulta,
        parametros
    );

    return resultado.rows;
};

// ==========================================
// OBTENER PRODUCTO POR ID
// ==========================================

export const obtenerProductoPorId = async (
    idProducto: number
) => {

    const resultado = await pool.query(
        `SELECT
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
          AND p.disponible = TRUE
          AND c.estado = TRUE`,
        [idProducto]
    );

    return resultado.rows[0] ?? null;
};