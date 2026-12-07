"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
const express = require("express");
const promocion_controller_1 = require("../controllers/promocion.controller");
const router = express.Router();
// ==========================================
// RUTAS DE PROMOCIONES
// ==========================================
// Obtener todas las promociones activas.
router.get("/", promocion_controller_1.listarPromociones);
// Obtener una promoción específica.
router.get("/:id", promocion_controller_1.detallePromocion);
exports.default = router;
