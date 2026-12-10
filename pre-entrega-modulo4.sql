
-- 0. CARGA DE DATOS ADICIONALES PARA PRUEBAS DE CONSULTAS

INSERT INTO clientes (nombre_cliente, mail_cliente, edad_cliente) VALUES
('Federico Villareal','federico_villareal@gmail.com',43),
('Clara Dominguez','clara_dominguez@gmail.com',37);

INSERT INTO ventas (cliente_id, producto_id, cantidad) VALUES
(1,3,3),
(2,2,7),
(2,1,2),
(4,5,2),
(3,1,5);


-- 1. CONSULTA: Rentabilidad por categoría
-- Problema de negocio: Permite identificar qué líneas de producto generan mayor volumen de ventas
-- e ingresos reales, facilitando la toma de decisiones sobre compras de stock, promociones y asignación de presupuesto.
-- Umbral definido en 100.000 porque representa el piso mínimo de facturación esperado por categoría
-- para considerarla financieramente relevante dentro de la operación actual del negocio.

SELECT p.categoria, 
SUM(v.cantidad) AS unidades_vendidas,
SUM(precio_producto*cantidad) AS ingreso_total
FROM ventas v
INNER JOIN productos p ON v.producto_id = p.producto_id
GROUP BY categoria
HAVING SUM(precio_producto*cantidad) > 100000;


-- 2. CONSULTA: Clientes sin compras
-- Problema de negocio: Permite identificar usuarios registrados que aún no concretaron su primera compra,
-- facilitando la creación de campañas de reactivación, envío de cupones de bienvenida o seguimiento comercial.

SELECT c.nombre_cliente, COALESCE(v.cantidad, 0) AS unidades_compradas
FROM clientes c
LEFT JOIN ventas v ON c.cliente_id = v.cliente_id
WHERE v.pedido_id IS NULL;


-- 3. CONSULTA: Top de compras por cliente
-- Problema de negocio: Permite conocer qué producto prefiere cada cliente y cuándo fue su última compra,
-- información útil para recomendarle artículos relacionados o hacerle seguimiento si hace mucho que no vuelve.

SELECT 
    c.nombre_cliente,
    (
        SELECT p2.nombre_producto
        FROM ventas v2
        INNER JOIN productos p2 ON v2.producto_id = p2.producto_id
        WHERE v2.cliente_id = c.cliente_id
        GROUP BY p2.nombre_producto
        ORDER BY COUNT(*) DESC
        LIMIT 1
    ) AS producto_mas_comprado,
    MAX(v.fecha_pedido) AS ultima_transaccion
FROM ventas v
INNER JOIN clientes c ON v.cliente_id = c.cliente_id
INNER JOIN productos p ON v.producto_id = p.producto_id
GROUP BY c.cliente_id, c.nombre_cliente;
