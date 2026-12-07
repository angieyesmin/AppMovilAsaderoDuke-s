"use strict";
var __createBinding = (this && this.__createBinding) || (Object.create ? (function(o, m, k, k2) {
    if (k2 === undefined) k2 = k;
    var desc = Object.getOwnPropertyDescriptor(m, k);
    if (!desc || ("get" in desc ? !m.__esModule : desc.writable || desc.configurable)) {
      desc = { enumerable: true, get: function() { return m[k]; } };
    }
    Object.defineProperty(o, k2, desc);
}) : (function(o, m, k, k2) {
    if (k2 === undefined) k2 = k;
    o[k2] = m[k];
}));
var __setModuleDefault = (this && this.__setModuleDefault) || (Object.create ? (function(o, v) {
    Object.defineProperty(o, "default", { enumerable: true, value: v });
}) : function(o, v) {
    o["default"] = v;
});
var __importStar = (this && this.__importStar) || (function () {
    var ownKeys = function(o) {
        ownKeys = Object.getOwnPropertyNames || function (o) {
            var ar = [];
            for (var k in o) if (Object.prototype.hasOwnProperty.call(o, k)) ar[ar.length] = k;
            return ar;
        };
        return ownKeys(o);
    };
    return function (mod) {
        if (mod && mod.__esModule) return mod;
        var result = {};
        if (mod != null) for (var k = ownKeys(mod), i = 0; i < k.length; i++) if (k[i] !== "default") __createBinding(result, mod, k[i]);
        __setModuleDefault(result, mod);
        return result;
    };
})();
Object.defineProperty(exports, "__esModule", { value: true });
exports.verificarCliente = exports.verificarToken = void 0;
const jwt = __importStar(require("jsonwebtoken"));
const verificarToken = (req, res, next) => {
    const authorization = req.headers.authorization;
    const secret = process.env.JWT_SECRET;
    if (!secret) {
        res.status(500).json({
            mensaje: "Error de configuración del servidor."
        });
        return;
    }
    if (!authorization ||
        !authorization.startsWith("Bearer ")) {
        res.status(401).json({
            mensaje: "Debes iniciar sesión."
        });
        return;
    }
    try {
        const token = authorization.substring(7);
        const decoded = jwt.verify(token, secret, {
            algorithms: ["HS256"]
        });
        if (typeof decoded === "string") {
            throw new Error("Token inválido.");
        }
        const idUsuario = Number(decoded.id_usuario);
        if (!Number.isSafeInteger(idUsuario) ||
            idUsuario <= 0 ||
            typeof decoded.rol !== "string" ||
            typeof decoded.nombre_usuario !== "string") {
            throw new Error("Token inválido.");
        }
        req.usuario = {
            id_usuario: idUsuario,
            nombre_usuario: decoded.nombre_usuario,
            rol: decoded.rol
        };
        next();
    }
    catch {
        res.status(401).json({
            mensaje: "Tu sesión expiró o el token no es válido."
        });
    }
};
exports.verificarToken = verificarToken;
const verificarCliente = (req, res, next) => {
    if (req.usuario?.rol !== "Cliente") {
        res.status(403).json({
            mensaje: "No tienes permiso para realizar esta acción."
        });
        return;
    }
    next();
};
exports.verificarCliente = verificarCliente;
