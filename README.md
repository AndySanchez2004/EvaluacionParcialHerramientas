# Evaluación Parcial - Herramientas de Programación

Base de datos en PostgreSQL para una empresa de repuestos automotrices. Gestiona clientes, empleados, proveedores, categorías, productos, compras, ventas y pagos.

**Estudiante:** Andy Paúl Sánchez Pilaloa
**Asignatura:** Herramientas de Programación

## Contenido del repositorio

| Archivo / carpeta | Descripción |
|---|---|
| `Scripts/` | Script SQL con las tablas, la función, el procedimiento, los triggers y las pruebas |
| `Diagramas/` | Diagramas ERD generados con DBeaver y pgAdmin |
| `README.md` | Este archivo, con las reglas de negocio implementadas |

## Tablas

| N.º | Tabla | Entidad |
|---|---|---|
| 1 | `sgc_tbl_cliente` | Cliente |
| 2 | `sgc_tbl_empleado` | Empleado |
| 3 | `sgc_tbl_proveedor` | Proveedor |
| 4 | `sgc_tbl_categoria` | Categoría |
| 5 | `sgc_tbl_producto` | Producto |
| 6 | `sgc_tbl_compra` | Compra |
| 7 | `sgc_tbl_detallecompra` | Detalle de compra |
| 8 | `sgc_tbl_venta` | Venta |
| 9 | `sgc_tbl_detalleventa` | Detalle de venta |
| 10 | `sgc_tbl_pago` | Pago |

## Reglas de negocio implementadas

### Restricciones en las tablas

1. Cada registro tiene un identificador único de tipo `UUID` (`PRIMARY KEY`).
2. La cédula de clientes y empleados es única y debe tener 10 dígitos numéricos.
3. El RUC del proveedor es único y debe tener 13 dígitos.
4. El correo de clientes, empleados y proveedores no se puede repetir.
5. Clientes, empleados, proveedores, categorías y productos empiezan activos (`estado = TRUE`).
6. El salario del empleado debe ser mayor que 0.
7. El nombre de la categoría y el código del producto no se pueden repetir.
8. Todo producto pertenece a una categoría que exista (`FOREIGN KEY`).
9. El precio del producto debe ser mayor que 0 y el stock no puede ser negativo.
10. Un proveedor no puede tener dos compras con el mismo número de factura.
11. El estado de una compra o venta solo puede ser `PENDIENTE`, `COMPLETADA` o `ANULADA`.
12. En los detalles, la cantidad y el costo o precio unitario deben ser mayores que 0.
13. No se puede repetir un producto en la misma compra o venta.
14. El subtotal de cada detalle se calcula solo (`cantidad * costo` o `cantidad * precio`).
15. El monto del pago debe ser mayor que 0 y su estado por defecto es `CONFIRMADO`.
16. No se pueden eliminar registros que otras tablas usan (`ON DELETE RESTRICT`).

### Objetos programables

| Objeto | Nombre | Qué hace |
|---|---|---|
| Función | `func_sgc_calcular_total_compra` | Calcula el total de una compra sumando los subtotales de su detalle. |
| Procedimiento | `proc_sgc_registrar_compra` | Registra la cabecera y los detalles de una compra recibidos en JSONB. Valida el proveedor, el empleado y los productos; si algo falla, se revierte toda la transacción. |
| Trigger 1 | `tg_sgc_aumentar_stock` | Cuando se registra un detalle de una compra `COMPLETADA`, suma la cantidad al stock del producto. |
| Trigger 2 | `tg_sgc_actualizar_total_compra` | Cuando se registra un detalle, actualiza el total de la compra usando la función. |

## Cómo ejecutar

1. Crear la base de datos en pgAdmin.
2. Abrir el Query Tool sobre la base y ejecutar la creación de tablas.
3. Ejecutar la función, el procedimiento y los triggers.
4. Ejecutar las pruebas una por una (los `CALL` deben ejecutarse solos).

## Herramientas utilizadas

- PostgreSQL 18
- pgAdmin 4
- DBeaver
