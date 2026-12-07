"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.manejarError = void 0;
const manejarError = (error, _req, res, next) => {
    console.error("Error del servidor:", error);
    if (res.headersSent) {
        next(error);
        return;
    }
    res.status(500).json({
        mensaje: "Ocurrió un error interno en el servidor."
    });
};
exports.manejarError = manejarError;
