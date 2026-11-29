import {
    Request,
    Response,
    NextFunction
} from "express";

import * as jwt from "jsonwebtoken";

export interface UsuarioAutenticado {
    id_usuario: number;
    nombre_usuario: string;
    rol: string;
}

export interface AuthRequest extends Request {
    usuario?: UsuarioAutenticado;
}

export const verificarToken = (
    req: AuthRequest,
    res: Response,
    next: NextFunction
): void => {
    const authorization = req.headers.authorization;
    const secret = process.env.JWT_SECRET;

    if (!secret) {
        res.status(500).json({
            mensaje: "Error de configuración del servidor."
        });
        return;
    }

    if (
        !authorization ||
        !authorization.startsWith("Bearer ")
    ) {
        res.status(401).json({
            mensaje: "Debes iniciar sesión."
        });
        return;
    }

    try {
        const token = authorization.substring(7);

        const decoded = jwt.verify(
            token,
            secret,
            {
                algorithms: ["HS256"]
            }
        );

        if (typeof decoded === "string") {
            throw new Error("Token inválido.");
        }

        const idUsuario = Number(decoded.id_usuario);

        if (
            !Number.isSafeInteger(idUsuario) ||
            idUsuario <= 0 ||
            typeof decoded.rol !== "string" ||
            typeof decoded.nombre_usuario !== "string"
        ) {
            throw new Error("Token inválido.");
        }

        req.usuario = {
            id_usuario: idUsuario,
            nombre_usuario: decoded.nombre_usuario,
            rol: decoded.rol
        };

        next();

    } catch {
        res.status(401).json({
            mensaje: "Tu sesión expiró o el token no es válido."
        });
    }
};

export const verificarCliente = (
    req: AuthRequest,
    res: Response,
    next: NextFunction
): void => {
    if (req.usuario?.rol !== "Cliente") {
        res.status(403).json({
            mensaje: "No tienes permiso para realizar esta acción."
        });
        return;
    }

    next();
};