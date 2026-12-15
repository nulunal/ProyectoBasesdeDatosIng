DROP ROLE IF EXISTS 'rol_admin', 'rol_vendedor', 'rol_comprador';
CREATE ROLE 'rol_admin', 'rol_vendedor', 'rol_comprador';

-- 1. PERMISOS ADMINISTRADOR
GRANT ALL PRIVILEGES ON subastas_db.* TO 'rol_admin';


-- 2. PERMISOS VENDEDOR
GRANT USAGE ON subastas_db.* TO 'rol_vendedor';
GRANT SELECT ON subastas_db.USUARIOS TO 'rol_vendedor';
GRANT SELECT, INSERT, UPDATE ON subastas_db.OBJETOS TO 'rol_vendedor';
GRANT SELECT, INSERT, UPDATE ON subastas_db.IMAGENES_OBJETO TO 'rol_vendedor';
GRANT SELECT, INSERT, UPDATE ON subastas_db.SUBASTA TO 'rol_vendedor';
GRANT SELECT, INSERT ON subastas_db.CATEGORIA_OBJETO TO 'rol_vendedor';
GRANT SELECT, INSERT ON subastas_db.categorias TO 'rol_vendedor';
GRANT SELECT ON subastas_db.ORDENES TO 'rol_vendedor'; 
GRANT SELECT ON subastas_db.WALLETS TO 'rol_vendedor';
GRANT EXECUTE ON PROCEDURE subastas_db.sp_publicar_articulo_subasta TO 'rol_vendedor';
GRANT EXECUTE ON FUNCTION subastas_db.fn_ingresos_netos_vendedor TO 'rol_vendedor';
GRANT EXECUTE ON PROCEDURE subastas_db.sp_cerrar_y_liquidar_subasta TO 'rol_vendedor';
GRANT EXECUTE ON PROCEDURE subastas_db.sp_actualizar_estado_entrega TO 'rol_vendedor';


-- 3. PERMISOS COMPRADOR (usuario común)
GRANT USAGE ON subastas_db.* TO 'rol_comprador';
GRANT SELECT ON subastas_db.OBJETOS TO 'rol_comprador';
GRANT SELECT ON subastas_db.SUBASTA TO 'rol_comprador';
GRANT SELECT ON subastas_db.ORDENES TO 'rol_comprador';
GRANT SELECT ON subastas_db.SEGUIMIENTO_PUJAS TO 'rol_comprador';
GRANT SELECT ON subastas_db.CATEGORIA_OBJETO TO 'rol_comprador';
GRANT SELECT ON subastas_db.categorias TO 'rol_comprador';

    -- Permisos de comprador sobre las VISTAS
GRANT SELECT ON subastas_db.vista_wallet_propia TO 'rol_comprador';
GRANT SELECT ON subastas_db.vista_perfiles_publicos TO 'rol_comprador';
GRANT SELECT ON subastas_db.vista_catalogo_subastas TO 'rol_comprador';

    -- Permisos de comprador: ejecución de procedimientos y funciones
GRANT EXECUTE ON PROCEDURE subastas_db.sp_realizar_puja TO 'rol_comprador';
GRANT EXECUTE ON PROCEDURE subastas_db.sp_recargar_wallet TO 'rol_comprador';
GRANT EXECUTE ON FUNCTION subastas_db.fn_verificar_saldo_suficiente TO 'rol_comprador';
GRANT EXECUTE ON FUNCTION subastas_db.fn_siguiente_puja_minima TO 'rol_comprador';
GRANT EXECUTE ON FUNCTION subastas_db.fn_obtener_lider_subasta TO 'rol_comprador';


-- CREACIÓN DE USUARIOS DE PRUEBA

DROP USER IF EXISTS 'admin_subastas'@'localhost', 'vendedor_subastas'@'localhost', 'comprador_subastas'@'localhost';
CREATE USER 'admin_subastas'@'localhost' IDENTIFIED BY 'Admin123!';
CREATE USER 'vendedor_subastas'@'localhost' IDENTIFIED BY 'Vende123!';
CREATE USER 'comprador_subastas'@'localhost' IDENTIFIED BY 'Compra123!';

GRANT 'rol_admin' TO 'admin_subastas'@'localhost';
GRANT 'rol_vendedor' TO 'vendedor_subastas'@'localhost';
GRANT 'rol_comprador' TO 'comprador_subastas'@'localhost';

SET DEFAULT ROLE ALL TO 'admin_subastas'@'localhost', 'vendedor_subastas'@'localhost', 'comprador_subastas'@'localhost';

FLUSH PRIVILEGES;