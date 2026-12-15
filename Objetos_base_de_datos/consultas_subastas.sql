USE `subastas_db`;

-- Consulta 1
SELECT O.Titulo, S.Precio_Actual, S.Fecha_fin
FROM OBJETOS O
JOIN SUBASTA S ON O.id = S.id_objeto
WHERE S.Estado = 'ACTIVA';

-- Consulta 2
SELECT Divisa, SUM(Saldo) AS Capital_Total
FROM WALLETS
GROUP BY Divisa;

-- Consulta 3
SELECT U.Nombres, U.Apellidos, O.Precio, O.fecha
FROM ORDENES O
JOIN SEGUIMIENTO_PUJAS SP ON O.id = SP.id_Ordenes
JOIN USUARIOS U ON SP.id_usuario = U.id
WHERE O.id_subasta = 1;

-- Consulta 4
SELECT U.id, U.Nombres, U.Apellidos, COUNT(O.id) AS Total_Objetos
FROM USUARIOS U
JOIN OBJETOS O ON U.id = O.id_usuario
GROUP BY U.id, U.Nombres, U.Apellidos;

-- Consulta 5
SELECT O.Titulo, O.Descripcion
FROM OBJETOS O
JOIN categorias C ON O.id = C.id_objeto
JOIN CATEGORIA_OBJETO CO ON C.id_categoria = CO.id
WHERE CO.Nombre = 'Antiguedades';

-- Consulta 6
SELECT V.id AS id_venta, O.id_subasta, O.Precio, V.Estado_transaccion
FROM VENTAS V
JOIN ORDENES O ON V.id_orden = O.id
WHERE V.Estado_transaccion = 'EN_CAMINO' OR V.Estado_transaccion = 'PENDIENTE_ENVIO';

-- Consulta 7
SELECT id_subasta, COUNT(id) AS Cantidad_Pujas, MAX(Precio) AS Puja_Maxima
FROM ORDENES
GROUP BY id_subasta;

-- Consulta 8
SELECT O.Titulo, I.URL
FROM OBJETOS O
JOIN IMAGENES_OBJETO I ON O.id = I.id_objeto
WHERE O.id = 2;

-- Consulta 9
SELECT DISTINCT W.id_usuario
FROM WALLETS W
JOIN TRANSACCIONES T ON W.id = T.id_Wallets
WHERE T.Tipo = 'DEPOSITO'
  AND W.id_usuario NOT IN (
      SELECT W2.id_usuario
      FROM WALLETS W2
      JOIN TRANSACCIONES T2 ON W2.id = T2.id_Wallets
      WHERE T2.Tipo = 'RETIRO'
  );

-- Consulta 10
SELECT id, id_objeto, Precio_Inicial, Precio_Actual
FROM SUBASTA
WHERE Estado = 'FINALIZADA' AND (Precio_Actual - Precio_Inicial) > 100;
