
import { Request, Response } from "express";
import { pool } from "../config/database";

// ==========================================
// OBTENER CATEGORÍAS ACTIVAS
// ==========================================

export const obtenerCategorias = async (
    req: Request,
    res: Response
) => {
    try {
        const resultado = await pool.query(
            `SELECT
                id_categoria,
                nombre,
                descripcion,
                CASE
                    WHEN estado THEN 'Activo'
                    ELSE 'Inactivo'
                END AS estado
             FROM public.categorias
             WHERE estado = TRUE
             ORDER BY id_categoria`
        );

        return res.status(200).json(resultado.rows);

    } catch (error) {
        console.error(
            "ERROR AL OBTENER CATEGORÍAS:",
            error
        );

        return res.status(500).json({
            mensaje: "Error al obtener las categorías."
        });
    }
};
