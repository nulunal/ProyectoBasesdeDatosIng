-- VISTA INFORMACIÓN WALLET COMPRADOR ACTUAL
CREATE OR REPLACE VIEW vista_wallet_propia AS
SELECT 
    w.id,
    w.Divisa,
    w.Saldo,
    -- Ocultamos el ID y mostramos el nombre del dueño
    u.Nombres,
    u.Apellidos
FROM WALLETS w
JOIN USUARIOS u ON w.id_usuario = u.id
WHERE u.Correo = SUBSTRING_INDEX(CURRENT_USER(), '@', 1);


-- VISTA GENERAL PERFILES
CREATE OR REPLACE VIEW vista_perfiles_publicos AS
SELECT 
    id,
    Nombres,
    Apellidos,
    Fecha_ultimo_login
FROM USUARIOS;


--VISTA CATALOGO OBJETOS
CREATE OR REPLACE VIEW vista_catalogo_subastas AS
SELECT 
    s.id AS id_subasta,
    o.Titulo AS nombre_objeto,
    o.Descripcion AS descripcion_objeto,
    c.Nombre AS categoria,
    s.Precio_Actual,
    s.Estado AS estado_subasta,
    s.Fecha_fin,
    i.URL AS imagen_url
FROM SUBASTA s
JOIN OBJETOS o ON s.id_objeto = o.id
LEFT JOIN categorias cat ON o.id = cat.id_objeto
LEFT JOIN CATEGORIA_OBJETO c ON cat.id_categoria = c.id
LEFT JOIN IMAGENES_OBJETO i ON o.id = i.id_objeto;