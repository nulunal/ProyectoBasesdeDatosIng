-- ¡¡¡¡¡IMPORTANTE: Para ejecutar este archivo correctamente,
-- PRIMERO ejecutar: schema.sql, datos.sql y roles.sql!!!!!


-- PROC. 1: CREAR PUJA
DROP PROCEDURE IF EXISTS pa_realizar_puja;

DELIMITER $$

CREATE PROCEDURE pa_realizar_puja(
    IN p_id_usuario INT, 
    IN p_id_subasta INT, 
    IN p_monto FLOAT
)
BEGIN
    DECLARE v_precio_actual FLOAT;
    DECLARE v_estado VARCHAR(255);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
    END;

    START TRANSACTION;

    SELECT Precio_Actual, Estado INTO v_precio_actual, v_estado
    FROM SUBASTA WHERE id = p_id_subasta;

    IF v_estado != 'ACTIVA' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La subasta no esta activa';
    END IF;

    IF p_monto <= v_precio_actual THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El monto debe ser mayor al precio actual';
    END IF;

    IF NOT fn_verificar_saldo_suficiente(p_id_usuario, p_monto) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Saldo insuficiente';
    END IF;

    INSERT INTO ORDENES (id_subasta, Precio, fecha) 
    VALUES (p_id_subasta, p_monto, NOW());
    
    UPDATE SUBASTA SET Precio_Actual = p_monto WHERE id = p_id_subasta;

    INSERT INTO SEGUIMIENTO_PUJAS (id_usuario, id_Ordenes) 
    VALUES (p_id_usuario, LAST_INSERT_ID());

    COMMIT;
END$$

DELIMITER ;


-- PROC. 2. REGISTRO DE COMPRADORES
DELIMITER $$

DROP PROCEDURE IF EXISTS sp_registrar_comprador$$

CREATE PROCEDURE sp_registrar_comprador(
    IN p_nombres VARCHAR(255),
    IN p_apellidos VARCHAR(255),
    IN p_correo VARCHAR(255),      -- Este será el usuario de MySQL
    IN p_password VARCHAR(100),
    IN p_sexo VARCHAR(1)
)
SQL SECURITY DEFINER
BEGIN
    DECLARE v_id_usuario INT;

    -- Manejador de errores (si falla algo, se cancela todo)
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        -- Si el usuario de MySQL ya existe o hay error, no guardamos nada a medias
        ROLLBACK;
        SELECT 'Error: El correo ya está registrado o hubo un fallo en el sistema.' AS Mensaje;
    END;

    START TRANSACTION;

    -- 1. Inserción de datos en tabla USUARIOS
    INSERT INTO USUARIOS (Nombres, Apellidos, Correo, Sexo, Fecha_registro, Fecha_ultimo_login)
    VALUES (p_nombres, p_apellidos, p_correo, p_sexo, CURDATE(), CURDATE());
    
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

    -- 5. Crear una wallet vacía en USD para que el usuario pueda empezar a pujar
    INSERT INTO WALLETS (id_usuario, Divisa, Saldo) 
    VALUES (v_id_usuario, 'USD', 0.00);

    COMMIT;
    
    SELECT CONCAT('Usuario ', p_nombres, ' registrado exitosamente como Comprador.') AS Mensaje;
END$$

DELIMITER ;