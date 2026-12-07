"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.perfil = exports.login = exports.registro = void 0;
const jwt = require("jsonwebtoken");
const auth_service_1 = require("../services/auth.service");
// ==========================================
// REGISTRAR USUARIO
// ==========================================
const registro = async (req, res) => {
    try {
        const { nombreCompleto, nombreUsuario, correo, password, telefono } = req.body;
        if (![nombreCompleto, nombreUsuario, correo, password]
            .every(v => typeof v === "string" && v.trim())) {
            return res.status(400).json({
                mensaje: "Completa los campos obligatorios."
            });
        }
        if (password.length < 8) {
            return res.status(400).json({
                mensaje: "La contraseña debe tener al menos 8 caracteres."
            });
        }
        const usuario = await (0, auth_service_1.registrarUsuario)(nombreCompleto, nombreUsuario, correo, password, telefono);
        return res.status(201).json({
            mensaje: "Usuario registrado correctamente.",
            usuario
        });
    }
    catch (error) {
        const mensaje = error instanceof Error
            ? error.message
            : "Error al registrar usuario.";
        console.error("ERROR EN REGISTRO:", mensaje);
        return res.status(400).json({
            mensaje
        });
    }
};
exports.registro = registro;
// ==========================================
// INICIAR SESIÓN
// ==========================================
const login = async (req, res) => {
    try {
        const { identificador, correo, password } = req.body;
        const usuarioLogin = identificador || correo;
        if (typeof usuarioLogin !== "string" ||
            !usuarioLogin.trim() ||
            typeof password !== "string" ||
            !password) {
            return res.status(400).json({
                mensaje: "Ingresa tu correo o usuario y contraseña."
            });
        }
        const resultado = await (0, auth_service_1.iniciarSesion)(usuarioLogin, password);
        return res.status(200).json({
            mensaje: "Inicio de sesión exitoso.",
            ...resultado
        });
    }
    catch (error) {
        return res.status(401).json({
            mensaje: error instanceof Error
                ? error.message
                : "Error al iniciar sesión."
        });
    }
};
exports.login = login;
// ==========================================
// OBTENER PERFIL
// ==========================================
const perfil = async (req, res) => {
    const autorizacion = req.headers.authorization;
    if (!autorizacion?.startsWith("Bearer ")) {
        return res.status(401).json({
            mensaje: "Debes iniciar sesión."
        });
    }
    const token = autorizacion.substring(7);
    const secret = process.env.JWT_SECRET;
    if (!secret) {
        return res.status(500).json({
            mensaje: "Error de configuración del servidor."
        });
    }
    let idUsuario;
    try {
        const datos = jwt.verify(token, secret, {
            algorithms: ["HS256"]
        });
        if (typeof datos === "string" ||
            !Number.isInteger(datos.id_usuario)) {
            return res.status(401).json({
                mensaje: "Token inválido."
            });
        }
        idUsuario = datos.id_usuario;
    }
    catch {
        return res.status(401).json({
            mensaje: "Tu sesión ha expirado o no es válida."
        });
    }
    try {
        const usuario = await (0, auth_service_1.obtenerPerfil)(idUsuario);
        if (!usuario) {
            return res.status(401).json({
                mensaje: "Usuario no encontrado o inactivo."
            });
        }
        return res.status(200).json({
            mensaje: "Perfil obtenido correctamente.",
            usuario
        });
    }
    catch (error) {
        console.error("ERROR AL CONSULTAR PERFIL:", error);
        return res.status(500).json({
            mensaje: "No se pudo obtener el perfil."
        });
    }
};
exports.perfil = perfil;
