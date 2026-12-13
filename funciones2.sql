USE `subastas_db`;

--(¡¡¡¡INCORPORAR DISTINCIÓN ENTRE DIVISAS!!!!!)

--FUNCIÓN 1: VERIFICAR SALDO SUFICIENTE ANTES DE PUJA
DROP FUNCTION IF EXISTS f_verificar_saldo_suficiente;
DELIMITER $$

CREATE FUNCTION f_verificar_saldo_suficiente(p_id_usuario INT, p_monto FLOAT) 
RETURNS BOOLEAN
DETERMINISTIC
BEGIN
    DECLARE total FLOAT;
    
    -- Suma total de los saldos del usuario
    SELECT COALESCE(SUM(Saldo), 0) INTO total 
    FROM WALLETS 
    WHERE id_usuario = p_id_usuario;
    
    IF total >= p_monto THEN
        RETURN TRUE;
    ELSE
        RETURN FALSE;
    END IF;
END$$

DELIMITER ;


DELIMITER $$

-- FUNCIÓN 2: CALCULAR EL SALDO TOTAL DEL USUARIO
DROP FUNCTION IF EXISTS fn_saldo_total_usuario$$
CREATE FUNCTION fn_saldo_total_usuario(p_id_usuario INT) 
RETURNS FLOAT
DETERMINISTIC
BEGIN
    DECLARE total FLOAT;
    SELECT COALESCE(SUM(Saldo), 0) INTO total 
    FROM WALLETS 
    WHERE id_usuario = p_id_usuario;
    RETURN total;
END$$

-- Función 2: Verificar si tiene saldo suficiente para una puja
DROP FUNCTION IF EXISTS fn_verificar_saldo_suficiente$$
CREATE FUNCTION fn_verificar_saldo_suficiente(p_id_usuario INT, p_monto FLOAT) 
RETURNS BOOLEAN
DETERMINISTIC
BEGIN
    DECLARE total FLOAT;
    SELECT COALESCE(SUM(Saldo), 0) INTO total 
    FROM WALLETS 
    WHERE id_usuario = p_id_usuario;
    
    IF total >= p_monto THEN
        RETURN TRUE;
    ELSE
        RETURN FALSE;
    END IF;
END$$

DELIMITER ;
