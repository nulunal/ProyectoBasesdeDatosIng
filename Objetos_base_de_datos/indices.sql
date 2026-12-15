-- 1. Índice en la columna Estado de SUBASTA
CREATE INDEX idx_subasta_estado ON SUBASTA(Estado);

-- 2. Índice en la columna Correo de USUARIOS
CREATE INDEX idx_usuario_correo ON USUARIOS(Correo);

-- 3. Índice compuesto en ORDENES (id_subasta, fecha)
CREATE INDEX idx_ordenes_subasta_fecha ON ORDENES(id_subasta, fecha);