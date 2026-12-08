-- =============================================================================
-- SHORT N' SWEET BAKERY - BASE DE DATOS RELACIONAL (SQL)
-- Universidad APEC - Facultad de Ciencias e Ingeniería
-- Carrera: Ingeniería de Software | Asignatura: Diseño Web
-- Grupo No. 01:
--   Anna Kunhardt      (A00121849)
--   Darwin Rodriguez   (A00123457)
--   Merdrys Dickson    (A00122032)
--   Ricardo Jiménez    (A00121883)
--   Samuel Perez       (A00121974)
--
-- Basado en: Anexo B (Diagrama de Base de Datos - Figura 2, Documento de Visión v1.0)
-- Compatible con: MySQL 5.7+, MySQL 8.0+, MariaDB y phpMyAdmin / XAMPP.
-- =============================================================================

CREATE DATABASE IF NOT EXISTS short_n_sweet_bakery
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE short_n_sweet_bakery;

-- Desactivar temporalmente revisión de claves foráneas para creación limpia
SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS OPINION;
DROP TABLE IF EXISTS DETALLE_PEDIDO;
DROP TABLE IF EXISTS PAGO;
DROP TABLE IF EXISTS ENTREGA;
DROP TABLE IF EXISTS PEDIDO;
DROP TABLE IF EXISTS CLIENTE;
DROP TABLE IF EXISTS PRODUCTO;
DROP TABLE IF EXISTS CATEGORIA;
SET FOREIGN_KEY_CHECKS = 1;

