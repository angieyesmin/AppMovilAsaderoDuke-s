
import { pool } from "../config/database";

interface ProductoPedido {
    id_producto: number;
    cantidad: number;
    nota?: string;
}

interface DatosPedido {
    id_cliente: number;
    tipo_pedido: string;
    direccion_entrega?: string;
    metodo_pago: string;
    observaciones?: string;
    productos: ProductoPedido[];
}

export class ErrorPedido extends Error {
    constructor(message: string) {
        super(message);
        this.name = "ErrorPedido";
    }
}

// Registrar pedido y sus productos.
export const crearPedido = async (datos: DatosPedido) => {
    const client = await pool.connect();

    try {
        await client.query("BEGIN");

        const cliente = await client.query(
            `SELECT id_usuario
             FROM public.usuarios
             WHERE id_usuario = $1
             AND rol = 'Cliente'
             AND estado = 'Activo'`,
            [datos.id_cliente]
        );

        if (cliente.rowCount === 0) {
            throw new ErrorPedido(
                "El cliente no existe o no está activo."
            );
        }

        let totalCentavos = 0;

        const detalles = [];

        for (const item of datos.productos) {
            const resultado = await client.query(
                `SELECT
                    p.id_producto,
                    p.nombre,
                    p.precio
                 FROM public.productos p
                 INNER JOIN public.categorias c
                    ON p.id_categoria = c.id_categoria
                 WHERE p.id_producto = $1
                 AND p.disponible = TRUE
                 AND c.estado = TRUE`,
                [item.id_producto]
            );

            if (resultado.rowCount === 0) {
                throw new ErrorPedido(
                    `Producto ${item.id_producto} no disponible.`
                );
            }

            const producto = resultado.rows[0];

            const precioCentavos = Math.round(
                Number(producto.precio) * 100
            );

            const subtotalCentavos =
                precioCentavos * item.cantidad;

            totalCentavos += subtotalCentavos;

            detalles.push({
                id_producto: producto.id_producto,
                nombre_producto: producto.nombre,
                cantidad: item.cantidad,
                precio_unitario: precioCentavos / 100,
                nota: item.nota || null,
                subtotal_detalle: subtotalCentavos / 100
            });
        }

        const total = totalCentavos / 100;

        const resultadoPedido = await client.query(
            `INSERT INTO public.pedidos (
                id_cliente,
                tipo_pedido,
                estado,
                observaciones,
                direccion_entrega,
                metodo_pago,
                subtotal,
                total
            )
            VALUES (
                $1, $2, 'Pendiente',
                $3, $4, $5, $6, $7
            )
            RETURNING *`,
            [
                datos.id_cliente,
                datos.tipo_pedido,
                datos.observaciones || null,
                datos.direccion_entrega || null,
                datos.metodo_pago,
                total,
                total
            ]
        );

        const pedido = resultadoPedido.rows[0];

        const detallesGuardados = [];

        for (const detalle of detalles) {
            const resultadoDetalle = await client.query(
                `INSERT INTO public.detalle_pedido (
                    id_pedido,
                    id_producto,
                    nombre_producto,
                    cantidad,
                    precio_unitario,
                    nota,
                    subtotal_detalle
                )
                VALUES ($1, $2, $3, $4, $5, $6, $7)
                RETURNING *`,
                [
                    pedido.id_pedido,
                    detalle.id_producto,
                    detalle.nombre_producto,
                    detalle.cantidad,
                    detalle.precio_unitario,
                    detalle.nota,
                    detalle.subtotal_detalle
                ]
            );

            detallesGuardados.push(
                resultadoDetalle.rows[0]
            );
        }

        await client.query("COMMIT");

        return {
            ...pedido,
            detalles: detallesGuardados
        };

    } catch (error) {
        await client.query("ROLLBACK");
        throw error;

    } finally {
        client.release();
    }
};

// Obtener pedidos del cliente.
export const obtenerPedidosCliente = async (
    idCliente: number
) => {
    const resultado = await pool.query(
        `SELECT *
         FROM public.pedidos
         WHERE id_cliente = $1
         ORDER BY fecha_hora_creacion DESC`,
        [idCliente]
    );

    return resultado.rows;
};

// Obtener un pedido con sus productos.
export const obtenerPedidoPorId = async (
    idPedido: number,
    idCliente: number
) => {
    const resultado = await pool.query(
        `SELECT *
         FROM public.pedidos
         WHERE id_pedido = $1
         AND id_cliente = $2`,
        [idPedido, idCliente]
    );

    if (resultado.rowCount === 0) {
        return null;
    }

    const detalles = await pool.query(
        `SELECT *
         FROM public.detalle_pedido
         WHERE id_pedido = $1
         ORDER BY id_detalle`,
        [idPedido]
    );

    return {
        ...resultado.rows[0],
        detalles: detalles.rows
    };
};
