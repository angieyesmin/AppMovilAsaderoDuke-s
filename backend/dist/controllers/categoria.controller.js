"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.obtenerCategorias = void 0;
const database_1 = require("../config/database");
// ==========================================
// OBTENER CATEGORÍAS ACTIVAS
// ==========================================
const obtenerCategorias = async (req, res) => {
    try {
        const resultado = await database_1.pool.query(`SELECT
                id_categoria,
                nombre,
                descripcion,
                CASE
                    WHEN estado THEN 'Activo'
                    ELSE 'Inactivo'
                END AS estado
             FROM public.categorias
             WHERE estado = TRUE
             ORDER BY id_categoria`);
        return res.status(200).json(resultado.rows);
    }
    catch (error) {
        console.error("ERROR AL OBTENER CATEGORÍAS:", error);
        return res.status(500).json({
            mensaje: "Error al obtener las categorías."
        });
    }
};
exports.obtenerCategorias = obtenerCategorias;
