"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.detallePromocion = exports.listarPromociones = void 0;
const database_1 = require("../config/database");
// ==========================================
// LISTAR PROMOCIONES ACTIVAS
// ==========================================
const listarPromociones = async (_req, res) => {
    try {
        const resultado = await database_1.pool.query(`SELECT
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
             ORDER BY fecha_inicio DESC`);
        return res.status(200).json(resultado.rows);
    }
    catch (error) {
        console.error("Error al listar promociones:", error);
        return res.status(500).json({
            mensaje: "No se pudieron obtener las promociones."
        });
    }
};
exports.listarPromociones = listarPromociones;
// ==========================================
// OBTENER DETALLE DE PROMOCIÓN
// ==========================================
const detallePromocion = async (req, res) => {
    try {
        const idPromocion = Number(req.params.id);
        if (!Number.isSafeInteger(idPromocion) ||
            idPromocion <= 0) {
            return res.status(400).json({
                mensaje: "Identificador de promoción inválido."
            });
        }
        const resultado = await database_1.pool.query(`SELECT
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
             AND fecha_fin >= LOCALTIMESTAMP`, [idPromocion]);
        if (resultado.rowCount === 0) {
            return res.status(404).json({
                mensaje: "Promoción no disponible."
            });
        }
        return res.status(200).json(resultado.rows[0]);
    }
    catch (error) {
        console.error("Error al consultar promoción:", error);
        return res.status(500).json({
            mensaje: "No se pudo consultar la promoción."
        });
    }
};
exports.detallePromocion = detallePromocion;
