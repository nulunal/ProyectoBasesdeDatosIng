-- ============================================================================
-- BASE DE DATOS COMPLETA: subastas_db (v2)
-- Script unificado con esquema, llaves foráneas, índices, vistas, funciones,
-- procedimientos almacenados, triggers, roles/usuarios y datos de prueba.
-- ============================================================================

-- ============================================================================
-- 1. CREAR Y SELECCIONAR LA BASE DE DATOS
-- ============================================================================
CREATE DATABASE IF NOT EXISTS `subastas_db`;
USE `subastas_db`;

-- ============================================================================
-- 2. CREACIÓN DE TABLAS
-- ============================================================================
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

-- ============================================================================
-- 3. LLAVES FORÁNEAS
-- ============================================================================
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

-- ============================================================================
-- 4. ÍNDICES
-- ============================================================================
-- 1. Índice en la columna Estado de SUBASTA
CREATE INDEX `idx_subasta_estado` ON `SUBASTA`(`Estado`);

-- 2. Índice en la columna Correo de USUARIOS
CREATE INDEX `idx_usuario_correo` ON `USUARIOS`(`Correo`);

-- 3. Índice compuesto en ORDENES (id_subasta, fecha)
CREATE INDEX `idx_ordenes_subasta_fecha` ON `ORDENES`(`id_subasta`, `fecha`);

-- ============================================================================
-- 5. VISTAS (VIEWS)
-- ============================================================================
-- Vista resumen de wallets por usuario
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

-- Vista información wallet comprador actual
CREATE OR REPLACE VIEW `vista_wallet_propia` AS
SELECT 
    w.id,
    w.Divisa,
    w.Saldo,
    u.Nombres,
    u.Apellidos
FROM `WALLETS` w
JOIN `USUARIOS` u ON w.id_usuario = u.id
WHERE u.Correo = SUBSTRING_INDEX(CURRENT_USER(), '@', 1);

-- Vista general perfiles públicos
CREATE OR REPLACE VIEW `vista_perfiles_publicos` AS
SELECT 
    id,
    Nombres,
    Apellidos,
    Fecha_ultimo_login
FROM `USUARIOS`;

-- Vista catálogo de subastas
CREATE OR REPLACE VIEW `vista_catalogo_subastas` AS
SELECT 
    s.id AS id_subasta,
    o.Titulo AS nombre_objeto,
    o.Descripcion AS descripcion_objeto,
    c.Nombre AS categoria,
    s.Precio_Actual,
    s.Estado AS estado_subasta,
    s.Fecha_fin,
    i.URL AS imagen_url
FROM `SUBASTA` s
JOIN `OBJETOS` o ON s.id_objeto = o.id
LEFT JOIN `categorias` cat ON o.id = cat.id_objeto
LEFT JOIN `CATEGORIA_OBJETO` c ON cat.id_categoria = c.id
LEFT JOIN `IMAGENES_OBJETO` i ON o.id = i.id_objeto;

-- ============================================================================
-- 6. FUNCIONES ALMACENADAS
-- ============================================================================
DELIMITER //

-- Función 1: fn_siguiente_puja_minima
DROP FUNCTION IF EXISTS `fn_siguiente_puja_minima` //
CREATE FUNCTION `fn_siguiente_puja_minima`(
    p_id_subasta INT UNSIGNED
)
RETURNS FLOAT
READS SQL DATA
BEGIN
    DECLARE v_precio_actual FLOAT;
    DECLARE v_estado VARCHAR(255);
    DECLARE v_incremento FLOAT;

    SELECT `Precio_Actual`, `Estado`
    INTO v_precio_actual, v_estado
    FROM `SUBASTA`
    WHERE `id` = p_id_subasta;

    IF v_estado IS NULL OR v_estado <> 'ACTIVA' THEN
        RETURN NULL;
    END IF;

    SET v_incremento = GREATEST(ROUND(v_precio_actual * 0.05, 2), 5.00);

    RETURN ROUND(v_precio_actual + v_incremento, 2);
END //

-- Función 2: fn_obtener_lider_subasta
DROP FUNCTION IF EXISTS `fn_obtener_lider_subasta` //
CREATE FUNCTION `fn_obtener_lider_subasta`(
    p_id_subasta INT UNSIGNED
)
RETURNS VARCHAR(511)
READS SQL DATA
BEGIN
    DECLARE v_lider VARCHAR(511);

    SELECT CONCAT(U.Nombres, ' ', U.Apellidos)
    INTO v_lider
    FROM `ORDENES` O
    INNER JOIN `SEGUIMIENTO_PUJAS` SP ON O.id = SP.id_Ordenes
    INNER JOIN `USUARIOS` U ON SP.id_usuario = U.id
    WHERE O.id_subasta = p_id_subasta
    ORDER BY O.Precio DESC, O.fecha ASC
    LIMIT 1;

    RETURN COALESCE(v_lider, 'Sin pujas');
