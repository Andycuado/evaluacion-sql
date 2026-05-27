/*
Aprendiz: Anderson Castrillón Rojas
Fecha: 27-05-2026
Ficha: 3066202
Hora: 10:58
*/

CREATE DATABASE IF NOT EXISTS tienda_db
CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE tienda_db;

/* Tabla: categorias */
CREATE TABLE categorias (
    id_categoria INT AUTO_INCREMENT PRIMARY KEY,
    nombre_categoria VARCHAR(50) NOT NULL UNIQUE,

    INDEX idx_categoria_nombre (nombre_categoria)
) ENGINE=InnoDB;

/* Tabla: subcategorias */
CREATE TABLE subcategorias (
    id_subcategoria INT AUTO_INCREMENT PRIMARY KEY,
    id_categoria INT NOT NULL,
    nombre_subcategoria VARCHAR(50) NOT NULL,

    CONSTRAINT fk_subcategoria_categoria
        FOREIGN KEY (id_categoria)
        REFERENCES categorias(id_categoria)
        ON DELETE CASCADE,

    INDEX idx_subcategoria_nombre (nombre_subcategoria),
    INDEX idx_subcategoria_categoria (id_categoria)
) ENGINE=InnoDB;

/* Tabla: proveedores */
CREATE TABLE proveedores (
    id_proveedor INT AUTO_INCREMENT PRIMARY KEY,
    nombre_proveedor VARCHAR(100) NOT NULL,
    nit_proveedor VARCHAR(20) NOT NULL UNIQUE,

    INDEX idx_proveedor_nombre (nombre_proveedor)
) ENGINE=InnoDB;

/* Tabla: clientes */
CREATE TABLE clientes (
    id_cliente INT AUTO_INCREMENT PRIMARY KEY,
    nombre_cliente VARCHAR(100) NOT NULL,
    correo_cliente VARCHAR(100) NOT NULL UNIQUE,
    telefono_cliente VARCHAR(20),

    INDEX idx_cliente_nombre (nombre_cliente),
    INDEX idx_cliente_correo (correo_cliente)
) ENGINE=InnoDB;

/* Tabla: administradores */
CREATE TABLE administradores (
    id_administrador INT AUTO_INCREMENT PRIMARY KEY,
    nombre_administrador VARCHAR(100) NOT NULL,
    usuario_administrador VARCHAR(50) NOT NULL UNIQUE,

    INDEX idx_admin_usuario (usuario_administrador)
) ENGINE=InnoDB;

/* Tabla: productos */
CREATE TABLE productos (
    id_producto INT AUTO_INCREMENT PRIMARY KEY,
    nombre_producto VARCHAR(100) NOT NULL,

    precio_producto DECIMAL(10,2) NOT NULL
        CHECK (precio_producto >= 0),

    stock_producto INT NOT NULL DEFAULT 0
        CHECK (stock_producto >= 0),

    id_subcategoria INT NOT NULL,
    id_proveedor INT NOT NULL,

    CONSTRAINT fk_producto_subcategoria
        FOREIGN KEY (id_subcategoria)
        REFERENCES subcategorias(id_subcategoria),

    CONSTRAINT fk_producto_proveedor
        FOREIGN KEY (id_proveedor)
        REFERENCES proveedores(id_proveedor),

    INDEX idx_producto_nombre (nombre_producto),
    INDEX idx_producto_precio (precio_producto),
    INDEX idx_producto_subcategoria (id_subcategoria),
    INDEX idx_producto_proveedor (id_proveedor)
) ENGINE=InnoDB;

/* Tabla: ventas */
CREATE TABLE ventas (
    id_venta INT AUTO_INCREMENT PRIMARY KEY,

    fecha_venta DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    id_cliente INT NOT NULL,
    id_administrador INT NOT NULL,

    total_venta DECIMAL(10,2) NOT NULL DEFAULT 0
        CHECK (total_venta >= 0),

    CONSTRAINT fk_venta_cliente
        FOREIGN KEY (id_cliente)
        REFERENCES clientes(id_cliente),

    CONSTRAINT fk_venta_administrador
        FOREIGN KEY (id_administrador)
        REFERENCES administradores(id_administrador),

    INDEX idx_venta_fecha (fecha_venta),
    INDEX idx_venta_cliente (id_cliente),
    INDEX idx_venta_administrador (id_administrador)
) ENGINE=InnoDB;

