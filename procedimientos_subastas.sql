USE `subastas_db`;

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

DELIMITER ;
