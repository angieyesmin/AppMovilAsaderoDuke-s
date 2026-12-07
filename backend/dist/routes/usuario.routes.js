"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
const express = require("express");
const usuario_controller_1 = require("../controllers/usuario.controller");
const auth_middleware_1 = require("../middlewares/auth.middleware");
const router = express.Router();
// Consultar perfil.
router.get("/perfil", auth_middleware_1.verificarToken, usuario_controller_1.obtenerPerfil);
// Actualizar perfil.
router.put("/perfil", auth_middleware_1.verificarToken, usuario_controller_1.actualizarPerfil);
exports.default = router;
