import { Response } from "express";
import { pool } from "../config/database";
import { AuthRequest } from "../middlewares/auth.middleware";

// Obtener perfil del usuario autenticado.
export const obtenerPerfil = async (
    req: AuthRequest,
    res: Response
) => {
    try {
        const idUsuario = req.usuario?.id_usuario;

        if (!idUsuario) {
            return res.status(401).json({
                mensaje: "Debes iniciar sesión."
            });
        }

        const resultado = await pool.query(
            `SELECT
                id_usuario,
                nombre_completo,
                nombre_usuario,
                correo,
                telefono,
                rol,
                estado,
                fecha_creacion
             FROM public.usuarios
             WHERE id_usuario = $1
             AND estado = 'Activo'`,
            [idUsuario]
        );

        if (resultado.rowCount === 0) {
            return res.status(404).json({
                mensaje: "Usuario activo no encontrado."
            });
        }

        return res.status(200).json({
            usuario: resultado.rows[0]
        });

    } catch (error) {
        console.error("Error al obtener perfil:", error);

        return res.status(500).json({
            mensaje: "No se pudo obtener el perfil."
        });
    }
};

// Actualizar perfil del usuario autenticado.
export const actualizarPerfil = async (
    req: AuthRequest,
    res: Response
) => {
    try {
        const idUsuario = req.usuario?.id_usuario;

        if (!idUsuario) {
            return res.status(401).json({
                mensaje: "Debes iniciar sesión."
            });
        }

        const {
            nombre_completo,
            nombre_usuario,
            correo,
            telefono
        } = req.body ?? {};

        if (
            typeof nombre_completo !== "string" ||
            nombre_completo.trim().length < 2 ||
            nombre_completo.trim().length > 120
        ) {
            return res.status(400).json({
                mensaje: "Ingresa un nombre completo válido."
            });
        }

        if (
            typeof nombre_usuario !== "string" ||
            nombre_usuario.trim().length < 3 ||
            nombre_usuario.trim().length > 50
        ) {
            return res.status(400).json({
                mensaje: "Ingresa un nombre de usuario válido."
            });
        }

        if (
            typeof correo !== "string" ||
            correo.trim().length > 120 ||
            !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(correo.trim())
        ) {
            return res.status(400).json({
                mensaje: "Ingresa un correo electrónico válido."
            });
        }

        if (
            telefono != null &&
            (
                typeof telefono !== "string" ||
                telefono.trim().length > 15
            )
        ) {
            return res.status(400).json({
                mensaje: "Ingresa un teléfono válido."
            });
        }

        const resultado = await pool.query(
            `UPDATE public.usuarios
             SET
                nombre_completo = $1,
                nombre_usuario = $2,
                correo = $3,
                telefono = $4
             WHERE id_usuario = $5
             AND estado = 'Activo'
             RETURNING
                id_usuario,
                nombre_completo,
                nombre_usuario,
                correo,
                telefono,
                rol,
                estado,
                fecha_creacion`,
            [
                nombre_completo.trim(),
                nombre_usuario.trim(),
                correo.trim().toLowerCase(),
                telefono?.trim() || null,
                idUsuario
            ]
        );

        if (resultado.rowCount === 0) {
            return res.status(404).json({
                mensaje: "Usuario activo no encontrado."
            });
        }

        return res.status(200).json({
            mensaje: "Perfil actualizado correctamente.",
            usuario: resultado.rows[0]
        });

    } catch (error: unknown) {
        console.error("Error al actualizar perfil:", error);

        if (
            (error as { code?: string })?.code === "23505"
        ) {
            return res.status(409).json({
                mensaje: "El correo o nombre de usuario ya está registrado."
            });
        }

        return res.status(500).json({
            mensaje: "No se pudo actualizar el perfil."
        });
    }
};