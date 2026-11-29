import express = require("express");

import {
    obtenerPerfil,
    actualizarPerfil
} from "../controllers/usuario.controller";

import {
    verificarToken
} from "../middlewares/auth.middleware";

const router = express.Router();

// Consultar perfil.
router.get(
    "/perfil",
    verificarToken,
    obtenerPerfil
);

// Actualizar perfil.
router.put(
    "/perfil",
    verificarToken,
    actualizarPerfil
);

export default router;