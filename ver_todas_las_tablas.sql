USE `subastas_db`;

-- Vista resumen de wallets por usuario
SELECT * FROM `vista_resumen_wallets_usuario`;

-- Tablas principales
SELECT * FROM `USUARIOS`;
SELECT * FROM `WALLETS`;
SELECT * FROM `TRANSACCIONES`;
SELECT * FROM `OBJETOS`;
SELECT * FROM `IMAGENES_OBJETO`;
SELECT * FROM `CATEGORIA_OBJETO`;
SELECT * FROM `SUBASTA`;
SELECT * FROM `ORDENES`;
SELECT * FROM `VENTAS`;

-- Tablas intermedias
SELECT * FROM `categorias`;
SELECT * FROM `SEGUIMIENTO_PUJAS`;