END //

-- Función 3: fn_ingresos_netos_vendedor
DROP FUNCTION IF EXISTS `fn_ingresos_netos_vendedor` //
CREATE FUNCTION `fn_ingresos_netos_vendedor`(
    p_id_usuario INT UNSIGNED
)
RETURNS FLOAT
READS SQL DATA
BEGIN
    DECLARE v_total_bruto FLOAT;
    DECLARE v_comision_plataforma FLOAT DEFAULT 0.10;

    SELECT COALESCE(SUM(ORD.Precio), 0)
    INTO v_total_bruto
    FROM `OBJETOS` OBJ
    INNER JOIN `SUBASTA` SUB ON OBJ.id = SUB.id_objeto
    INNER JOIN `ORDENES` ORD ON SUB.id = ORD.id_subasta
    INNER JOIN `VENTAS` VEN ON ORD.id = VEN.id_orden
    WHERE OBJ.id_usuario = p_id_usuario
      AND VEN.Estado_transaccion = 'COMPLETADA';

    RETURN ROUND(v_total_bruto * (1 - v_comision_plataforma), 2);
END //

-- Función 4: fn_verificar_saldo_suficiente
DROP FUNCTION IF EXISTS `fn_verificar_saldo_suficiente` //
CREATE FUNCTION `fn_verificar_saldo_suficiente`(
    p_id_usuario INT UNSIGNED,
    p_monto FLOAT
)
RETURNS BOOLEAN
READS SQL DATA
BEGIN
    DECLARE v_total FLOAT;

    SELECT COALESCE(SUM(`Saldo`), 0)
    INTO v_total
    FROM `WALLETS`
    WHERE `id_usuario` = p_id_usuario;

    RETURN v_total >= p_monto;
END //

-- Función 5: fn_saldo_total_usuario
DROP FUNCTION IF EXISTS `fn_saldo_total_usuario` //
CREATE FUNCTION `fn_saldo_total_usuario`(
    p_id_usuario INT UNSIGNED
)
RETURNS FLOAT
READS SQL DATA
BEGIN
    DECLARE v_saldo_total FLOAT;

    SELECT COALESCE(SUM(`Saldo`), 0)
    INTO v_saldo_total
    FROM `WALLETS`
    WHERE `id_usuario` = p_id_usuario;

    RETURN ROUND(v_saldo_total, 2);
END //

DELIMITER ;

-- ============================================================================
-- 7. PROCEDIMIENTOS ALMACENADOS
-- ============================================================================
DELIMITER //

-- Procedimiento 1: sp_realizar_puja
DROP PROCEDURE IF EXISTS `sp_realizar_puja` //
CREATE PROCEDURE `sp_realizar_puja`(
    IN p_id_usuario INT UNSIGNED,
    IN p_id_subasta INT UNSIGNED,
    IN p_monto FLOAT,
    IN p_divisa VARCHAR(255)
)
BEGIN
    DECLARE v_estado VARCHAR(255);
    DECLARE v_precio_actual FLOAT;
    DECLARE v_fecha_fin DATETIME;
    DECLARE v_id_objeto INT UNSIGNED;
    DECLARE v_dueno_objeto INT UNSIGNED;
    DECLARE v_saldo_wallet FLOAT;
    DECLARE v_id_orden INT UNSIGNED;
    DECLARE v_divisa VARCHAR(255);
    DECLARE v_msg_saldo VARCHAR(255);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT `id_objeto`, `Precio_Actual`, `Estado`, `Fecha_fin`
    INTO v_id_objeto, v_precio_actual, v_estado, v_fecha_fin
    FROM `SUBASTA`
    WHERE `id` = p_id_subasta
    FOR UPDATE;

    IF v_estado IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La subasta especificada no existe.';
    END IF;

    IF v_estado <> 'ACTIVA' OR v_fecha_fin <= NOW() THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La subasta ya no se encuentra activa.';
    END IF;

    SELECT `id_usuario` INTO v_dueno_objeto
    FROM `OBJETOS`
    WHERE `id` = v_id_objeto;

    IF v_dueno_objeto = p_id_usuario THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El propietario del articulo no puede pujar en su propia subasta.';
    END IF;

    IF p_monto <= v_precio_actual THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El monto de la puja debe ser mayor al precio actual.';
    END IF;

    SET v_divisa = COALESCE(NULLIF(UPPER(TRIM(p_divisa)), ''), 'COP');

    SELECT `Saldo` INTO v_saldo_wallet
    FROM `WALLETS`
    WHERE `id_usuario` = p_id_usuario AND `Divisa` = v_divisa
    LIMIT 1;

    IF v_saldo_wallet IS NULL OR v_saldo_wallet < p_monto THEN
        SET v_msg_saldo = CONCAT('Saldo insuficiente en wallet ', v_divisa, ' para respaldar la puja.');
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg_saldo;
    END IF;

    INSERT INTO `ORDENES` (`id_subasta`, `Precio`, `fecha`)
    VALUES (p_id_subasta, p_monto, NOW());

    SET v_id_orden = LAST_INSERT_ID();

    INSERT INTO `SEGUIMIENTO_PUJAS` (`id_usuario`, `id_Ordenes`)
    VALUES (p_id_usuario, v_id_orden);

    UPDATE `SUBASTA`
    SET `Precio_Actual` = p_monto
    WHERE `id` = p_id_subasta;

    COMMIT;
