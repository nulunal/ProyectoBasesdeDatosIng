USE `subastas_db`;

DELIMITER //

-- ==========================================
-- Trigger 1: Crear wallet USD por defecto al registrar usuario
-- ==========================================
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

-- ==========================================
-- Trigger 2: Impedir saldo negativo en WALLETS al actualizar
-- ==========================================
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

-- ==========================================
-- Trigger 3: Validar precio inicial, fechas y valores por defecto en SUBASTA
-- ==========================================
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
