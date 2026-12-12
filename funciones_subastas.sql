USE `subastas_db`;

DELIMITER //

-- Funcion 1: fn_siguiente_puja_minima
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

-- Funcion 2: fn_obtener_lider_subasta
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

-- Funcion 3: fn_ingresos_netos_vendedor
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

DELIMITER ;