END //

-- Procedimiento 2: sp_cerrar_y_liquidar_subasta
DROP PROCEDURE IF EXISTS `sp_cerrar_y_liquidar_subasta` //
CREATE PROCEDURE `sp_cerrar_y_liquidar_subasta`(
    IN p_id_subasta INT UNSIGNED,
    IN p_divisa VARCHAR(255)
)
BEGIN
    DECLARE v_estado VARCHAR(255);
    DECLARE v_id_objeto INT UNSIGNED;
    DECLARE v_id_vendedor INT UNSIGNED;
    DECLARE v_id_orden_ganadora INT UNSIGNED;
    DECLARE v_monto_final FLOAT;
    DECLARE v_id_comprador INT UNSIGNED;
    DECLARE v_wallet_comprador INT UNSIGNED;
    DECLARE v_saldo_comprador FLOAT;
    DECLARE v_wallet_vendedor INT UNSIGNED;
    DECLARE v_divisa VARCHAR(255);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT `id_objeto`, `Estado`
    INTO v_id_objeto, v_estado
    FROM `SUBASTA`
    WHERE `id` = p_id_subasta
    FOR UPDATE;

    IF v_estado IS NULL OR v_estado <> 'ACTIVA' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La subasta no existe o ya fue finalizada.';
    END IF;

    SELECT `id`, `Precio`
    INTO v_id_orden_ganadora, v_monto_final
    FROM `ORDENES`
    WHERE `id_subasta` = p_id_subasta
    ORDER BY `Precio` DESC, `fecha` ASC
    LIMIT 1;

    IF v_id_orden_ganadora IS NULL THEN
        UPDATE `SUBASTA` SET `Estado` = 'FINALIZADA' WHERE `id` = p_id_subasta;
        COMMIT;
    ELSE
        SELECT `id_usuario` INTO v_id_comprador
        FROM `SEGUIMIENTO_PUJAS`
        WHERE `id_Ordenes` = v_id_orden_ganadora
        LIMIT 1;

        SELECT `id_usuario` INTO v_id_vendedor
        FROM `OBJETOS`
        WHERE `id` = v_id_objeto;

        SET v_divisa = COALESCE(NULLIF(UPPER(TRIM(p_divisa)), ''), 'COP');

        SELECT `id`, `Saldo` INTO v_wallet_comprador, v_saldo_comprador
        FROM `WALLETS`
        WHERE `id_usuario` = v_id_comprador AND `Divisa` = v_divisa
        FOR UPDATE;

        IF v_wallet_comprador IS NULL OR v_saldo_comprador < v_monto_final THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El comprador ganador no tiene saldo suficiente para liquidar.';
        END IF;

        SELECT `id` INTO v_wallet_vendedor
        FROM `WALLETS`
        WHERE `id_usuario` = v_id_vendedor AND `Divisa` = v_divisa
        FOR UPDATE;

        IF v_wallet_vendedor IS NULL THEN
            INSERT INTO `WALLETS` (`id_usuario`, `Divisa`, `Saldo`)
            VALUES (v_id_vendedor, v_divisa, 0.00);
            SET v_wallet_vendedor = LAST_INSERT_ID();
        END IF;

        UPDATE `WALLETS` SET `Saldo` = `Saldo` - v_monto_final WHERE `id` = v_wallet_comprador;
        UPDATE `WALLETS` SET `Saldo` = `Saldo` + v_monto_final WHERE `id` = v_wallet_vendedor;

        INSERT INTO `TRANSACCIONES` (`id_Wallets`, `Tipo`, `Fecha`)
        VALUES (v_wallet_comprador, 'COMPRA', CURDATE());

        INSERT INTO `TRANSACCIONES` (`id_Wallets`, `Tipo`, `Fecha`)
        VALUES (v_wallet_vendedor, 'DEPOSITO', CURDATE());

        UPDATE `SUBASTA` SET `Estado` = 'FINALIZADA' WHERE `id` = p_id_subasta;

        INSERT INTO `VENTAS` (`id_orden`, `Estado_transaccion`, `fecha_entrega`)
        VALUES (v_id_orden_ganadora, 'PAGADA', NULL);

        COMMIT;
    END IF;
END //

