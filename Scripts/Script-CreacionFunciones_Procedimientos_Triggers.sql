
--Implementación de reglas de negocio


--Funcion
CREATE OR REPLACE FUNCTION func_sgc_calcular_total_compra(
    input_id_compra UUID
)
RETURNS NUMERIC
LANGUAGE plpgsql
AS $$
DECLARE
    valor_total NUMERIC(10,2);
BEGIN
    SELECT COALESCE(SUM(subtotal), 0)
    INTO valor_total
    FROM sgc_tbl_detallecompra
    WHERE id_compra = input_id_compra;

    RETURN valor_total;
END;
$$;


-- Procedimiento

CREATE OR REPLACE PROCEDURE proc_sgc_registrar_compra(
    input_id_proveedor UUID,
    input_id_empleado UUID,
    input_numero_factura VARCHAR,
    input_detalles JSONB
)
LANGUAGE plpgsql
AS $$
DECLARE
    value_id_compra UUID;
    value_detalle JSONB;
    value_id_producto UUID;
    value_cantidad_prod INTEGER;
    value_costo_unit NUMERIC(10,2);
BEGIN
    IF NOT EXISTS (SELECT 1 FROM sgc_tbl_proveedor WHERE id_proveedor = input_id_proveedor) THEN
        RAISE EXCEPTION 'El proveedor % no existe.', input_id_proveedor;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM sgc_tbl_empleado WHERE id_empleado = input_id_empleado) THEN
        RAISE EXCEPTION 'El empleado % no existe.', input_id_empleado;
    END IF;

    IF input_detalles IS NULL OR jsonb_array_length(input_detalles) = 0 THEN
        RAISE EXCEPTION 'La compra debe tener al menos un producto.';
    END IF;

    value_id_compra := gen_random_uuid();

    INSERT INTO sgc_tbl_compra(id_compra, id_proveedor, id_empleado, numero_factura, estado)
    VALUES (value_id_compra, input_id_proveedor, input_id_empleado, input_numero_factura, 'COMPLETADA');

    FOR value_detalle IN SELECT * FROM jsonb_array_elements(input_detalles)
    LOOP
        value_id_producto := (value_detalle->>'id_producto')::UUID;
        value_cantidad_prod := (value_detalle->>'cantidad')::INTEGER;
        value_costo_unit := (value_detalle->>'costo_unitario')::NUMERIC;

        IF NOT EXISTS (SELECT 1 FROM sgc_tbl_producto WHERE id_producto = value_id_producto) THEN
            RAISE EXCEPTION 'El producto % no existe.', value_id_producto;
        END IF;

        IF value_cantidad_prod IS NULL OR value_cantidad_prod <= 0 THEN
            RAISE EXCEPTION 'Cantidad no válida para el producto %', value_id_producto;
        END IF;

        IF value_costo_unit IS NULL OR value_costo_unit <= 0 THEN
            RAISE EXCEPTION 'Costo no válido para el producto %', value_id_producto;
        END IF;

        IF EXISTS (
            SELECT 1 FROM sgc_tbl_detallecompra WHERE id_compra = value_id_compra AND id_producto = value_id_producto
        ) THEN
            RAISE EXCEPTION 'El producto % está repetido en la compra.', value_id_producto;
        END IF;

        INSERT INTO sgc_tbl_detallecompra(id_det_compra, id_compra, id_producto, cantidad, costo_unitario)
        VALUES (gen_random_uuid(), value_id_compra, value_id_producto, value_cantidad_prod, value_costo_unit);
    END LOOP;

    COMMIT;

    RAISE NOTICE 'Compra % registrada correctamente.', input_numero_factura;
END;
$$;


-- Trigger 1

CREATE OR REPLACE FUNCTION func_sgc_tg_aumentar_stock()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    value_estado VARCHAR(15);
BEGIN
    SELECT estado INTO value_estado
    FROM sgc_tbl_compra
    WHERE id_compra = NEW.id_compra;

    IF value_estado = 'COMPLETADA' THEN
        UPDATE sgc_tbl_producto
        SET stock = stock + NEW.cantidad
        WHERE id_producto = NEW.id_producto;
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER tg_sgc_aumentar_stock
AFTER INSERT ON sgc_tbl_detallecompra
FOR EACH ROW
EXECUTE FUNCTION func_sgc_tg_aumentar_stock();


-- Trigger 2

CREATE OR REPLACE FUNCTION func_sgc_tg_actualizar_total_compra()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE sgc_tbl_compra
    SET total = func_sgc_calcular_total_compra(NEW.id_compra)
    WHERE id_compra = NEW.id_compra;

    RETURN NEW;
END;
$$;

CREATE TRIGGER tg_sgc_actualizar_total_compra
AFTER INSERT ON sgc_tbl_detallecompra
FOR EACH ROW
EXECUTE FUNCTION func_sgc_tg_actualizar_total_compra();

-------------------------------------------------------------------------------------------------------------------------------------------------------


-- Prueba Funcion
SELECT func_sgc_calcular_total_compra('60000000-0000-4000-8000-000000000001') AS total_c001;


--------------------------------------------------------------------------------------------------------------------------------------------------------

-- Prueba Procedimiento Valido
CALL proc_sgc_registrar_compra(
    '30000000-0000-4000-8000-000000000001'::UUID,
    '20000000-0000-4000-8000-000000000001'::UUID,
    'C-100',
    '[
        {"id_producto": "50000000-0000-4000-8000-000000000001", "cantidad": 10, "costo_unitario": 5},
        {"id_producto": "50000000-0000-4000-8000-000000000002", "cantidad": 4, "costo_unitario": 15}
    ]'
);

-- Revisar
SELECT numero_factura, estado, total FROM sgc_tbl_compra WHERE numero_factura = 'C-100';
SELECT codigo, nombre, stock FROM sgc_tbl_producto ORDER BY codigo;

-- Prueba Procedimiento invalido
CALL proc_sgc_registrar_compra(
    '30000000-0000-4000-8000-000000000002'::UUID,
    '20000000-0000-4000-8000-000000000002'::UUID,
    'C-101',
    '[
        {"id_producto": "50000000-0000-4000-8000-000000000003", "cantidad": 5, "costo_unitario": 3.5},
        {"id_producto": "50000000-0000-4000-8000-000000000099", "cantidad": 2, "costo_unitario": 10}
    ]'
);

-- Revisar 
SELECT COUNT(*) AS compras_c101 FROM sgc_tbl_compra WHERE numero_factura = 'C-101';
SELECT codigo, nombre, stock FROM sgc_tbl_producto WHERE codigo = 'P003';
-------------------------------------------------------------------------------------------------------------------------------------------------------------

-- Prueba trigger
INSERT INTO sgc_tbl_compra(id_compra, id_proveedor, id_empleado, numero_factura, estado)
VALUES ('60000000-0000-4000-8000-000000000101', '30000000-0000-4000-8000-000000000003',
        '20000000-0000-4000-8000-000000000003', 'C-102', 'COMPLETADA');

SELECT codigo, nombre, stock FROM sgc_tbl_producto WHERE codigo = 'P004';


-- Prueba triger 1 y 2
INSERT INTO sgc_tbl_detallecompra(id_det_compra, id_compra, id_producto, cantidad, costo_unitario)
VALUES ('70000000-0000-4000-8000-000000000101', '60000000-0000-4000-8000-000000000101',
        '50000000-0000-4000-8000-000000000004', 3, 70);

SELECT numero_factura, total FROM sgc_tbl_compra WHERE numero_factura = 'C-102';
SELECT codigo, nombre, stock FROM sgc_tbl_producto WHERE codigo = 'P004';