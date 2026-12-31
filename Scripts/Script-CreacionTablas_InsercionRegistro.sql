--Script para crear las tablas (Mismo que se uso en la semana 6)
CREATE TABLE sgc_tbl_cliente(
    id_cliente UUID PRIMARY KEY,
    cedula CHAR(10) NOT NULL UNIQUE,
    nombre VARCHAR(150) NOT NULL,
    correo VARCHAR(150) NOT NULL UNIQUE,
    telefono CHAR(10), 
    direccion VARCHAR(200),
    estado BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT chk_sgc_tbl_cliente_cedula
        CHECK (cedula ~ '^[0-9]{10}$')
)

CREATE TABLE sgc_tbl_empleado(
    id_empleado UUID PRIMARY KEY,
    cedula CHAR(10) NOT NULL UNIQUE,
    nombre VARCHAR(150) NOT NULL,
    correo VARCHAR(150) NOT NULL UNIQUE,
    cargo VARCHAR(100) NOT NULL,
    salario NUMERIC(10,2) NOT NULL,
    fecha_contrato DATE NOT NULL DEFAULT CURRENT_DATE,
    estado BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT chk_sgc_tbl_empleado_cedula
        CHECK (cedula ~ '^[0-9]{10}$'),
    CONSTRAINT chk_sgc_tbl_empleado_salario
        CHECK (salario > 0)    
)

CREATE TABLE sgc_tbl_proveedor(
    id_proveedor UUID PRIMARY KEY,
    ruc CHAR(13) NOT NULL UNIQUE,
    razon_social VARCHAR(150) NOT NULL,
    correo VARCHAR(150) NOT NULL UNIQUE,
    telefono CHAR(10), 
    direccion VARCHAR(200),
    estado BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT chk_sgc_tbl_proveedor_ruc
        CHECK (ruc ~ '^[0-9]{13}$')
)

CREATE TABLE sgc_tbl_categoria(
    id_categoria UUID PRIMARY KEY,
    nombre VARCHAR(150) NOT NULL UNIQUE,
    descripcion TEXT,
    estado BOOLEAN NOT NULL DEFAULT TRUE
)

CREATE TABLE sgc_tbl_producto(
    id_producto UUID PRIMARY KEY,
    id_categoria UUID NOT NULL,
    codigo VARCHAR(20) NOT NULL UNIQUE,
    nombre VARCHAR(150) NOT NULL,
    descripcion TEXT, 
    precio NUMERIC(10,2) NOT NULL,
    stock INTEGER NOT NULL DEFAULT 0,
    estado BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT fk_sgc_tbl_producto_sgc_tbl_categoria
        FOREIGN KEY (id_categoria)
        REFERENCES sgc_tbl_categoria(id_categoria)
        ON DELETE RESTRICT,
    CONSTRAINT chk_sgc_tbl_producto_precio
        CHECK (precio > 0),
    CONSTRAINT chk_sgc_tbl_producto_stock
        CHECK (stock >= 0)
)

CREATE TABLE sgc_tbl_compra(
    id_compra UUID PRIMARY KEY,
    fecha DATE NOT NULL DEFAULT CURRENT_DATE,
    total NUMERIC(10,2) NOT NULL DEFAULT 0,
    id_proveedor UUID NOT NULL,
    id_empleado UUID NOT NULL, 
    numero_factura VARCHAR(30) NOT NULL,
    estado VARCHAR(15) NOT NULL,
    CONSTRAINT fk_sgc_tbl_compra_sgc_tbl_proveedor
        FOREIGN KEY (id_proveedor)
        REFERENCES sgc_tbl_proveedor(id_proveedor)
        ON DELETE RESTRICT,
    CONSTRAINT fk_sgc_tbl_compra_sgc_tbl_empleado
        FOREIGN KEY (id_empleado)
        REFERENCES sgc_tbl_empleado(id_empleado)
        ON DELETE RESTRICT,
    CONSTRAINT chk_sgc_tbl_compra_total
        CHECK (total >= 0),
    CONSTRAINT uq_sgc_tbl_compra_pf
        UNIQUE (id_proveedor, numero_factura),
    CONSTRAINT chk_sgc_tbl_compra_estado
        CHECK (estado IN ('PENDIENTE','COMPLETADA','ANULADA'))    
)

