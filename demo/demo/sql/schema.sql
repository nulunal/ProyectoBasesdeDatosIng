-- ==========================================
-- 1. CREAR Y SELECCIONAR LA BASE DE DATOS
-- ==========================================
CREATE DATABASE IF NOT EXISTS `subastas_db`;
USE `subastas_db`;

-- ==========================================
-- 2. CREACIÓN DE TABLAS
-- ==========================================
CREATE TABLE IF NOT EXISTS `USUARIOS` (
	`id` INTEGER UNSIGNED NOT NULL AUTO_INCREMENT,
	`Nombres` VARCHAR(255) NOT NULL,
	`Sexo` VARCHAR(1) NOT NULL,
	`Apellidos` VARCHAR(255) NOT NULL,
	`Correo` VARCHAR(255) NOT NULL,
	`Password` VARCHAR(255) NOT NULL,
	`Rol` VARCHAR(20) NOT NULL DEFAULT 'USER',
	`Fecha_registro` DATE NOT NULL,
	`Fecha_ultimo_login` DATE NOT NULL,
	PRIMARY KEY(`id`),
	UNIQUE KEY `uk_usuarios_correo` (`Correo`)
);

CREATE TABLE IF NOT EXISTS `WALLETS` (
	`id` INTEGER UNSIGNED NOT NULL AUTO_INCREMENT,
	`id_usuario` INTEGER UNSIGNED NOT NULL,
	`Divisa` VARCHAR(255) NOT NULL,
	`Saldo` FLOAT NOT NULL,
	PRIMARY KEY(`id`)
);

CREATE TABLE IF NOT EXISTS `TRANSACCIONES` (
	`id` INTEGER UNSIGNED NOT NULL AUTO_INCREMENT,
	`id_Wallets` INTEGER UNSIGNED NOT NULL,
	`Tipo` VARCHAR(20) NOT NULL,
	`Fecha` DATE NOT NULL,
	PRIMARY KEY(`id`)
);

CREATE TABLE IF NOT EXISTS `OBJETOS` (
	`id` INTEGER UNSIGNED NOT NULL AUTO_INCREMENT,
	`id_usuario` INTEGER UNSIGNED NOT NULL,
	`Titulo` VARCHAR(50) NOT NULL,
	`Descripcion` VARCHAR(255) NOT NULL,
	PRIMARY KEY(`id`)
);

CREATE TABLE IF NOT EXISTS `IMAGENES_OBJETO` (
	`id` INTEGER UNSIGNED NOT NULL AUTO_INCREMENT,
	`id_objeto` INTEGER UNSIGNED NOT NULL,
	`URL` VARCHAR(2048) NOT NULL,
	PRIMARY KEY(`id`)
);

CREATE TABLE IF NOT EXISTS `CATEGORIA_OBJETO` (
	`id` INTEGER UNSIGNED NOT NULL AUTO_INCREMENT,
	`Nombre` VARCHAR(64) NOT NULL,
	`Descripcion` VARCHAR(255) NOT NULL,
	PRIMARY KEY(`id`)
);

CREATE TABLE IF NOT EXISTS `SUBASTA` (
	`id` INTEGER UNSIGNED NOT NULL AUTO_INCREMENT,
	`id_objeto` INTEGER UNSIGNED NOT NULL,
	`Precio_Inicial` FLOAT NOT NULL,
	`Precio_Actual` FLOAT NOT NULL,
	`Estado` VARCHAR(255) NOT NULL,
	`Fecha_inicio` DATE NOT NULL,
	`Fecha_fin` DATETIME NOT NULL,
	PRIMARY KEY(`id`)
);

CREATE TABLE IF NOT EXISTS `ORDENES` (
	`id` INTEGER UNSIGNED NOT NULL AUTO_INCREMENT,
	`id_subasta` INTEGER UNSIGNED NOT NULL,
	`Precio` FLOAT NOT NULL,
	`fecha` DATETIME NOT NULL,
	PRIMARY KEY(`id`)
);

