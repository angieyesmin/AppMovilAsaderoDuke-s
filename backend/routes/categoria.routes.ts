import express = require("express");

import {
    obtenerCategorias
} from "../controllers/categoria.controller";

const router = express.Router();

// Obtener todas las categorías activas
router.get("/", obtenerCategorias);

export default router;