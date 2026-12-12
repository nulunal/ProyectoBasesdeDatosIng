# Documentación de Consultas SQL y Álgebra Relacional (`subastas_db`)

Este documento recopila las 10 consultas operativas y analíticas diseñadas para la plataforma de subastas **`subastas_db`**, acompañadas de su descripción funcional y su expresión equivalente en álgebra relacional.

## 1. Catálogo de subastas activas en la página principal (`JOIN`)

**Descripción:** Muestra los títulos de los artículos disponibles para pujar junto con su precio actual y fecha de cierre.

```sql
SELECT O.Titulo, S.Precio_Actual, S.Fecha_fin
FROM OBJETOS O
JOIN SUBASTA S ON O.id = S.id_objeto
WHERE S.Estado = 'ACTIVA';
```

$$
\pi_{\text{Titulo, Precio\_Actual, Fecha\_fin}}\left(\sigma_{\text{Estado} = \text{'ACTIVA'}}\left(\text{OBJETOS} \bowtie_{\text{OBJETOS.id} = \text{SUBASTA.id\_objeto}} \text{SUBASTA}\right)\right)
$$

---

## 2. Capital total almacenado por divisa en la plataforma (`Agregación`)

**Descripción:** Calcula el dinero acumulado en todas las billeteras de los usuarios agrupado por tipo de moneda (`USD`, `EUR`) para métricas administrativas.

```sql
SELECT Divisa, SUM(Saldo) AS Capital_Total
FROM WALLETS
GROUP BY Divisa;
```

$$
_{\text{Divisa}}\gamma_{\text{SUM(Saldo)} \rightarrow \text{Capital\_Total}}(\text{WALLETS})
$$

---

## 3. Historial de pujas de una subasta con datos del postor (`JOIN`)

**Descripción:** Despliega en la vista de detalle de una subasta específica (ej. `id_subasta = 1`) qué usuarios realizaron ofertas, por qué monto y en qué momento.

```sql
SELECT U.Nombres, U.Apellidos, O.Precio, O.fecha
FROM ORDENES O
JOIN SEGUIMIENTO_PUJAS SP ON O.id = SP.id_Ordenes
JOIN USUARIOS U ON SP.id_usuario = U.id
WHERE O.id_subasta = 1;
```

$$
\pi_{\text{Nombres, Apellidos, Precio, fecha}}\left(\sigma_{\text{id\_subasta} = 1}\left(\text{ORDENES} \bowtie_{\text{ORDENES.id} = \text{SEGUIMIENTO\_PUJAS.id\_Ordenes}} \text{SEGUIMIENTO\_PUJAS} \bowtie_{\text{SEGUIMIENTO\_PUJAS.id\_usuario} = \text{USUARIOS.id}} \text{USUARIOS}\right)\right)
$$

---

## 4. Cantidad de artículos publicados por vendedor (`JOIN` + `Agregación`)

**Descripción:** Cuenta cuántos objetos ha registrado cada usuario para identificar a los vendedores más activos del sitio.

```sql
SELECT U.id, U.Nombres, U.Apellidos, COUNT(O.id) AS Total_Objetos
FROM USUARIOS U
JOIN OBJETOS O ON U.id = O.id_usuario
GROUP BY U.id, U.Nombres, U.Apellidos;
```

$$
_{\text{U.id, U.Nombres, U.Apellidos}}\gamma_{\text{COUNT(O.id)} \rightarrow \text{Total\_Objetos}}\left(\rho_{U}(\text{USUARIOS}) \bowtie_{\text{U.id} = \text{O.id\_usuario}} \rho_{O}(\text{OBJETOS})\right)
$$

---

## 5. Búsqueda de objetos por categoría (`JOIN`)

**Descripción:** Filtra los artículos publicados cuando un visitante selecciona una categoría en el menú de navegación (ej. `'Antiguedades'`).

```sql
SELECT O.Titulo, O.Descripcion
FROM OBJETOS O
JOIN categorias C ON O.id = C.id_objeto
JOIN CATEGORIA_OBJETO CO ON C.id_categoria = CO.id
WHERE CO.Nombre = 'Antiguedades';
```

$$
\pi_{\text{Titulo, Descripcion}}\left(\sigma_{\text{Nombre} = \text{'Antiguedades'}}\left(\text{OBJETOS} \bowtie_{\text{OBJETOS.id} = \text{categorias.id\_objeto}} \text{categorias} \bowtie_{\text{categorias.id\_categoria} = \text{CATEGORIA\_OBJETO.id}} \text{CATEGORIA\_OBJETO}\right)\right)
$$

