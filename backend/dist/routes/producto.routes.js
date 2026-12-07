"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
const express = require("express");
const producto_controller_1 = require("../controllers/producto.controller");
const router = express.Router();
// ==========================================
// RUTAS DE PRODUCTOS
// ==========================================
// Obtener todos los productos.
router.get("/", producto_controller_1.listarProductos);
// Obtener un producto específico.
router.get("/:id", producto_controller_1.detalleProducto);
exports.default = router;
