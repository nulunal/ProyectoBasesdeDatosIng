USE `subastas_db`;

-- ==========================================
-- Categorías adicionales
-- ==========================================
INSERT INTO `CATEGORIA_OBJETO` (`Nombre`, `Descripcion`) VALUES
('Arte', 'Cuadros, esculturas y piezas decorativas'),
('Vehiculos', 'Motos, bicicletas y accesorios automotrices'),
('Joyeria', 'Relojes, anillos y accesorios de lujo'),
('Musica', 'Instrumentos musicales y audio clasico'),
('Deportes', 'Articulos deportivos y coleccionables'),
('Hogar', 'Muebles y decoracion vintage');

-- ==========================================
-- 12 Objetos de prueba (usando usuarios 1, 2 y 3)
-- ==========================================
INSERT INTO `OBJETOS` (`id_usuario`, `Titulo`, `Descripcion`) VALUES
(1, 'Guitarra Electrica Stratocaster 1998', 'Color sunburst, pastillas originales y estuche rigido'),
(2, 'Bicicleta de Ruta Carbono', 'Marco talla M, grupo Shimano 105, poco uso'),
(3, 'Cuadro Oleo Paisaje Andino', 'Pintura original firmada 80x60 cm con marco en madera'),
(1, 'Consola Retro SNES Completa', 'Incluye dos controles originales y 3 cartuchos clasicos'),
(2, 'Anillo Oro Blanco 18k Zafiro', 'Certificado de autenticidad, talla 7'),
(3, 'Tornamesa Audio-Technica Pro', 'Traccion directa, aguja nueva y tapa acrilica'),
(1, 'Lampara Art Deco Bronce', 'Pieza restaurada de 1940 con pantalla de vidrio'),
(2, 'Camiseta Seleccion Edicion Especial', 'Autografiada, enmarcada con proteccion UV'),
(3, 'Teclado Mecanico Custom Aluminio', 'Switches tactiles lubricados, keycaps PBT'),
(1, 'Scooter Electrico Urbano 500W', 'Bateria de largo alcance 45 km, cargador incluido'),
(2, 'Maquina de Escribir Olivetti', 'Modelo Lettera 32 funcional con maletin original'),
(3, 'Audifonos Studio Hi-Fi Abiertos', 'Impedancia 250 ohm, cable trenzado desmontable');

-- ==========================================
-- Relacionar objetos con categorías
-- (Asumiendo IDs de objetos 3..14 y categorías 1..8)
-- ==========================================
INSERT INTO `categorias` (`id_objeto`, `id_categoria`)
SELECT o.`id`, c.`id`
FROM `OBJETOS` o
JOIN `CATEGORIA_OBJETO` c ON
    (o.`Titulo` = 'Guitarra Electrica Stratocaster 1998' AND c.`Nombre` IN ('Musica', 'Antiguedades')) OR
    (o.`Titulo` = 'Bicicleta de Ruta Carbono' AND c.`Nombre` IN ('Deportes', 'Vehiculos')) OR
    (o.`Titulo` = 'Cuadro Oleo Paisaje Andino' AND c.`Nombre` IN ('Arte', 'Hogar')) OR
    (o.`Titulo` = 'Consola Retro SNES Completa' AND c.`Nombre` IN ('Tecnologia', 'Antiguedades')) OR
    (o.`Titulo` = 'Anillo Oro Blanco 18k Zafiro' AND c.`Nombre` IN ('Joyeria')) OR
    (o.`Titulo` = 'Tornamesa Audio-Technica Pro' AND c.`Nombre` IN ('Musica', 'Tecnologia')) OR
    (o.`Titulo` = 'Lampara Art Deco Bronce' AND c.`Nombre` IN ('Hogar', 'Antiguedades')) OR
    (o.`Titulo` = 'Camiseta Seleccion Edicion Especial' AND c.`Nombre` IN ('Deportes')) OR
    (o.`Titulo` = 'Teclado Mecanico Custom Aluminio' AND c.`Nombre` IN ('Tecnologia')) OR
    (o.`Titulo` = 'Scooter Electrico Urbano 500W' AND c.`Nombre` IN ('Vehiculos', 'Tecnologia')) OR
    (o.`Titulo` = 'Maquina de Escribir Olivetti' AND c.`Nombre` IN ('Antiguedades', 'Hogar')) OR
    (o.`Titulo` = 'Audifonos Studio Hi-Fi Abiertos' AND c.`Nombre` IN ('Musica', 'Tecnologia'));

-- ==========================================
-- Imágenes de prueba (picsum con seed fijo)
-- ==========================================
INSERT INTO `IMAGENES_OBJETO` (`id_objeto`, `URL`)
SELECT o.`id`, CONCAT('https://picsum.photos/seed/obj', o.`id`, '/600/400')
FROM `OBJETOS` o
WHERE o.`id` >= 3;

-- ==========================================
-- 12 Subastas variadas (ACTIVA, EN_ESPERA, FINALIZADA, VENDIDO, CANCELADO)
-- ==========================================
INSERT INTO `SUBASTA` (`id_objeto`, `Precio_Inicial`, `Precio_Actual`, `Estado`, `Fecha_inicio`, `Fecha_fin`)
SELECT o.`id`, 450000, 520000, 'ACTIVA', CURDATE(), DATE_ADD(NOW(), INTERVAL 5 DAY)
FROM `OBJETOS` o WHERE o.`Titulo` = 'Guitarra Electrica Stratocaster 1998';