-- -----------------------------------------------------------------------------
-- 1. TABLA: CATEGORIA
-- Representa las líneas principales de repostería artesanal
-- -----------------------------------------------------------------------------
CREATE TABLE CATEGORIA (
    id_categoria INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL,
    descripcion VARCHAR(200) NULL,
    creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- -----------------------------------------------------------------------------
-- 2. TABLA: PRODUCTO
-- Almacena los postres con precios fijos en RD$, imágenes y disponibilidad
-- -----------------------------------------------------------------------------
CREATE TABLE PRODUCTO (
    id_producto INT AUTO_INCREMENT PRIMARY KEY,
    id_categoria INT NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    descripcion TEXT NULL,
    precio DECIMAL(10,2) NOT NULL,
    imagen_uri VARCHAR(255) NULL,
    disponibilidad ENUM('Disponible', 'Agotado', 'Bajo Pedido') NOT NULL DEFAULT 'Disponible',
    creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_producto_categoria
        FOREIGN KEY (id_categoria) REFERENCES CATEGORIA(id_categoria)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- -----------------------------------------------------------------------------
-- 3. TABLA: CLIENTE
-- Clientes que realizan órdenes en la plataforma web
-- -----------------------------------------------------------------------------
CREATE TABLE CLIENTE (
    id_cliente INT AUTO_INCREMENT PRIMARY KEY,
    nombre_completo VARCHAR(100) NOT NULL,
    telefono VARCHAR(20) NOT NULL,
    correo VARCHAR(100) NOT NULL,
    registrado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- -----------------------------------------------------------------------------
-- 4. TABLA: PEDIDO
-- Cabecera del pedido realizado con su número único (#SNS-XXXXXX)
-- -----------------------------------------------------------------------------
CREATE TABLE PEDIDO (
    id_pedido INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT NOT NULL,
    numero_orden VARCHAR(20) NOT NULL UNIQUE,
    fecha DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    subtotal DECIMAL(10,2) NOT NULL,
    costo_envio DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    total DECIMAL(10,2) NOT NULL,
    estado ENUM('Pendiente', 'En Preparacion', 'Listo para Retiro', 'En Camino', 'Entregado', 'Cancelado') NOT NULL DEFAULT 'Pendiente',
    CONSTRAINT fk_pedido_cliente
        FOREIGN KEY (id_cliente) REFERENCES CLIENTE(id_cliente)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- -----------------------------------------------------------------------------
-- 5. TABLA: DETALLE_PEDIDO
-- Postres y cantidades que componen cada pedido
-- -----------------------------------------------------------------------------
CREATE TABLE DETALLE_PEDIDO (
    id_detalle INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT NOT NULL,
    id_producto INT NOT NULL,
    cantidad INT NOT NULL DEFAULT 1,
    precio_unitario DECIMAL(10,2) NOT NULL,
    subtotal DECIMAL(10,2) NOT NULL,
    CONSTRAINT fk_detalle_pedido
        FOREIGN KEY (id_pedido) REFERENCES PEDIDO(id_pedido)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_detalle_producto
        FOREIGN KEY (id_producto) REFERENCES PRODUCTO(id_producto)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- -----------------------------------------------------------------------------
-- 6. TABLA: PAGO
-- Registro de confirmación de pago por tarjeta de crédito/débito
-- -----------------------------------------------------------------------------
CREATE TABLE PAGO (
    id_pago INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT NOT NULL UNIQUE,
    titular VARCHAR(100) NOT NULL,
    ultimos_4 CHAR(4) NOT NULL,
    monto DECIMAL(10,2) NOT NULL,
    estado ENUM('Aprobado', 'Pendiente', 'Rechazado') NOT NULL DEFAULT 'Aprobado',
    fecha_pago TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_pago_pedido
        FOREIGN KEY (id_pedido) REFERENCES PEDIDO(id_pedido)
        ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

-- -----------------------------------------------------------------------------
-- 7. TABLA: ENTREGA
-- Logística de entrega: Pick up (Retiro en tienda) o Shipping (Envío)
-- -----------------------------------------------------------------------------
CREATE TABLE ENTREGA (
    id_entrega INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT NOT NULL UNIQUE,
    modalidad ENUM('Pick up', 'Shipping') NOT NULL DEFAULT 'Pick up',
    direccion VARCHAR(255) NULL,
    fecha_hora_retiro DATETIME NULL,
    entregado BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT fk_entrega_pedido
        FOREIGN KEY (id_pedido) REFERENCES PEDIDO(id_pedido)
        ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

-- -----------------------------------------------------------------------------
-- 8. TABLA: OPINION
-- Reseñas y valoraciones de 1 a 5 estrellas dejadas por los clientes
-- -----------------------------------------------------------------------------
CREATE TABLE OPINION (
    id_opinion INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT NOT NULL,
    id_producto INT NOT NULL,
    calificacion TINYINT NOT NULL CHECK (calificacion BETWEEN 1 AND 5),
    comentario TEXT NULL,
    fecha DATE NOT NULL,
    CONSTRAINT fk_opinion_cliente
        FOREIGN KEY (id_cliente) REFERENCES CLIENTE(id_cliente)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_opinion_producto
        FOREIGN KEY (id_producto) REFERENCES PRODUCTO(id_producto)
        ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;


-- =============================================================================
-- INSERCIÓN DE DATOS INICIALES (SEMILLA / SEED DATA)
-- =============================================================================

-- Categorías oficiales (Módulo 1 y 2)
INSERT INTO CATEGORIA (id_categoria, nombre, descripcion) VALUES
(1, 'Cheesecakes', 'Cremosos pasteles de queso horneados al estilo tradicional y gourmet.'),
(2, 'Rolls', 'Esponjosos roles y cinnamon rolls con masa madre y glaseados especiales.'),
(3, 'Cookies', 'Galletas artesanales estilo Nueva York con centro derretido.'),
(4, 'Flan', 'Flanes tradicionales caseros con caramelo ámbar y textura sedosa.');

-- Catálogo oficial de postres con precios fijos en RD$
INSERT INTO PRODUCTO (id_producto, id_categoria, nombre, descripcion, precio, imagen_uri, disponibilidad) VALUES
-- Cheesecakes
(1, 1, 'Classic New York Cheesecake', 'Cremoso cheesecake estilo Nueva York horneado a fuego lento con base crocante de galletas graham y vainilla de Madagascar.', 950.00, 'https://images.unsplash.com/photo-1533134242443-d4fd215305ad?auto=format&fit=crop&w=800&q=80', 'Disponible'),
(2, 1, 'Strawberry Swirl Cheesecake', 'Nuestra clásica crema de queso con un remolino artesanal de mermelada de fresas frescas maceradas y fresas glaseadas.', 1100.00, 'https://images.unsplash.com/photo-1565958011703-44f9829ba187?auto=format&fit=crop&w=800&q=80', 'Disponible'),
(3, 1, 'Salted Caramel & Pecan Cheesecake', 'Fusión de caramelo salado hecho en casa con nueces pecanas tostadas crujientes sobre terciopelo de queso crema.', 1250.00, 'https://images.unsplash.com/photo-1508737027454-e6454ef45afd?auto=format&fit=crop&w=800&q=80', 'Bajo Pedido'),
(4, 1, 'Passion Fruit (Chinola) Bliss', 'Equilibrio tropical perfecto entre dulce y cítrico con coulis de chinola dominicana fresca sobre base dorada.', 1050.00, 'https://images.unsplash.com/photo-1524351199678-941a58a3df50?auto=format&fit=crop&w=800&q=80', 'Disponible'),

-- Rolls
(5, 2, 'Classic Cinnamon Roll Glaseado', 'Esponjoso rol artesanal fermentado 24h, relleno de canela de Ceilán, azúcar morena y cubierto de glaseado de queso crema.', 240.00, 'https://images.unsplash.com/photo-1509440159596-0249088772ff?auto=format&fit=crop&w=800&q=80', 'Disponible'),
(6, 2, 'Lotus Biscoff Crunch Roll', 'Rol esponjoso cubierto con generosa crema speculoos Lotus derretida y lluvia de galletas Biscoff crocantes.', 320.00, 'https://images.unsplash.com/photo-1541781774459-bb2af2f05b55?auto=format&fit=crop&w=800&q=80', 'Disponible'),
(7, 2, 'Nutella & Roasted Hazelnuts Roll', 'Cargado de auténtica crema de avellanas Nutella y trocitos de avellanas tostadas al momento.', 295.00, 'https://images.unsplash.com/photo-1589367920969-ab8e050bbb04?auto=format&fit=crop&w=800&q=80', 'Disponible'),
(8, 2, 'Red Berry Glazed Roll', 'Rol de canela cubierto con glaseado cítrico de frutos rojos silvestres macerados a fuego lento.', 280.00, 'https://images.unsplash.com/photo-1621303837174-89787a7d4729?auto=format&fit=crop&w=800&q=80', 'Agotado'),

-- Cookies
(9, 3, 'Triple Chocolate Chunk Cookie', 'Galleta estilo Nueva York de centro suave y derretido, repleta de chocolate amargo 70%, con leche y blanco.', 180.00, 'https://images.unsplash.com/photo-1499636136210-6f4ee915583e?auto=format&fit=crop&w=800&q=80', 'Disponible'),
(10, 3, 'Red Velvet Cream Cheese Stuffed', 'Vibrante masa suave de Red Velvet rellena de un centro de volcán de cheesecake de vainilla.', 220.00, 'https://images.unsplash.com/photo-1558961363-fa8fdf82db35?auto=format&fit=crop&w=800&q=80', 'Disponible'),
(11, 3, 'S\'mores Marshmallow Campfire', 'Galleta con trozos de galleta graham, chocolate con leche derretido y malvavisco tostado elástico.', 210.00, 'https://images.unsplash.com/photo-1590080875515-8a3a8dc5735e?auto=format&fit=crop&w=800&q=80', 'Disponible'),
(12, 3, 'Salted Caramel Brownie Cookie', 'Híbrido sedoso entre brownie húmedo y gotas de caramelo blando casero espolvoreado con cristales de sal.', 195.00, 'https://images.unsplash.com/photo-1618923850107-d1a234d7a73a?auto=format&fit=crop&w=800&q=80', 'Bajo Pedido'),

-- Flan
(13, 4, 'Flan Tradicional Casero', 'El auténtico flan de la abuela, con textura aterciopelada sin burbujas, bañado en caramelo ámbar dorado.', 650.00, 'https://images.unsplash.com/photo-1541781774459-bb2af2f05b55?auto=format&fit=crop&w=800&q=80', 'Disponible'),
(14, 4, 'Flan de Queso Crema Aterciopelado', 'La cremosidad suntuosa de una tarta de queso fusionada con la dulzura seductora del caramelo líquido.', 780.00, 'https://images.unsplash.com/photo-1528975604071-b4dc52a2d18c?auto=format&fit=crop&w=800&q=80', 'Disponible'),
(15, 4, 'Flan de Coco Isleño', 'Preparado con leche de coco recién extraída y lluvia fina de coco tostado caramelizado en la base.', 720.00, 'https://images.unsplash.com/photo-1579954115545-a95591f28bfc?auto=format&fit=crop&w=800&q=80', 'Disponible'),
(16, 4, 'Chocoflan Pastel Imposible', 'Doble placer en un solo bocado: base húmeda de bizcocho de chocolate negro coronado por flan suave de caramelo.', 850.00, 'https://images.unsplash.com/photo-1606313564200-e75d5e30476c?auto=format&fit=crop&w=800&q=80', 'Bajo Pedido');

-- Clientes de prueba
INSERT INTO CLIENTE (id_cliente, nombre_completo, telefono, correo) VALUES
(1, 'Camila Sánchez', '(809) 555-1024', 'camila.sanchez@gmail.com'),
(2, 'Alejandro Peña', '(829) 443-8890', 'alejandro.pena@outlook.com'),
(3, 'Gabriela Ortiz', '(849) 332-1155', 'gaby.ortiz@hotmail.com'),
(4, 'Marcos De la Cruz', '(809) 782-9912', 'marcos.cruz@gmail.com');

-- Pedidos demostrativos iniciales
INSERT INTO PEDIDO (id_pedido, id_cliente, numero_orden, fecha, subtotal, costo_envio, total, estado) VALUES
(1, 1, 'SNS-841920', NOW() - INTERVAL 1 DAY, 480.00, 0.00, 566.40, 'Entregado'),
(2, 2, 'SNS-952314', NOW() - INTERVAL 4 HOUR, 540.00, 0.00, 637.20, 'Listo para Retiro'),
(3, 3, 'SNS-310948', NOW() - INTERVAL 2 HOUR, 1100.00, 175.00, 1473.00, 'En Camino');

-- Detalles de los pedidos
INSERT INTO DETALLE_PEDIDO (id_detalle, id_pedido, id_producto, cantidad, precio_unitario, subtotal) VALUES
(1, 1, 5, 2, 240.00, 480.00), -- 2x Classic Cinnamon Roll
(2, 2, 9, 3, 180.00, 540.00), -- 3x Triple Chocolate Cookie
(3, 3, 2, 1, 1100.00, 1100.00); -- 1x Strawberry Cheesecake

-- Registros de pago
INSERT INTO PAGO (id_pago, id_pedido, titular, ultimos_4, monto, estado) VALUES
(1, 1, 'CAMILA SANCHEZ', '4120', 566.40, 'Aprobado'),
(2, 2, 'ALEJANDRO PENA', '5512', 637.20, 'Aprobado'),
(3, 3, 'GABRIELA ORTIZ', '3782', 1473.00, 'Aprobado');

-- Registros logísticos de entrega (Pick up vs Shipping)
INSERT INTO ENTREGA (id_entrega, id_pedido, modalidad, direccion, fecha_hora_retiro, entregado) VALUES
(1, 1, 'Pick up', 'Local Piantini (Av. Abraham Lincoln #452)', NOW() - INTERVAL 1 DAY + INTERVAL 2 HOUR, TRUE),
(2, 2, 'Pick up', 'Local Piantini (Av. Abraham Lincoln #452)', NOW() + INTERVAL 1 HOUR, FALSE),
(3, 3, 'Shipping', 'Calle Federico Geraldino #12, Torre Altagracia, Piantini', NULL, FALSE);

-- Opiniones y reseñas (RF-6.5)
INSERT INTO OPINION (id_opinion, id_cliente, id_producto, calificacion, comentario, fecha) VALUES
(1, 1, 5, 5, '¡Los mejores roles de canela de Santo Domingo sin duda! La masa es súper suavecita y el glaseado tiene el nivel de dulce perfecto.', CURDATE() - INTERVAL 1 DAY),
(2, 2, 9, 5, 'Pedí para retirar en tienda por la tarde. El servicio fue rapidísimo, en menos de 2 minutos ya tenía mi cajita lista. La galleta con centro derretido es de otro mundo.', CURDATE() - INTERVAL 2 DAY),
(3, 3, 2, 5, 'Lo compramos para el cumpleaños de mi hermana y todos los invitados quedaron fascinados. Muy fresca la mermelada y el cheesecake super sedoso.', CURDATE() - INTERVAL 4 DAY),
(4, 4, 13, 5, 'Tiene exactamente el sabor del flan casero de mi abuela. Cero huequitos de aire, firme pero se deshace en la boca. Recomendadísimo.', CURDATE() - INTERVAL 7 DAY);


-- =============================================================================
-- CONSULTAS Y VISTAS DE NEGOCIO ÚTILES (Stakeholders 2, 3 y 4)
-- =============================================================================

-- Vista 1: Comanda de preparación para el Personal de Cocina (Stakeholder 3)
CREATE OR REPLACE VIEW v_comandas_cocina AS
SELECT 
    p.numero_orden,
    p.fecha,
    p.estado,
    pr.nombre AS postre,
    c.nombre AS categoria,
    dp.cantidad,
    e.modalidad AS tipo_entrega,
    e.fecha_hora_retiro
FROM PEDIDO p
JOIN DETALLE_PEDIDO dp ON p.id_pedido = dp.id_pedido
JOIN PRODUCTO pr ON dp.id_producto = pr.id_producto
JOIN CATEGORIA c ON pr.id_categoria = c.id_categoria
JOIN ENTREGA e ON p.id_pedido = e.id_pedido
WHERE p.estado IN ('Pendiente', 'En Preparacion', 'Listo para Retiro')
ORDER BY p.fecha ASC;

-- Vista 2: Despacho rápido en Mostrador / Pick up (Stakeholder 4 - Criterio < 2 min)
CREATE OR REPLACE VIEW v_despacho_mostrador AS
SELECT 
    p.numero_orden,
    cl.nombre_completo AS cliente,
    cl.telefono,
    p.total AS monto_total,
    pa.ultimos_4 AS tarjeta_last4,
    e.modalidad,
    e.fecha_hora_retiro,
    p.estado,
    e.entregado
FROM PEDIDO p
JOIN CLIENTE cl ON p.id_cliente = cl.id_cliente
JOIN PAGO pa ON p.id_pedido = pa.id_pedido
JOIN ENTREGA e ON p.id_pedido = e.id_pedido
WHERE e.modalidad = 'Pick up';

-- Vista 3: Resumen de Ventas para Administración (Stakeholder 2)
CREATE OR REPLACE VIEW v_reporte_ventas AS
SELECT 
    p.numero_orden,
    cl.nombre_completo AS cliente,
    p.fecha,
    p.subtotal,
    (p.subtotal * 0.18) AS itbis_18,
    p.costo_envio,
    p.total,
    e.modalidad,
    pa.estado AS estado_pago
FROM PEDIDO p
JOIN CLIENTE cl ON p.id_cliente = cl.id_cliente
JOIN PAGO pa ON p.id_pedido = pa.id_pedido
JOIN ENTREGA e ON p.id_pedido = e.id_pedido
ORDER BY p.fecha DESC;