-- Procedimiento 3: sp_recargar_wallet
DROP PROCEDURE IF EXISTS `sp_recargar_wallet` //
CREATE PROCEDURE `sp_recargar_wallet`(
    IN p_id_usuario INT UNSIGNED,
    IN p_divisa VARCHAR(255),
    IN p_monto FLOAT
)
BEGIN
    DECLARE v_id_wallet INT UNSIGNED;
    DECLARE v_usuario_existe INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    IF p_monto <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El monto a depositar debe ser mayor a cero.';
    END IF;

    SELECT COUNT(*) INTO v_usuario_existe
    FROM `USUARIOS`
    WHERE `id` = p_id_usuario;

    IF v_usuario_existe = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El usuario no existe.';
    END IF;

    SELECT `id` INTO v_id_wallet
    FROM `WALLETS`
    WHERE `id_usuario` = p_id_usuario AND `Divisa` = UPPER(p_divisa)
    FOR UPDATE;

    IF v_id_wallet IS NULL THEN
        INSERT INTO `WALLETS` (`id_usuario`, `Divisa`, `Saldo`)
        VALUES (p_id_usuario, UPPER(p_divisa), p_monto);
        SET v_id_wallet = LAST_INSERT_ID();
    ELSE
        UPDATE `WALLETS`
        SET `Saldo` = `Saldo` + p_monto
        WHERE `id` = v_id_wallet;
    END IF;

    INSERT INTO `TRANSACCIONES` (`id_Wallets`, `Tipo`, `Fecha`)
    VALUES (v_id_wallet, 'DEPOSITO', CURDATE());

    COMMIT;
END //

-- Procedimiento 4: sp_publicar_articulo_subasta
DROP PROCEDURE IF EXISTS `sp_publicar_articulo_subasta` //
CREATE PROCEDURE `sp_publicar_articulo_subasta`(
    IN p_id_usuario INT UNSIGNED,
    IN p_titulo VARCHAR(50),
    IN p_descripcion VARCHAR(255),
    IN p_id_categoria INT UNSIGNED,
    IN p_url_imagen VARCHAR(2048),
    IN p_precio_inicial FLOAT,
    IN p_dias_duracion INT
)
BEGIN
    DECLARE v_id_objeto INT UNSIGNED;

    INSERT INTO `OBJETOS` (`id_usuario`, `Titulo`, `Descripcion`)
    VALUES (p_id_usuario, p_titulo, p_descripcion);

    SET v_id_objeto = LAST_INSERT_ID();

    INSERT INTO `categorias` (`id_objeto`, `id_categoria`)
    VALUES (v_id_objeto, p_id_categoria);

    INSERT INTO `IMAGENES_OBJETO` (`id_objeto`, `URL`)
    VALUES (v_id_objeto, p_url_imagen);

    INSERT INTO `SUBASTA` (`id_objeto`, `Precio_Inicial`, `Precio_Actual`, `Estado`, `Fecha_inicio`, `Fecha_fin`)
    VALUES (
        v_id_objeto,
        p_precio_inicial,
        p_precio_inicial,
        'ACTIVA',
        CURDATE(),
        DATE_ADD(NOW(), INTERVAL p_dias_duracion DAY)
    );
END //

-- Procedimiento 5: sp_actualizar_estado_entrega
DROP PROCEDURE IF EXISTS `sp_actualizar_estado_entrega` //
CREATE PROCEDURE `sp_actualizar_estado_entrega`(
    IN p_id_venta INT UNSIGNED,
    IN p_nuevo_estado VARCHAR(64)
)
BEGIN
    DECLARE v_estado_actual VARCHAR(64);

    SELECT `Estado_transaccion` INTO v_estado_actual
    FROM `VENTAS`
    WHERE `id` = p_id_venta;

    IF v_estado_actual IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El registro de venta no existe.';
    END IF;

    IF v_estado_actual = 'COMPLETADA' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La venta ya fue marcada como completada previamente.';
    END IF;

    UPDATE `VENTAS`
    SET `Estado_transaccion` = UPPER(p_nuevo_estado),
        `fecha_entrega` = CASE 
            WHEN UPPER(p_nuevo_estado) = 'COMPLETADA' THEN CURDATE() 
            ELSE `fecha_entrega` 
        END
    WHERE `id` = p_id_venta;
END //

