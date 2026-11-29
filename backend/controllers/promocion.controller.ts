import { Request, Response } from "express";
import { pool } from "../config/database";

// ==========================================
// LISTAR PROMOCIONES ACTIVAS
// ==========================================

export const listarPromociones = async (
    _req: Request,
    res: Response
) => {
    try {

        const resultado = await pool.query(
            `SELECT
                id_promocion,
                nombre,
                descripcion,
                tipo_descuento,
                valor_descuento,
                fecha_inicio,
                fecha_fin,
                estado,
                fecha_creacion
             FROM public.promociones
             WHERE estado = TRUE
             AND fecha_inicio <= LOCALTIMESTAMP
             AND fecha_fin >= LOCALTIMESTAMP
             ORDER BY fecha_inicio DESC`
        );

        return res.status(200).json(
            resultado.rows
        );

    } catch (error) {

        console.error(
            "Error al listar promociones:",
            error
        );

        return res.status(500).json({
            mensaje: "No se pudieron obtener las promociones."
        });
    }
};

// ==========================================
// OBTENER DETALLE DE PROMOCIÓN
// ==========================================

export const detallePromocion = async (
    req: Request,
    res: Response
) => {
    try {

        const idPromocion = Number(req.params.id);

        if (
            !Number.isSafeInteger(idPromocion) ||
            idPromocion <= 0
        ) {
            return res.status(400).json({
                mensaje: "Identificador de promoción inválido."
            });
        }

        const resultado = await pool.query(
            `SELECT
                id_promocion,
                nombre,
                descripcion,
                tipo_descuento,
                valor_descuento,
                fecha_inicio,
                fecha_fin,
                estado,
                fecha_creacion
             FROM public.promociones
             WHERE id_promocion = $1
             AND estado = TRUE
             AND fecha_inicio <= LOCALTIMESTAMP
             AND fecha_fin >= LOCALTIMESTAMP`,
            [idPromocion]
        );

        if (resultado.rowCount === 0) {
            return res.status(404).json({
                mensaje: "Promoción no disponible."
            });
        }

        return res.status(200).json(
            resultado.rows[0]
        );

    } catch (error) {

        console.error(
            "Error al consultar promoción:",
            error
        );

        return res.status(500).json({
            mensaje: "No se pudo consultar la promoción."
        });
    }
};