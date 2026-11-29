import {
    Request,
    Response,
    NextFunction
} from "express";

export const manejarError = (
    error: unknown,
    _req: Request,
    res: Response,
    next: NextFunction
): void => {
    console.error("Error del servidor:", error);

    if (res.headersSent) {
        next(error);
        return;
    }

    res.status(500).json({
        mensaje: "Ocurrió un error interno en el servidor."
    });
};