# Plataforma de Subastas (`subastas_db`)

Sistema de subastas desarrollado con **MySQL 8** y **Spring Boot (Java 21)**.

## Estructura Principal

* **`subastas_db_completo.sql`**: Script completo para crear la base de datos.
* **`ProyectoBasesdeDatosIng\Objetos_base_de_datos`**: Carpeta con los scripts individuales (vistas, funciones, procedimientos almacenados, *triggers*, índices y roles).
* **`ProyectoBasesdeDatosIng\demo\demo`**: Código fuente de la aplicación en Spring Boot.

## Requisitos

* **Java 21** instalado.
* **MySQL 8** en ejecución (usuario `root` y contraseña `root` por defecto).

## Cómo ejecutar el proyecto

### 1. Crear la base de datos
1. Abre **MySQL Workbench**.
2. Abre el archivo **`subastas_db_completo.sql`** y ejecútalo completo.

### 2. Iniciar la aplicación
1. Abre una terminal en la carpeta `ProyectoBasesdeDatosIng\demo\demo`.
2. Ejecuta el siguiente comando:
   ```bash
   .\gradlew.bat bootRun
   ```

### 3. Abrir en el navegador
Cuando la terminal indique que la aplicación inició, entra a:
```text
http://localhost:8080
```