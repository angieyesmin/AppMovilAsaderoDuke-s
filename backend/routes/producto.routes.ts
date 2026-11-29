import express = require("express");

import {
    listarProductos,
    detalleProducto
} from "../controllers/producto.controller";

const router = express.Router();

// ==========================================
// RUTAS DE PRODUCTOS
// ==========================================

// Obtener todos los productos.
router.get("/", listarProductos);

// Obtener un producto específico.
router.get("/:id", detalleProducto);

export default router;