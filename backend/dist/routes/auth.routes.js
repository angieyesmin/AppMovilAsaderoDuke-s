"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
const express = require("express");
const auth_controller_1 = require("../controllers/auth.controller");
const router = express.Router();
// ==========================================
// RUTAS DE AUTENTICACIÓN
// ==========================================
// Registrar usuario
router.post("/registro", auth_controller_1.registro);
// Iniciar sesión
router.post("/login", auth_controller_1.login);
// Consultar perfil del usuario
router.get("/perfil", auth_controller_1.perfil);
exports.default = router;