-- Procedimiento 6: sp_registrar_comprador
DROP PROCEDURE IF EXISTS `sp_registrar_comprador` //
CREATE PROCEDURE `sp_registrar_comprador`(
    IN p_nombres VARCHAR(255),
    IN p_apellidos VARCHAR(255),
    IN p_correo VARCHAR(255),
    IN p_password VARCHAR(100),
    IN p_sexo VARCHAR(1)
)
SQL SECURITY DEFINER
BEGIN
    DECLARE v_id_usuario INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        DELETE FROM `USUARIOS` WHERE `Correo` = p_correo;
        RESIGNAL SET MESSAGE_TEXT = 'Error: El correo ya está registrado o hubo un fallo en el sistema.';
    END;

    START TRANSACTION;

    -- 1. Inserción de datos en tabla USUARIOS
    INSERT INTO `USUARIOS` (`Nombres`, `Apellidos`, `Correo`, `Password`, `Sexo`, `Fecha_registro`, `Fecha_ultimo_login`)
    VALUES (p_nombres, p_apellidos, p_correo, p_password, p_sexo, CURDATE(), CURDATE());
    
    SET v_id_usuario = LAST_INSERT_ID();

    -- 2. Crear el usuario en el sistema MySQL
    SET @sql_create = CONCAT("CREATE USER '", p_correo, "'@'localhost' IDENTIFIED BY '", p_password, "'");
    PREPARE stmt1 FROM @sql_create;
    EXECUTE stmt1;
    DEALLOCATE PREPARE stmt1;

    -- 3. Asignarle el rol de comprador
    SET @sql_grant = CONCAT("GRANT 'rol_comprador' TO '", p_correo, "'@'localhost'");
    PREPARE stmt2 FROM @sql_grant;
    EXECUTE stmt2;
    DEALLOCATE PREPARE stmt2;

    -- 4. Activar el rol por defecto
    SET @sql_default = CONCAT("SET DEFAULT ROLE 'rol_comprador' TO '", p_correo, "'@'localhost'");
    PREPARE stmt3 FROM @sql_default;
    EXECUTE stmt3;
    DEALLOCATE PREPARE stmt3;

    COMMIT;
    
    SELECT CONCAT('Usuario ', p_nombres, ' registrado exitosamente como Comprador.') AS Mensaje;
END //

DELIMITER ;

-- ============================================================================
-- 8. TRIGGERS
-- ============================================================================
DELIMITER //

-- Trigger 1: Crear wallet COP por defecto al registrar usuario
DROP TRIGGER IF EXISTS `trg_usuarios_crear_wallet_default` //
CREATE TRIGGER `trg_usuarios_crear_wallet_default`
AFTER INSERT ON `USUARIOS`
FOR EACH ROW
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM `WALLETS`
        WHERE `id_usuario` = NEW.`id` AND `Divisa` = 'COP'
    ) THEN
        INSERT INTO `WALLETS` (`id_usuario`, `Divisa`, `Saldo`)
        VALUES (NEW.`id`, 'COP', 0.00);
    END IF;
END //

-- Trigger 2: Impedir saldo negativo en WALLETS al actualizar
DROP TRIGGER IF EXISTS `trg_wallets_validar_saldo_no_negativo` //
CREATE TRIGGER `trg_wallets_validar_saldo_no_negativo`
BEFORE UPDATE ON `WALLETS`
FOR EACH ROW
BEGIN
    IF NEW.`Saldo` < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El saldo de la wallet no puede ser negativo.';
    END IF;
END //

-- Trigger 3: Validar precio inicial, fechas y valores por defecto en SUBASTA
DROP TRIGGER IF EXISTS `trg_subasta_validar_antes_de_insertar` //
CREATE TRIGGER `trg_subasta_validar_antes_de_insertar`
BEFORE INSERT ON `SUBASTA`
FOR EACH ROW
BEGIN
    IF NEW.`Precio_Inicial` <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El precio inicial de la subasta debe ser mayor a cero.';
    END IF;

    IF NEW.`Fecha_fin` <= NEW.`Fecha_inicio` THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'La fecha de fin de la subasta debe ser posterior a la fecha de inicio.';
    END IF;

    IF NEW.`Precio_Actual` IS NULL OR NEW.`Precio_Actual` < NEW.`Precio_Inicial` THEN
        SET NEW.`Precio_Actual` = NEW.`Precio_Inicial`;
    END IF;

    IF NEW.`Estado` IS NULL OR TRIM(NEW.`Estado`) = '' THEN
        SET NEW.`Estado` = 'ACTIVA';
    END IF;
END //

DELIMITER ;

-- ============================================================================
-- 9. ROLES, PERMISOS Y USUARIOS DE PRUEBA DEL SISTEMA
-- ============================================================================
DROP ROLE IF EXISTS 'rol_admin', 'rol_vendedor', 'rol_comprador';
CREATE ROLE 'rol_admin', 'rol_vendedor', 'rol_comprador';

-- 1. PERMISOS ADMINISTRADOR
GRANT ALL PRIVILEGES ON subastas_db.* TO 'rol_admin';

