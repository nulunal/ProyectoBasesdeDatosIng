USE `subastas_db`;

DELIMITER $$


-- FUNCIÓN 1: SALDO TOTAL DEL USUARIO (si es de utilidad?)

DROP FUNCTION IF EXISTS `fn_saldo_total_usuario` $$
CREATE FUNCTION `fn_saldo_total_usuario`(p_id_usuario INT) 
RETURNS FLOAT
READS SQL DATA
BEGIN
    DECLARE total FLOAT;
    
    SELECT COALESCE(SUM(Saldo), 0) INTO total 
    FROM WALLETS 
    WHERE id_usuario = p_id_usuario;
    
    RETURN total;
END $$


-- FUNCIÓN 2: VERIFICAR SALDO SUFICIENTE (por divisa)

DROP FUNCTION IF EXISTS `fn_verificar_saldo_suficiente` $$
CREATE FUNCTION `fn_verificar_saldo_suficiente`(
    p_id_usuario INT, 
    p_monto FLOAT,
    p_divisa VARCHAR(255)
) 
RETURNS BOOLEAN
READS SQL DATA
BEGIN
    DECLARE total FLOAT;
    
    -- Suma el saldo SOLO de la divisa que se va a usar
    SELECT COALESCE(SUM(Saldo), 0) INTO total 
    FROM WALLETS 
    WHERE id_usuario = p_id_usuario AND Divisa = UPPER(p_divisa);
    
    IF total >= p_monto THEN
        RETURN TRUE;
    ELSE
        RETURN FALSE;
    END IF;
END $$

DELIMITER ;