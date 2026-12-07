"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
const express = require("express");
const categoria_controller_1 = require("../controllers/categoria.controller");
const router = express.Router();
// Obtener todas las categorías activas
router.get("/", categoria_controller_1.obtenerCategorias);
exports.default = router;
