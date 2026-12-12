# Documentación de Procedimientos Almacenados (`subastas_db`)

Este documento detalla los 5 procedimientos almacenados diseñados para gestionar las operaciones transaccionales y de negocio de la plataforma de subastas **`subastas_db`**.

## 1. `sp_realizar_puja` *(Con `TRANSACTION` y `ROLLBACK`)*

**Descripción:** Valida que la subasta esté activa, que el postor no sea el dueño del artículo, que la oferta supere el precio actual y que el usuario tenga saldo suficiente en su wallet antes de registrar la orden y actualizar la subasta. Revierte toda la operación si falla alguna validación o ocurre un error SQL.

```sql
DELIMITER //

CREATE PROCEDURE `sp_realizar_puja`(
    IN p_id_usuario INT UNSIGNED,
    IN p_id_subasta INT UNSIGNED,
    IN p_monto FLOAT
)
BEGIN
    DECLARE v_estado VARCHAR(255);
    DECLARE v_precio_actual FLOAT;
    DECLARE v_fecha_fin DATETIME;
    DECLARE v_id_objeto INT UNSIGNED;
    DECLARE v_dueno_objeto INT UNSIGNED;
    DECLARE v_saldo_wallet FLOAT;
    DECLARE v_id_orden INT UNSIGNED;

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

    SELECT `Saldo` INTO v_saldo_wallet
    FROM `WALLETS`
    WHERE `id_usuario` = p_id_usuario AND `Divisa` = 'USD'
    LIMIT 1;

    IF v_saldo_wallet IS NULL OR v_saldo_wallet < p_monto THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Saldo insuficiente en wallet USD para respaldar la puja.';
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

DELIMITER ;
```

## 2. `sp_cerrar_y_liquidar_subasta` *(Con `TRANSACTION` y `ROLLBACK`)*

**Descripción:** Finaliza una subasta activa, identifica la oferta ganadora, descuenta el dinero de la wallet del comprador, lo acredita al vendedor, registra ambos movimientos en `TRANSACCIONES` y crea el registro en `VENTAS`. Ejecuta `ROLLBACK` ante cualquier fallo para mantener la integridad financiera.

```sql
DELIMITER //

CREATE PROCEDURE `sp_cerrar_y_liquidar_subasta`(
    IN p_id_subasta INT UNSIGNED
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

        SELECT `id`, `Saldo` INTO v_wallet_comprador, v_saldo_comprador
        FROM `WALLETS`
        WHERE `id_usuario` = v_id_comprador AND `Divisa` = 'USD'
        FOR UPDATE;

        IF v_wallet_comprador IS NULL OR v_saldo_comprador < v_monto_final THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El comprador ganador no tiene saldo suficiente para liquidar.';
        END IF;

        SELECT `id` INTO v_wallet_vendedor
        FROM `WALLETS`
        WHERE `id_usuario` = v_id_vendedor AND `Divisa` = 'USD'
        FOR UPDATE;

        IF v_wallet_vendedor IS NULL THEN
            INSERT INTO `WALLETS` (`id_usuario`, `Divisa`, `Saldo`)
            VALUES (v_id_vendedor, 'USD', 0.00);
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

DELIMITER ;
```

## 3. `sp_recargar_wallet` *(Con `TRANSACTION` y `ROLLBACK`)*

**Descripción:** Permite a un usuario ingresar dinero en una divisa específica (`USD`, `EUR`, etc.), creando la billetera automáticamente si aún no posee una en esa moneda y registrando la transacción de depósito.

```sql
DELIMITER //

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

DELIMITER ;
```

## 4. `sp_publicar_articulo_subasta`

**Descripción:** Automatiza el flujo de alta de un vendedor: crea el registro en `OBJETOS`, lo vincula a su categoría en `categorias`, guarda su imagen principal en `IMAGENES_OBJETO` y abre la `SUBASTA` con estado `'ACTIVA'`.

```sql
DELIMITER //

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

DELIMITER ;
```

## 5. `sp_actualizar_estado_entrega`

**Descripción:** Gestiona el ciclo post-subasta (`PENDIENTE_ENVIO`, `EN_CAMINO`, `COMPLETADA`) en la tabla `VENTAS` y asigna automáticamente la `fecha_entrega` cuando el paquete llega al comprador.

```sql
DELIMITER //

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
```

## Ejemplos de Ejecución (`CALL`)

```sql
-- 1. Usuario 4 puja $180.00 en la subasta activa #1
CALL sp_realizar_puja(4, 1, 180.00);

-- 2. Cerrar y liquidar la subasta activa #17
CALL sp_cerrar_y_liquidar_subasta(17);

-- 3. Recargar $300.00 USD en la billetera del usuario 7
CALL sp_recargar_wallet(7, 'USD', 300.00);

-- 4. Publicar un nuevo artículo del usuario 2 en categoría 12 (Fotografía) por 7 días
CALL sp_publicar_articulo_subasta(
    2,
    'Camara Hasselblad 500C',
    'Formato medio mecanica en perfecto estado',
    12,
    'https://ejemplo.com/img/hasselblad1.jpg',
    800.00,
    7
);

-- 5. Marcar la venta #10 (actualmente EN_CAMINO) como COMPLETADA
CALL sp_actualizar_estado_entrega(10, 'COMPLETADA');
```