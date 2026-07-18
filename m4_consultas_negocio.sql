/* ============================================================ */

USE Ventas_Tech_DB;


/* ------------------------------------------------------------
   CONSULTA 1 - Resumen ejecutivo mensual
   Total facturado, cantidad de pedidos y ticket promedio,
   agrupados por mes. El total se calcula como cantidad * precio_unitario.
   ------------------------------------------------------------ */
SELECT
    MONTH(fecha_venta)                        AS mes,
    SUM(cantidad * precio_unitario)           AS total_facturado,
    COUNT(*)                                  AS cantidad_pedidos,
    AVG(cantidad * precio_unitario)           AS ticket_promedio
FROM ventas
GROUP BY MONTH(fecha_venta)
ORDER BY mes;

/* ------------------------------------------------------------
   CONSULTA 2 - Ranking de productos
   Top 5 de id_producto por total facturado, mostrando las
   unidades vendidas y el total generado.
   ------------------------------------------------------------ */
SELECT TOP 5
    id_producto,
    SUM(cantidad)                             AS unidades_vendidas,
    SUM(cantidad * precio_unitario)           AS total_facturado
FROM ventas
GROUP BY id_producto
ORDER BY total_facturado DESC;

/* ------------------------------------------------------------
   CONSULTA 3 - Clientes recurrentes
   Clientes con mas de un pedido, con su cantidad de pedidos
   y el total gastado.
   ------------------------------------------------------------ */
SELECT
    id_cliente,
    COUNT(*)                                  AS cantidad_pedidos,
    SUM(cantidad * precio_unitario)           AS total_gastado
FROM ventas
GROUP BY id_cliente
HAVING COUNT(*) > 1
ORDER BY total_gastado DESC;

/* ------------------------------------------------------------
   CONSULTA 4 - Meses por encima / por debajo del promedio
   Total facturado por mes con una columna que etiqueta si el
   mes quedo 'Por encima' o 'Por debajo' del promedio mensual
   general (se agrega 'Igual al promedio' por completitud).
   ------------------------------------------------------------ */
WITH ventas_por_mes AS (
    SELECT
        MONTH(fecha_venta)                    AS mes,
        SUM(cantidad * precio_unitario)       AS total_facturado
    FROM ventas
    GROUP BY MONTH(fecha_venta)
)
SELECT
    mes,
    total_facturado,
    CASE
        WHEN total_facturado > (SELECT AVG(total_facturado) FROM ventas_por_mes)
            THEN 'Por encima'
        WHEN total_facturado < (SELECT AVG(total_facturado) FROM ventas_por_mes)
            THEN 'Por debajo'
        ELSE 'Igual al promedio'
    END                                       AS comparacion_promedio
FROM ventas_por_mes
ORDER BY mes;

/* ============================================================
   BLOQUE DE CIERRE - Hallazgos al revisar los resultados
   ------------------------------------------------------------
   1) Concentracion de facturacion: el producto 1 genera
      $3.600 de $6.444 totales, es decir el ~56% de toda la
      facturacion del periodo. El negocio depende fuertemente
      de un solo producto.

   2) Volumen no es igual a ingreso: el producto 2 es el mas
      vendido en unidades (13), pero por su precio bajo apenas
      aporta $364 (~6% del total). Vender mucho no significa
      facturar mucho.

   3) Toda la base de clientes es recurrente: los 5 clientes
      hicieron 2 pedidos cada uno (>1), asi que el 100% repite
      compra. Los clientes 1 y 5 concentran el mayor gasto
      ($2.640 y $2.100), impulsados por la venta de laptops.

   Nota: las 10 ventas caen en marzo/2024, por lo que el
   resumen mensual (Consulta 1 y 4) devuelve un unico mes y
   ese mes coincide con el promedio general.
   ============================================================ */
