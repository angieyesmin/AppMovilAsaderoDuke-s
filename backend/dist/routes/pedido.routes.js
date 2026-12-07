"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
const express = require("express");
const pedido_controller_1 = require("../controllers/pedido.controller");
const router = express.Router();
// Registrar un pedido.
router.post("/", pedido_controller_1.registrarPedido);
// Obtener pedidos del cliente.
router.get("/", pedido_controller_1.listarPedidos);
// Obtener un pedido específico.
router.get("/:id", pedido_controller_1.detallePedido);
exports.default = router;