CREATE TABLE IF NOT EXISTS `VENTAS` (
	`id` INTEGER UNSIGNED NOT NULL AUTO_INCREMENT,
	`id_orden` INTEGER UNSIGNED NOT NULL,
	`Estado_transaccion` VARCHAR(64) NOT NULL,
	`fecha_entrega` DATE,
	PRIMARY KEY(`id`)
);

CREATE TABLE IF NOT EXISTS `categorias` (
	`id_objeto` INTEGER UNSIGNED NOT NULL,
	`id_categoria` INTEGER UNSIGNED NOT NULL,
	PRIMARY KEY(`id_objeto`, `id_categoria`)
);

CREATE TABLE IF NOT EXISTS `SEGUIMIENTO_PUJAS` (
	`id_usuario` INTEGER UNSIGNED NOT NULL,
	`id_Ordenes` INTEGER UNSIGNED NOT NULL,
	PRIMARY KEY(`id_usuario`, `id_Ordenes`)
);

-- ==========================================
-- 3. LLAVES FORÁNEAS
-- ==========================================
ALTER TABLE `WALLETS`
ADD FOREIGN KEY(`id_usuario`) REFERENCES `USUARIOS`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;

ALTER TABLE `TRANSACCIONES`
ADD FOREIGN KEY(`id_Wallets`) REFERENCES `WALLETS`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;

ALTER TABLE `OBJETOS`
ADD FOREIGN KEY(`id_usuario`) REFERENCES `USUARIOS`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;

ALTER TABLE `IMAGENES_OBJETO`
ADD FOREIGN KEY(`id_objeto`) REFERENCES `OBJETOS`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;

ALTER TABLE `categorias`
ADD FOREIGN KEY(`id_objeto`) REFERENCES `OBJETOS`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;

ALTER TABLE `categorias`
ADD FOREIGN KEY(`id_categoria`) REFERENCES `CATEGORIA_OBJETO`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;

ALTER TABLE `SUBASTA`
ADD FOREIGN KEY(`id_objeto`) REFERENCES `OBJETOS`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;

ALTER TABLE `ORDENES`
ADD FOREIGN KEY(`id_subasta`) REFERENCES `SUBASTA`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;

ALTER TABLE `SEGUIMIENTO_PUJAS`
ADD FOREIGN KEY(`id_usuario`) REFERENCES `USUARIOS`(`id`)
ON UPDATE NO ACTION ON DELETE CASCADE;

ALTER TABLE `SEGUIMIENTO_PUJAS`
ADD FOREIGN KEY(`id_Ordenes`) REFERENCES `ORDENES`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;