---

## 6. Panel logístico de ventas pendientes de entrega (`JOIN`)

**Descripción:** Lista las compras cerradas cuyo envío aún no ha concluido (`EN_CAMINO` o `PENDIENTE_ENVIO`) junto con el monto final de la orden ganadora.

```sql
SELECT V.id AS id_venta, O.id_subasta, O.Precio, V.Estado_transaccion
FROM VENTAS V
JOIN ORDENES O ON V.id_orden = O.id
WHERE V.Estado_transaccion = 'EN_CAMINO' OR V.Estado_transaccion = 'PENDIENTE_ENVIO';
```

$$
\pi_{\text{V.id, id\_subasta, Precio, Estado\_transaccion}}\left(\sigma_{\text{Estado\_transaccion} = \text{'EN\_CAMINO'} \lor \text{Estado\_transaccion} = \text{'PENDIENTE\_ENVIO'}}\left(\rho_{V}(\text{VENTAS}) \bowtie_{\text{V.id\_orden} = \text{O.id}} \rho_{O}(\text{ORDENES})\right)\right)
$$

---

## 7. Total de pujas y oferta máxima por subasta (`Agregación`)

**Descripción:** Obtiene el nivel de competencia de cada subasta mostrando cuántas ofertas ha recibido y cuál es la puja más alta registrada.

```sql
SELECT id_subasta, COUNT(id) AS Cantidad_Pujas, MAX(Precio) AS Puja_Maxima
FROM ORDENES
GROUP BY id_subasta;
```

$$
_{\text{id\_subasta}}\gamma_{\text{COUNT(id)} \rightarrow \text{Cantidad\_Pujas},\ \text{MAX(Precio)} \rightarrow \text{Puja\_Maxima}}(\text{ORDENES})
$$

---

## 8. Galería fotográfica de un artículo (`JOIN`)

**Descripción:** Recupera el título y todas las URLs de imágenes asociadas a un objeto específico (ej. `id_objeto = 2`) para renderizar el carrusel de fotos.

```sql
SELECT O.Titulo, I.URL
FROM OBJETOS O
JOIN IMAGENES_OBJETO I ON O.id = I.id_objeto
WHERE O.id = 2;
```

$$
\pi_{\text{Titulo, URL}}\left(\sigma_{\text{O.id} = 2}\left(\rho_{O}(\text{OBJETOS}) \bowtie_{\text{O.id} = \text{I.id\_objeto}} \rho_{I}(\text{IMAGENES\_OBJETO})\right)\right)
$$

---

## 9. Usuarios que han depositado fondos pero nunca han hecho retiros (`JOIN` + Diferencia)

**Descripción:** Identifica cuentas con saldo ingresado en el ecosistema (`DEPOSITO`) que aún no registran movimientos de salida (`RETIRO`).

```sql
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
```

$$
\pi_{\text{id\_usuario}}\left(\sigma_{\text{Tipo} = \text{'DEPOSITO'}}\left(\text{WALLETS} \bowtie_{\text{WALLETS.id} = \text{TRANSACCIONES.id\_Wallets}} \text{TRANSACCIONES}\right)\right) - \pi_{\text{id\_usuario}}\left(\sigma_{\text{Tipo} = \text{'RETIRO'}}\left(\text{WALLETS} \bowtie_{\text{WALLETS.id} = \text{TRANSACCIONES.id\_Wallets}} \text{TRANSACCIONES}\right)\right)
$$

---

## 10. Subastas finalizadas con revalorización superior a 100 unidades

**Descripción:** Filtra las subastas ya cerradas cuyo precio final superó en más de \$100 al precio base con el que iniciaron.

```sql
SELECT id, id_objeto, Precio_Inicial, Precio_Actual
FROM SUBASTA
WHERE Estado = 'FINALIZADA' AND (Precio_Actual - Precio_Inicial) > 100;
```

$$
\pi_{\text{id, id\_objeto, Precio\_Inicial, Precio\_Actual}}\left(\sigma_{\text{Estado} = \text{'FINALIZADA'} \land (\text{Precio\_Actual} - \text{Precio\_Inicial}) > 100}(\text{SUBASTA})\right)
$$