CREATE TABLE sgc_tbl_detallecompra(
    id_det_compra UUID PRIMARY KEY,
    id_compra UUID NOT NULL,
    id_producto UUID NOT NULL,
    cantidad INTEGER NOT NULL,
    costo_unitario NUMERIC(10,2) NOT NULL,
    subtotal NUMERIC(10,2) GENERATED ALWAYS AS (cantidad * costo_unitario) STORED,
    CONSTRAINT fk_sgc_tbl_detallecompra_sgc_tbl_compra
        FOREIGN KEY (id_compra)
        REFERENCES sgc_tbl_compra(id_compra)
        ON DELETE RESTRICT,
    CONSTRAINT fk_sgc_tbl_detallecompra_sgc_tbl_producto
        FOREIGN KEY (id_producto)
        REFERENCES sgc_tbl_producto(id_producto)
        ON DELETE RESTRICT,
    CONSTRAINT chk_sgc_tbl_detallecompra_cantidad
        CHECK (cantidad > 0),
    CONSTRAINT chk_sgc_tbl_detallecompra_costo_unitario
        CHECK (costo_unitario > 0),
    CONSTRAINT uq_sgc_tbl_detallecompra_ip
        UNIQUE (id_compra, id_producto)    
)

CREATE TABLE sgc_tbl_venta(
    id_venta UUID PRIMARY KEY,
    fecha DATE NOT NULL DEFAULT CURRENT_DATE,
    total NUMERIC(10,2) NOT NULL DEFAULT 0,
    id_cliente UUID NOT NULL,
    id_empleado UUID NOT NULL, 
    numero_factura VARCHAR(30) NOT NULL,
    estado VARCHAR(15) NOT NULL,
    CONSTRAINT fk_sgc_tbl_venta_sgc_tbl_cliente
        FOREIGN KEY (id_cliente)
        REFERENCES sgc_tbl_cliente(id_cliente)
        ON DELETE RESTRICT,
    CONSTRAINT fk_sgc_tbl_venta_sgc_tbl_empleado
        FOREIGN KEY (id_empleado)
        REFERENCES sgc_tbl_empleado(id_empleado)
        ON DELETE RESTRICT,
    CONSTRAINT chk_sgc_tbl_venta_total
        CHECK (total >= 0),
    CONSTRAINT chk_sgc_tbl_venta_estado
        CHECK (estado IN ('PENDIENTE','COMPLETADA','ANULADA'))    
)

CREATE TABLE sgc_tbl_detalleventa(
    id_det_venta UUID PRIMARY KEY,
    id_venta UUID NOT NULL,
    id_producto UUID NOT NULL,
    cantidad INTEGER NOT NULL,
    precio_unitario NUMERIC(10,2) NOT NULL,
    subtotal NUMERIC(10,2) GENERATED ALWAYS AS (cantidad * precio_unitario) STORED,
    CONSTRAINT fk_sgc_tbl_detalleventa_sgc_tbl_venta
        FOREIGN KEY (id_venta)
        REFERENCES sgc_tbl_venta(id_venta)
        ON DELETE RESTRICT,
    CONSTRAINT fk_sgc_tbl_detalleventa_sgc_tbl_producto
        FOREIGN KEY (id_producto)
        REFERENCES sgc_tbl_producto(id_producto)
        ON DELETE RESTRICT,
    CONSTRAINT chk_sgc_tbl_detalleventa_cantidad
        CHECK (cantidad > 0),
    CONSTRAINT chk_sgc_tbl_detalleventa_precio_unitario
        CHECK (precio_unitario > 0),
    CONSTRAINT uq_sgc_tbl_detalleventa_ip
        UNIQUE (id_venta, id_producto)    
)

CREATE TABLE sgc_tbl_pago(
    id_pago UUID PRIMARY KEY,
    id_venta UUID NOT NULL,
    fecha DATE NOT NULL DEFAULT CURRENT_DATE,
    monto NUMERIC(10,2) NOT NULL,
    metodo_pago VARCHAR(20) NOT NULL,
    referencia VARCHAR(300) NOT NULL,
    estado VARCHAR(20) NOT NULL DEFAULT 'CONFIRMADO',
    CONSTRAINT fk_sgc_tbl_pago_sgc_tbl_venta
        FOREIGN KEY (id_venta)
        REFERENCES sgc_tbl_venta(id_venta)
        ON DELETE RESTRICT,
    CONSTRAINT chk_sgc_tbl_pago_monto
        CHECK (monto > 0),
    CONSTRAINT chk_sgc_tbl_pago_estado
        CHECK (estado IN ('PENDIENTE','CONFIRMADO','ANULADO'))    
)







--Insercion de registros (Mismo de la semana 6)
INSERT INTO sgc_tbl_cliente (id_cliente, cedula, nombre, correo) VALUES
  ('10000000-0000-4000-8000-000000000001', '1700000001', 'Ana Vera', 'cliente1@example.com'),
  ('10000000-0000-4000-8000-000000000002', '1700000002', 'Luis Mora', 'cliente2@example.com'),
  ('10000000-0000-4000-8000-000000000003', '1700000003', 'Eva Ramos', 'cliente3@example.com'),
  ('10000000-0000-4000-8000-000000000004', '1700000004', 'Juan Paz', 'cliente4@example.com'),
  ('10000000-0000-4000-8000-000000000005', '1700000005', 'Rosa León', 'cliente5@example.com');

