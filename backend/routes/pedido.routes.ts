
import express = require("express");

import {
    registrarPedido,
    listarPedidos,
    detallePedido
} from "../controllers/pedido.controller";

const router = express.Router();

// Registrar un pedido.
router.post("/", registrarPedido);

// Obtener pedidos del cliente.
router.get("/", listarPedidos);

// Obtener un pedido específico.
router.get("/:id", detallePedido);

export default router;