-- 2. PERMISOS VENDEDOR
GRANT USAGE ON subastas_db.* TO 'rol_vendedor';
GRANT SELECT ON subastas_db.USUARIOS TO 'rol_vendedor';
GRANT SELECT, INSERT, UPDATE ON subastas_db.OBJETOS TO 'rol_vendedor';
GRANT SELECT, INSERT, UPDATE ON subastas_db.IMAGENES_OBJETO TO 'rol_vendedor';
GRANT SELECT, INSERT, UPDATE ON subastas_db.SUBASTA TO 'rol_vendedor';
GRANT SELECT, INSERT ON subastas_db.CATEGORIA_OBJETO TO 'rol_vendedor';
GRANT SELECT, INSERT ON subastas_db.categorias TO 'rol_vendedor';
GRANT SELECT ON subastas_db.ORDENES TO 'rol_vendedor'; 
GRANT SELECT ON subastas_db.WALLETS TO 'rol_vendedor';
GRANT EXECUTE ON PROCEDURE subastas_db.sp_publicar_articulo_subasta TO 'rol_vendedor';
GRANT EXECUTE ON FUNCTION subastas_db.fn_ingresos_netos_vendedor TO 'rol_vendedor';
GRANT EXECUTE ON FUNCTION subastas_db.fn_saldo_total_usuario TO 'rol_vendedor';
GRANT EXECUTE ON PROCEDURE subastas_db.sp_cerrar_y_liquidar_subasta TO 'rol_vendedor';
GRANT EXECUTE ON PROCEDURE subastas_db.sp_actualizar_estado_entrega TO 'rol_vendedor';

-- 3. PERMISOS COMPRADOR (usuario común)
GRANT USAGE ON subastas_db.* TO 'rol_comprador';
GRANT SELECT ON subastas_db.OBJETOS TO 'rol_comprador';
GRANT SELECT ON subastas_db.SUBASTA TO 'rol_comprador';
GRANT SELECT ON subastas_db.ORDENES TO 'rol_comprador';
GRANT SELECT ON subastas_db.SEGUIMIENTO_PUJAS TO 'rol_comprador';
GRANT SELECT ON subastas_db.CATEGORIA_OBJETO TO 'rol_comprador';
GRANT SELECT ON subastas_db.categorias TO 'rol_comprador';

-- Permisos de comprador sobre las VISTAS
GRANT SELECT ON subastas_db.vista_wallet_propia TO 'rol_comprador';
GRANT SELECT ON subastas_db.vista_perfiles_publicos TO 'rol_comprador';
GRANT SELECT ON subastas_db.vista_catalogo_subastas TO 'rol_comprador';

-- Permisos de comprador: ejecución de procedimientos y funciones
GRANT EXECUTE ON PROCEDURE subastas_db.sp_realizar_puja TO 'rol_comprador';
GRANT EXECUTE ON PROCEDURE subastas_db.sp_recargar_wallet TO 'rol_comprador';
GRANT EXECUTE ON FUNCTION subastas_db.fn_verificar_saldo_suficiente TO 'rol_comprador';
GRANT EXECUTE ON FUNCTION subastas_db.fn_saldo_total_usuario TO 'rol_comprador';
GRANT EXECUTE ON FUNCTION subastas_db.fn_siguiente_puja_minima TO 'rol_comprador';
GRANT EXECUTE ON FUNCTION subastas_db.fn_obtener_lider_subasta TO 'rol_comprador';

-- CREACIÓN DE USUARIOS DE PRUEBA MYSQL
DROP USER IF EXISTS 'admin_subastas'@'localhost', 'vendedor_subastas'@'localhost', 'comprador_subastas'@'localhost';
CREATE USER 'admin_subastas'@'localhost' IDENTIFIED BY 'Admin123!';
CREATE USER 'vendedor_subastas'@'localhost' IDENTIFIED BY 'Vende123!';
CREATE USER 'comprador_subastas'@'localhost' IDENTIFIED BY 'Compra123!';

GRANT 'rol_admin' TO 'admin_subastas'@'localhost';
GRANT 'rol_vendedor' TO 'vendedor_subastas'@'localhost';
GRANT 'rol_comprador' TO 'comprador_subastas'@'localhost';

SET DEFAULT ROLE ALL TO 'admin_subastas'@'localhost', 'vendedor_subastas'@'localhost', 'comprador_subastas'@'localhost';

FLUSH PRIVILEGES;

-- ============================================================================
-- 10. DATOS INICIALES (ESQUEMA BASE)
-- ============================================================================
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

-- ============================================================================
-- 11. DATOS DE PRUEBA ADICIONALES (SUBASTAS Y CATÁLOGO EXTENDIDO)
-- ============================================================================
-- Categorías adicionales
INSERT INTO `CATEGORIA_OBJETO` (`Nombre`, `Descripcion`) VALUES
('Arte', 'Cuadros, esculturas y piezas decorativas'),
('Vehiculos', 'Motos, bicicletas y accesorios automotrices'),
('Joyeria', 'Relojes, anillos y accesorios de lujo'),
('Musica', 'Instrumentos musicales y audio clasico'),
('Deportes', 'Articulos deportivos y coleccionables'),
('Hogar', 'Muebles y decoracion vintage');