INSERT INTO sgc_tbl_empleado (id_empleado, cedula, nombre, correo, cargo, salario) VALUES
  ('20000000-0000-4000-8000-000000000001', '1800000001', 'Elena Gil', 'empleado1@example.com', 'Asesor comercial', 650),
  ('20000000-0000-4000-8000-000000000002', '1800000002', 'Pedro Luna', 'empleado2@example.com', 'Asesor comercial', 700),
  ('20000000-0000-4000-8000-000000000003', '1800000003', 'Sara Cruz', 'empleado3@example.com', 'Asesor comercial', 750),
  ('20000000-0000-4000-8000-000000000004', '1800000004', 'Raúl Ruiz', 'empleado4@example.com', 'Asesor comercial', 800),
  ('20000000-0000-4000-8000-000000000005', '1800000005', 'Julia Ríos', 'empleado5@example.com', 'Asesor comercial', 850);

INSERT INTO sgc_tbl_proveedor (id_proveedor, ruc, razon_social, correo) VALUES
  ('30000000-0000-4000-8000-000000000001', '1790000001001', 'Papel Norte', 'ventas1@example.com'),
  ('30000000-0000-4000-8000-000000000002', '1790000002001', 'Tinta Sur', 'ventas2@example.com'),
  ('30000000-0000-4000-8000-000000000003', '1790000003001', 'OfiCentro', 'ventas3@example.com'),
  ('30000000-0000-4000-8000-000000000004', '1790000004001', 'Archivo Plus', 'ventas4@example.com'),
  ('30000000-0000-4000-8000-000000000005', '1790000005001', 'Arte Andino', 'ventas5@example.com');

INSERT INTO sgc_tbl_categoria (id_categoria, nombre) VALUES
  ('40000000-0000-4000-8000-000000000001', 'Papel'),
  ('40000000-0000-4000-8000-000000000002', 'Escritura'),
  ('40000000-0000-4000-8000-000000000003', 'Cuadernos'),
  ('40000000-0000-4000-8000-000000000004', 'Archivo'),
  ('40000000-0000-4000-8000-000000000005', 'Pintura');

INSERT INTO sgc_tbl_producto (id_producto, id_categoria, codigo, nombre, precio, stock) VALUES
  ('50000000-0000-4000-8000-000000000001', '40000000-0000-4000-8000-000000000001', 'P001', 'Resma A4', 2, 8),
  ('50000000-0000-4000-8000-000000000002', '40000000-0000-4000-8000-000000000002', 'P002', 'Marcador', 4, 8),
  ('50000000-0000-4000-8000-000000000003', '40000000-0000-4000-8000-000000000003', 'P003', 'Cuaderno A5', 6, 8),
  ('50000000-0000-4000-8000-000000000004', '40000000-0000-4000-8000-000000000004', 'P004', 'Carpeta', 8, 8),
  ('50000000-0000-4000-8000-000000000005', '40000000-0000-4000-8000-000000000005', 'P005', 'Acuarelas', 10, 8);

INSERT INTO sgc_tbl_compra (id_compra, id_proveedor, id_empleado, numero_factura, total, estado) VALUES
  ('60000000-0000-4000-8000-000000000001', '30000000-0000-4000-8000-000000000001', '20000000-0000-4000-8000-000000000001', 'C-001', 10, 'COMPLETADA'),
  ('60000000-0000-4000-8000-000000000002', '30000000-0000-4000-8000-000000000002', '20000000-0000-4000-8000-000000000002', 'C-002', 20, 'COMPLETADA'),
  ('60000000-0000-4000-8000-000000000003', '30000000-0000-4000-8000-000000000003', '20000000-0000-4000-8000-000000000003', 'C-003', 30, 'COMPLETADA'),
  ('60000000-0000-4000-8000-000000000004', '30000000-0000-4000-8000-000000000004', '20000000-0000-4000-8000-000000000004', 'C-004', 40, 'COMPLETADA'),
  ('60000000-0000-4000-8000-000000000005', '30000000-0000-4000-8000-000000000005', '20000000-0000-4000-8000-000000000005', 'C-005', 50, 'COMPLETADA');