INSERT INTO `SUBASTA` (`id_objeto`, `Precio_Inicial`, `Precio_Actual`, `Estado`, `Fecha_inicio`, `Fecha_fin`)
SELECT o.`id`, 1200000, 1350000, 'ACTIVA', CURDATE(), DATE_ADD(NOW(), INTERVAL 3 DAY)
FROM `OBJETOS` o WHERE o.`Titulo` = 'Bicicleta de Ruta Carbono';

INSERT INTO `SUBASTA` (`id_objeto`, `Precio_Inicial`, `Precio_Actual`, `Estado`, `Fecha_inicio`, `Fecha_fin`)
SELECT o.`id`, 300000, 300000, 'ACTIVA', CURDATE(), DATE_ADD(NOW(), INTERVAL 7 DAY)
FROM `OBJETOS` o WHERE o.`Titulo` = 'Cuadro Oleo Paisaje Andino';

INSERT INTO `SUBASTA` (`id_objeto`, `Precio_Inicial`, `Precio_Actual`, `Estado`, `Fecha_inicio`, `Fecha_fin`)
SELECT o.`id`, 250000, 310000, 'ACTIVA', CURDATE(), DATE_ADD(NOW(), INTERVAL 2 DAY)
FROM `OBJETOS` o WHERE o.`Titulo` = 'Consola Retro SNES Completa';

INSERT INTO `SUBASTA` (`id_objeto`, `Precio_Inicial`, `Precio_Actual`, `Estado`, `Fecha_inicio`, `Fecha_fin`)
SELECT o.`id`, 950000, 1100000, 'ACTIVA', CURDATE(), DATE_ADD(NOW(), INTERVAL 6 DAY)
FROM `OBJETOS` o WHERE o.`Titulo` = 'Anillo Oro Blanco 18k Zafiro';

INSERT INTO `SUBASTA` (`id_objeto`, `Precio_Inicial`, `Precio_Actual`, `Estado`, `Fecha_inicio`, `Fecha_fin`)
SELECT o.`id`, 400000, 400000, 'EN_ESPERA', DATE_ADD(CURDATE(), INTERVAL 1 DAY), DATE_ADD(NOW(), INTERVAL 10 DAY)
FROM `OBJETOS` o WHERE o.`Titulo` = 'Tornamesa Audio-Technica Pro';

INSERT INTO `SUBASTA` (`id_objeto`, `Precio_Inicial`, `Precio_Actual`, `Estado`, `Fecha_inicio`, `Fecha_fin`)
SELECT o.`id`, 180000, 180000, 'EN_ESPERA', DATE_ADD(CURDATE(), INTERVAL 2 DAY), DATE_ADD(NOW(), INTERVAL 12 DAY)
FROM `OBJETOS` o WHERE o.`Titulo` = 'Lampara Art Deco Bronce';

INSERT INTO `SUBASTA` (`id_objeto`, `Precio_Inicial`, `Precio_Actual`, `Estado`, `Fecha_inicio`, `Fecha_fin`)
SELECT o.`id`, 350000, 620000, 'ACTIVA', CURDATE(), DATE_ADD(NOW(), INTERVAL 1 DAY)
FROM `OBJETOS` o WHERE o.`Titulo` = 'Camiseta Seleccion Edicion Especial';

INSERT INTO `SUBASTA` (`id_objeto`, `Precio_Inicial`, `Precio_Actual`, `Estado`, `Fecha_inicio`, `Fecha_fin`)
SELECT o.`id`, 220000, 290000, 'ACTIVA', CURDATE(), DATE_ADD(NOW(), INTERVAL 4 DAY)
FROM `OBJETOS` o WHERE o.`Titulo` = 'Teclado Mecanico Custom Aluminio';

INSERT INTO `SUBASTA` (`id_objeto`, `Precio_Inicial`, `Precio_Actual`, `Estado`, `Fecha_inicio`, `Fecha_fin`)
SELECT o.`id`, 800000, 940000, 'VENDIDO', DATE_SUB(CURDATE(), INTERVAL 6 DAY), DATE_SUB(NOW(), INTERVAL 1 DAY)
FROM `OBJETOS` o WHERE o.`Titulo` = 'Scooter Electrico Urbano 500W';

INSERT INTO `SUBASTA` (`id_objeto`, `Precio_Inicial`, `Precio_Actual`, `Estado`, `Fecha_inicio`, `Fecha_fin`)
SELECT o.`id`, 150000, 150000, 'CANCELADO', DATE_SUB(CURDATE(), INTERVAL 3 DAY), DATE_ADD(NOW(), INTERVAL 2 DAY)
FROM `OBJETOS` o WHERE o.`Titulo` = 'Maquina de Escribir Olivetti';

INSERT INTO `SUBASTA` (`id_objeto`, `Precio_Inicial`, `Precio_Actual`, `Estado`, `Fecha_inicio`, `Fecha_fin`)
SELECT o.`id`, 280000, 340000, 'FINALIZADA', DATE_SUB(CURDATE(), INTERVAL 5 DAY), DATE_SUB(NOW(), INTERVAL 2 HOUR)
FROM `OBJETOS` o WHERE o.`Titulo` = 'Audifonos Studio Hi-Fi Abiertos';