/* Tabla: detalle_ventas */
CREATE TABLE detalle_ventas (
    id_detalle_venta INT AUTO_INCREMENT PRIMARY KEY,

    id_venta INT NOT NULL,
    id_producto INT NOT NULL,

    cantidad_producto INT NOT NULL
        CHECK (cantidad_producto > 0),

    precio_unitario DECIMAL(10,2) NOT NULL
        CHECK (precio_unitario >= 0),

    subtotal_producto DECIMAL(10,2) GENERATED ALWAYS AS (
        cantidad_producto * precio_unitario
    ) STORED,

    CONSTRAINT fk_detalle_venta
        FOREIGN KEY (id_venta)
        REFERENCES ventas(id_venta)
        ON DELETE CASCADE,

    CONSTRAINT fk_detalle_producto
        FOREIGN KEY (id_producto)
        REFERENCES productos(id_producto),

    INDEX idx_detalle_venta (id_venta),
    INDEX idx_detalle_producto (id_producto)
) ENGINE=InnoDB;


/* Inserción de datos */

/* Categorías */
INSERT INTO categorias (nombre_categoria)
VALUES
('Tecnología'),
('Hogar');

/* Subcategorías */
INSERT INTO subcategorias (
    id_categoria,
    nombre_subcategoria
)
VALUES
(1, 'Laptops'),
(1, 'Audio'),
(2, 'Cocina');

/* Proveedores */
INSERT INTO proveedores (
    nombre_proveedor,
    nit_proveedor
)
VALUES
('Tech S.A', '900123456'),
('Hogar Ltda', '800987654');

/* Clientes */
INSERT INTO clientes (
    nombre_cliente,
    correo_cliente,
    telefono_cliente
)
VALUES
('Juan Perez', 'juan@mail.com', '3001112233'),
('Ana Lopez', 'ana@mail.com', '3014445566');

/* Administradores */
INSERT INTO administradores (
    nombre_administrador,
    usuario_administrador
)
VALUES
('Carlos Admin', 'carlos'),
('Maria Admin', 'maria');

/* Productos */
INSERT INTO productos (
    nombre_producto,
    precio_producto,
    stock_producto,
    id_subcategoria,
    id_proveedor
)
VALUES
('Laptop HP', 2500000, 10, 1, 1),
('Audífonos Sony', 150000, 30, 2, 1),
('Licuadora Oster', 120000, 15, 3, 2);

/* Ventas */
INSERT INTO ventas (
    id_cliente,
    id_administrador,
    total_venta
)
VALUES
(1, 1, 2650000),
(2, 2, 120000);

/* Detalle de ventas */
INSERT INTO detalle_ventas (
    id_venta,
    id_producto,
    cantidad_producto,
    precio_unitario
)
VALUES
(1, 1, 1, 2500000),
(1, 2, 1, 150000),
(2, 3, 1, 120000);


/* EJERCICIO 1
Producto más reciente al más antiguo.
- nombre del producto
- categoría
- subcategoría
*/ 

SELECT
    p.nombre_producto AS producto,
    c.nombre_categoria AS categoria,
    s.nombre_subcategoria AS subcategoria
FROM productos AS p
INNER JOIN subcategorias AS s
    ON p.id_subcategoria = s.id_subcategoria
INNER JOIN categorias AS c
    ON s.id_categoria = c.id_categoria
ORDER BY p.id_producto DESC;


/* EJERCICIO 2
Venta más reciente hasta la más antigua.
- cliente
- administrador
- total de venta
- fecha de venta
*/

SELECT
    cl.nombre_cliente AS cliente,
    a.nombre_administrador AS administrador,
    v.total_venta AS total,
    v.fecha_venta AS fecha
FROM ventas AS v
INNER JOIN clientes AS cl
    ON v.id_cliente = cl.id_cliente
INNER JOIN administradores AS a
    ON v.id_administrador = a.id_administrador
ORDER BY v.id_venta DESC;


/* EJERCICIO 3
Detalle de venta
- producto
- cantidad
- precio unitario
- subtotal
*/

SELECT
    p.nombre_producto AS producto,
    dv.cantidad_producto AS cantidad,
    dv.precio_unitario AS precio_unitario,
    dv.subtotal_producto AS subtotal
FROM detalle_ventas AS dv
INNER JOIN productos AS p
    ON dv.id_producto = p.id_producto
WHERE dv.id_venta = 1;


/* EJERCICIO 4
- producto
- proveedor
- NIT del proveedor
*/

SELECT
    p.nombre_producto AS producto,
    pr.nombre_proveedor AS proveedor,
    pr.nit_proveedor AS nit
FROM productos AS p
INNER JOIN proveedores AS pr
    ON p.id_proveedor = pr.id_proveedor
ORDER BY p.id_producto DESC;


/* EJERCICIO 5
- Total vendido por categoría.
- Funciones agregadas.
*/

SELECT
    c.nombre_categoria AS categoria,
    SUM(dv.subtotal_producto) AS total_vendido
FROM detalle_ventas AS dv
INNER JOIN productos AS p
    ON dv.id_producto = p.id_producto
INNER JOIN subcategorias AS s
    ON p.id_subcategoria = s.id_subcategoria
INNER JOIN categorias AS c
    ON s.id_categoria = c.id_categoria
GROUP BY c.nombre_categoria
ORDER BY total_vendido DESC;