ALTER TABLE `VENTAS`
ADD FOREIGN KEY(`id_orden`) REFERENCES `ORDENES`(`id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;

-- ==========================================
-- 4. DATOS DE PRUEBA (INSERT)
-- ==========================================
INSERT INTO `USUARIOS` (`Nombres`, `Sexo`, `Apellidos`, `Correo`, `Password`, `Rol`, `Fecha_registro`, `Fecha_ultimo_login`) VALUES
('Tomas', 'M', 'Gomez', 'tomas@mail.com', '$2a$10$7EqJtq98hPqEX7fNZaFWoOhi5L8l9sQ4n2k8q8Z8X7X7X7X7X7X7e', 'ADMIN', '2026-11-01', '2026-12-07'),
('Laura', 'F', 'Martinez', 'laura@mail.com', '$2a$10$7EqJtq98hPqEX7fNZaFWoOhi5L8l9sQ4n2k8q8Z8X7X7X7X7X7X7e', 'USER', '2026-11-10', '2026-12-07'),
('Carlos', 'M', 'Ruiz', 'carlos@mail.com', '$2a$10$7EqJtq98hPqEX7fNZaFWoOhi5L8l9sQ4n2k8q8Z8X7X7X7X7X7X7e', 'USER', '2026-11-15', '2026-12-06');

INSERT INTO `WALLETS` (`id_usuario`, `Divisa`, `Saldo`) VALUES
(1, 'USD', 500.00),
(1, 'EUR', 250.00),
(2, 'USD', 1200.00),
(3, 'USD', 850.00);

INSERT INTO `TRANSACCIONES` (`id_Wallets`, `Tipo`, `Fecha`) VALUES
(1, 'DEPOSITO', '2026-12-01'),
(3, 'DEPOSITO', '2026-12-02'),
(4, 'RETIRO', '2026-12-05');

INSERT INTO `CATEGORIA_OBJETO` (`Nombre`, `Descripcion`) VALUES
('Antiguedades', 'Articulos clasicos y de coleccion'),
('Tecnologia', 'Dispositivos electronicos y accesorios');

INSERT INTO `OBJETOS` (`id_usuario`, `Titulo`, `Descripcion`) VALUES
(1, 'Reloj de bolsillo', 'Reloj antiguo de bronce en buen estado'),
(2, 'Camara analogica', 'Camara vintage funcional con lente 50mm');

INSERT INTO `categorias` (`id_objeto`, `id_categoria`) VALUES
(1, 1),
(2, 1),
(2, 2);

INSERT INTO `IMAGENES_OBJETO` (`id_objeto`, `URL`) VALUES
(1, 'https://ejemplo.com/img/reloj1.jpg'),
(2, 'https://ejemplo.com/img/camara1.jpg');

INSERT INTO `SUBASTA` (`id_objeto`, `Precio_Inicial`, `Precio_Actual`, `Estado`, `Fecha_inicio`, `Fecha_fin`) VALUES
(1, 100.00, 150.00, 'ACTIVA', '2026-12-05', '2026-12-15 23:59:59'),
(2, 200.00, 250.00, 'FINALIZADA', '2026-12-01', '2026-12-06 20:00:00');

INSERT INTO `ORDENES` (`id_subasta`, `Precio`, `fecha`) VALUES
(1, 120.00, '2026-12-06 10:30:00'),
(1, 150.00, '2026-12-07 14:00:00'),
(2, 250.00, '2026-12-06 19:45:00');

INSERT INTO `SEGUIMIENTO_PUJAS` (`id_usuario`, `id_Ordenes`) VALUES
(2, 1),
(3, 2),
(1, 3);

INSERT INTO `VENTAS` (`id_orden`, `Estado_transaccion`, `fecha_entrega`) VALUES
(3, 'COMPLETADA', '2026-12-07');

-- ==========================================
-- 5. VIEW (RESUMEN DE WALLETS POR USUARIO)
-- ==========================================
CREATE OR REPLACE VIEW `vista_resumen_wallets_usuario` AS
SELECT 
    u.id AS id_usuario,
    u.Nombres,
    u.Apellidos,
    COUNT(w.id) AS numero_wallets,
    COALESCE(SUM(w.Saldo), 0) AS dinero_total
FROM `USUARIOS` u
LEFT JOIN `WALLETS` w ON u.id = w.id_usuario
GROUP BY u.id, u.Nombres, u.Apellidos;

-- ==========================================
-- 6. SELECT DE LA VIEW Y TODAS LAS TABLAS
-- ==========================================
SELECT * FROM `vista_resumen_wallets_usuario`;

SELECT * FROM `USUARIOS`;
SELECT * FROM `WALLETS`;
SELECT * FROM `TRANSACCIONES`;
SELECT * FROM `OBJETOS`;
SELECT * FROM `IMAGENES_OBJETO`;
SELECT * FROM `CATEGORIA_OBJETO`;
SELECT * FROM `SUBASTA`;
SELECT * FROM `ORDENES`;
SELECT * FROM `VENTAS`;
SELECT * FROM `categorias`;
SELECT * FROM `SEGUIMIENTO_PUJAS`;