-- 12 Objetos de prueba (usando usuarios 1, 2 y 3)
INSERT INTO `OBJETOS` (`id_usuario`, `Titulo`, `Descripcion`) VALUES
(1, 'Guitarra Electrica Stratocaster 1998', 'Color sunburst, pastillas originales y estuche rigido'),
(2, 'Bicicleta de Ruta Carbono', 'Marco talla M, grupo Shimano 105, poco uso'),
(3, 'Cuadro Oleo Paisaje Andino', 'Pintura original firmada 80x60 cm con marco en madera'),
(1, 'Consola Retro SNES Completa', 'Incluye dos controles originales y 3 cartuchos clasicos'),
(2, 'Anillo Oro Blanco 18k Zafiro', 'Certificado de autenticidad, talla 7'),
(3, 'Tornamesa Audio-Technica Pro', 'Traccion directa, aguja nueva y tapa acrilica'),
(1, 'Lampara Art Deco Bronce', 'Pieza restaurada de 1940 con pantalla de vidrio'),
(2, 'Camiseta Seleccion Edicion Especial', 'Autografiada, enmarcada con proteccion UV'),
(3, 'Teclado Mecanico Custom Aluminio', 'Switches tactiles lubricados, keycaps PBT'),
(1, 'Scooter Electrico Urbano 500W', 'Bateria de largo alcance 45 km, cargador incluido'),
(2, 'Maquina de Escribir Olivetti', 'Modelo Lettera 32 funcional con maletin original'),
(3, 'Audifonos Studio Hi-Fi Abiertos', 'Impedancia 250 ohm, cable trenzado desmontable');

-- Relacionar objetos con categorías
INSERT INTO `categorias` (`id_objeto`, `id_categoria`)
SELECT o.`id`, c.`id`
FROM `OBJETOS` o
JOIN `CATEGORIA_OBJETO` c ON
    (o.`Titulo` = 'Guitarra Electrica Stratocaster 1998' AND c.`Nombre` IN ('Musica', 'Antiguedades')) OR
    (o.`Titulo` = 'Bicicleta de Ruta Carbono' AND c.`Nombre` IN ('Deportes', 'Vehiculos')) OR
    (o.`Titulo` = 'Cuadro Oleo Paisaje Andino' AND c.`Nombre` IN ('Arte', 'Hogar')) OR
    (o.`Titulo` = 'Consola Retro SNES Completa' AND c.`Nombre` IN ('Tecnologia', 'Antiguedades')) OR
    (o.`Titulo` = 'Anillo Oro Blanco 18k Zafiro' AND c.`Nombre` IN ('Joyeria')) OR
    (o.`Titulo` = 'Tornamesa Audio-Technica Pro' AND c.`Nombre` IN ('Musica', 'Tecnologia')) OR
    (o.`Titulo` = 'Lampara Art Deco Bronce' AND c.`Nombre` IN ('Hogar', 'Antiguedades')) OR
    (o.`Titulo` = 'Camiseta Seleccion Edicion Especial' AND c.`Nombre` IN ('Deportes')) OR
    (o.`Titulo` = 'Teclado Mecanico Custom Aluminio' AND c.`Nombre` IN ('Tecnologia')) OR
    (o.`Titulo` = 'Scooter Electrico Urbano 500W' AND c.`Nombre` IN ('Vehiculos', 'Tecnologia')) OR
    (o.`Titulo` = 'Maquina de Escribir Olivetti' AND c.`Nombre` IN ('Antiguedades', 'Hogar')) OR
    (o.`Titulo` = 'Audifonos Studio Hi-Fi Abiertos' AND c.`Nombre` IN ('Musica', 'Tecnologia'));

-- Imágenes de prueba (picsum con seed fijo)
INSERT INTO `IMAGENES_OBJETO` (`id_objeto`, `URL`)
SELECT o.`id`, CONCAT('https://picsum.photos/seed/obj', o.`id`, '/600/400')
FROM `OBJETOS` o
WHERE o.`id` >= 3;

-- 12 Subastas variadas (ACTIVA, EN_ESPERA, FINALIZADA, VENDIDO, CANCELADO)
INSERT INTO `SUBASTA` (`id_objeto`, `Precio_Inicial`, `Precio_Actual`, `Estado`, `Fecha_inicio`, `Fecha_fin`)
SELECT o.`id`, 450000, 520000, 'ACTIVA', CURDATE(), DATE_ADD(NOW(), INTERVAL 5 DAY)
FROM `OBJETOS` o WHERE o.`Titulo` = 'Guitarra Electrica Stratocaster 1998';

INSERT INTO `SUBASTA` (`id_objeto`, `Precio_Inicial`, `Precio_Actual`, `Estado`, `Fecha_inicio`, `Fecha_fin`)
SELECT o.`id`, 1200000, 1350000, 'ACTIVA', CURDATE(), DATE_ADD(NOW(), INTERVAL 3 DAY)
FROM `OBJETOS` o WHERE o.`Titulo` = 'Bicicleta de Ruta Carbono';

