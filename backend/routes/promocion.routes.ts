import express = require("express");

import {
    listarPromociones,
    detallePromocion
} from "../controllers/promocion.controller";

const router = express.Router();

// ==========================================
// RUTAS DE PROMOCIONES
// ==========================================

// Obtener todas las promociones activas.
router.get("/", listarPromociones);

// Obtener una promoción específica.
router.get("/:id", detallePromocion);

export default router;