INSERT INTO sgc_tbl_detallecompra (id_det_compra, id_compra, id_producto, cantidad, costo_unitario) VALUES
  ('70000000-0000-4000-8000-000000000001', '60000000-0000-4000-8000-000000000001', '50000000-0000-4000-8000-000000000001', 10, 1),
  ('70000000-0000-4000-8000-000000000002', '60000000-0000-4000-8000-000000000002', '50000000-0000-4000-8000-000000000002', 10, 2),
  ('70000000-0000-4000-8000-000000000003', '60000000-0000-4000-8000-000000000003', '50000000-0000-4000-8000-000000000003', 10, 3),
  ('70000000-0000-4000-8000-000000000004', '60000000-0000-4000-8000-000000000004', '50000000-0000-4000-8000-000000000004', 10, 4),
  ('70000000-0000-4000-8000-000000000005', '60000000-0000-4000-8000-000000000005', '50000000-0000-4000-8000-000000000005', 10, 5);

INSERT INTO sgc_tbl_venta (id_venta, id_cliente, id_empleado, numero_factura, total, estado) VALUES
  ('80000000-0000-4000-8000-000000000001', '10000000-0000-4000-8000-000000000001', '20000000-0000-4000-8000-000000000001', 'V-001', 4, 'COMPLETADA'),
  ('80000000-0000-4000-8000-000000000002', '10000000-0000-4000-8000-000000000002', '20000000-0000-4000-8000-000000000002', 'V-002', 8, 'COMPLETADA'),
  ('80000000-0000-4000-8000-000000000003', '10000000-0000-4000-8000-000000000003', '20000000-0000-4000-8000-000000000003', 'V-003', 12, 'COMPLETADA'),
  ('80000000-0000-4000-8000-000000000004', '10000000-0000-4000-8000-000000000004', '20000000-0000-4000-8000-000000000004', 'V-004', 16, 'COMPLETADA'),
  ('80000000-0000-4000-8000-000000000005', '10000000-0000-4000-8000-000000000005', '20000000-0000-4000-8000-000000000005', 'V-005', 20, 'COMPLETADA');

INSERT INTO sgc_tbl_detalleventa (id_det_venta, id_venta, id_producto, cantidad, precio_unitario) VALUES
  ('90000000-0000-4000-8000-000000000001', '80000000-0000-4000-8000-000000000001', '50000000-0000-4000-8000-000000000001', 2, 2),
  ('90000000-0000-4000-8000-000000000002', '80000000-0000-4000-8000-000000000002', '50000000-0000-4000-8000-000000000002', 2, 4),
  ('90000000-0000-4000-8000-000000000003', '80000000-0000-4000-8000-000000000003', '50000000-0000-4000-8000-000000000003', 2, 6),
  ('90000000-0000-4000-8000-000000000004', '80000000-0000-4000-8000-000000000004', '50000000-0000-4000-8000-000000000004', 2, 8),
  ('90000000-0000-4000-8000-000000000005', '80000000-0000-4000-8000-000000000005', '50000000-0000-4000-8000-000000000005', 2, 10);

INSERT INTO sgc_tbl_pago (id_pago, id_venta, monto, metodo_pago, referencia) VALUES
  ('a0000000-0000-4000-8000-000000000001', '80000000-0000-4000-8000-000000000001', 4, 'TRANSFERENCIA', 'REF-001'),
  ('a0000000-0000-4000-8000-000000000002', '80000000-0000-4000-8000-000000000002', 8, 'TRANSFERENCIA', 'REF-002'),
  ('a0000000-0000-4000-8000-000000000003', '80000000-0000-4000-8000-000000000003', 12, 'TRANSFERENCIA', 'REF-003'),
  ('a0000000-0000-4000-8000-000000000004', '80000000-0000-4000-8000-000000000004', 16, 'TRANSFERENCIA', 'REF-004'),
  ('a0000000-0000-4000-8000-000000000005', '80000000-0000-4000-8000-000000000005', 20, 'TRANSFERENCIA', 'REF-005');




SELECT 'cliente' AS tabla, COUNT(*) AS registros FROM sgc_tbl_cliente
UNION ALL
SELECT 'empleado' AS tabla, COUNT(*) AS registros FROM sgc_tbl_empleado
UNION ALL
SELECT 'proveedor' AS tabla, COUNT(*) AS registros FROM sgc_tbl_proveedor
UNION ALL
SELECT 'categoria' AS tabla, COUNT(*) AS registros FROM sgc_tbl_categoria
UNION ALL
SELECT 'producto' AS tabla, COUNT(*) AS registros FROM sgc_tbl_producto
UNION ALL
SELECT 'compra' AS tabla, COUNT(*) AS registros FROM sgc_tbl_compra
UNION ALL
SELECT 'detallecompra' AS tabla, COUNT(*) AS registros FROM sgc_tbl_detallecompra
UNION ALL
SELECT 'venta' AS tabla, COUNT(*) AS registros FROM sgc_tbl_venta
UNION ALL
SELECT 'detalleventa' AS tabla, COUNT(*) AS registros FROM sgc_tbl_detalleventa
UNION ALL
SELECT 'pago' AS tabla, COUNT(*) AS registros FROM sgc_tbl_pago;

