import * as jwt from "jsonwebtoken";

interface DatosToken {
    id_usuario: number;
    nombre_usuario: string;
    rol: string;
}

export const generarToken = (
    usuario: DatosToken
): string => {
    const secret = process.env.JWT_SECRET;

    if (!secret) {
        throw new Error("JWT_SECRET no está configurado.");
    }

    return jwt.sign(
        {
            id_usuario: usuario.id_usuario,
            nombre_usuario: usuario.nombre_usuario,
            rol: usuario.rol
        },
        secret,
        {
            algorithm: "HS256",
            expiresIn: "1d"
        }
    );
};