INSERT INTO `SUBASTA` (`id_objeto`, `Precio_Inicial`, `Precio_Actual`, `Estado`, `Fecha_inicio`, `Fecha_fin`)
SELECT o.`id`, 300000, 300000, 'ACTIVA', CURDATE(), DATE_ADD(NOW(), INTERVAL 7 DAY)
FROM `OBJETOS` o WHERE o.`Titulo` = 'Cuadro Oleo Paisaje Andino';

INSERT INTO `SUBASTA` (`id_objeto`, `Precio_Inicial`, `Precio_Actual`, `Estado`, `Fecha_inicio`, `Fecha_fin`)
SELECT o.`id`, 250000, 310000, 'ACTIVA', CURDATE(), DATE_ADD(NOW(), INTERVAL 2 DAY)
FROM `OBJETOS` o WHERE o.`Titulo` = 'Consola Retro SNES Completa';

INSERT INTO `SUBASTA` (`id_objeto`, `Precio_Inicial`, `Precio_Actual`, `Estado`, `Fecha_inicio`, `Fecha_fin`)
SELECT o.`id`, 950000, 1100000, 'ACTIVA', CURDATE(), DATE_ADD(NOW(), INTERVAL 6 DAY)
FROM `OBJETOS` o WHERE o.`Titulo` = 'Anillo Oro Blanco 18k Zafiro';

INSERT INTO `SUBASTA` (`id_objeto`, `Precio_Inicial`, `Precio_Actual`, `Estado`, `Fecha_inicio`, `Fecha_fin`)
SELECT o.`id`, 400000, 400000, 'EN_ESPERA', DATE_ADD(CURDATE(), INTERVAL 1 DAY), DATE_ADD(NOW(), INTERVAL 10 DAY)
FROM `OBJETOS` o WHERE o.`Titulo` = 'Tornamesa Audio-Technica Pro';

INSERT INTO `SUBASTA` (`id_objeto`, `Precio_Inicial`, `Precio_Actual`, `Estado`, `Fecha_inicio`, `Fecha_fin`)
SELECT o.`id`, 180000, 180000, 'EN_ESPERA', DATE_ADD(CURDATE(), INTERVAL 2 DAY), DATE_ADD(NOW(), INTERVAL 12 DAY)
FROM `OBJETOS` o WHERE o.`Titulo` = 'Lampara Art Deco Bronce';

INSERT INTO `SUBASTA` (`id_objeto`, `Precio_Inicial`, `Precio_Actual`, `Estado`, `Fecha_inicio`, `Fecha_fin`)
SELECT o.`id`, 350000, 620000, 'ACTIVA', CURDATE(), DATE_ADD(NOW(), INTERVAL 1 DAY)
FROM `OBJETOS` o WHERE o.`Titulo` = 'Camiseta Seleccion Edicion Especial';

INSERT INTO `SUBASTA` (`id_objeto`, `Precio_Inicial`, `Precio_Actual`, `Estado`, `Fecha_inicio`, `Fecha_fin`)
SELECT o.`id`, 220000, 290000, 'ACTIVA', CURDATE(), DATE_ADD(NOW(), INTERVAL 4 DAY)
FROM `OBJETOS` o WHERE o.`Titulo` = 'Teclado Mecanico Custom Aluminio';

INSERT INTO `SUBASTA` (`id_objeto`, `Precio_Inicial`, `Precio_Actual`, `Estado`, `Fecha_inicio`, `Fecha_fin`)
SELECT o.`id`, 800000, 940000, 'VENDIDO', DATE_SUB(CURDATE(), INTERVAL 6 DAY), DATE_SUB(NOW(), INTERVAL 1 DAY)
FROM `OBJETOS` o WHERE o.`Titulo` = 'Scooter Electrico Urbano 500W';

INSERT INTO `SUBASTA` (`id_objeto`, `Precio_Inicial`, `Precio_Actual`, `Estado`, `Fecha_inicio`, `Fecha_fin`)
SELECT o.`id`, 150000, 150000, 'CANCELADO', DATE_SUB(CURDATE(), INTERVAL 3 DAY), DATE_ADD(NOW(), INTERVAL 2 DAY)
FROM `OBJETOS` o WHERE o.`Titulo` = 'Maquina de Escribir Olivetti';

INSERT INTO `SUBASTA` (`id_objeto`, `Precio_Inicial`, `Precio_Actual`, `Estado`, `Fecha_inicio`, `Fecha_fin`)
SELECT o.`id`, 280000, 340000, 'FINALIZADA', DATE_SUB(CURDATE(), INTERVAL 5 DAY), DATE_SUB(NOW(), INTERVAL 2 HOUR)
FROM `OBJETOS` o WHERE o.`Titulo` = 'Audifonos Studio Hi-Fi Abiertos';

-- ============================================================================
-- 12. CONSULTAS DE VERIFICACIÓN (VISTAS Y TABLAS)
-- ============================================================================
SELECT * FROM `vista_resumen_wallets_usuario`;
SELECT * FROM `vista_catalogo_subastas`;
SELECT * FROM `vista_perfiles_publicos`;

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
