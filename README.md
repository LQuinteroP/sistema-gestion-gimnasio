# Sistema de Gestión para un Gimnasio

Trabajo final de **Construcción de Bases de Datos** · Instituto Politécnico Nacional · UPIICSA · Grupo 3NV33

Base de datos relacional en **Microsoft SQL Server** (17 tablas, 16 relaciones, 25 consultas sencillas, 25 consultas multitabla y 25 procedimientos almacenados) y aplicación web en **ASP.NET Web Forms (C#)** para operarla: altas, cambios, consultas, bajas permitidas y reportes por intervalo de fechas con gráficas.

**Video del sistema funcionando:** https://youtu.be/VgULDHzqwNY?feature=shared

**Equipo:** Hernández Román Yeremy Karim · Pacheco Gil Ximena Maxime · Quintero Pavon Luis Aaron · Rodríguez Ramírez Ricardo Arturo · Vaca Blake Meredith Vianney
**Docente:** Dra. Martha Jiménez García

## Contenido

| Ruta | Descripción |
|---|---|
| `Respaldo/gimnasio.bak` | Respaldo completo de la base de datos `gimnasio` (SQL Server 2022) |
| `Respaldo/Gimnasio_SQLServer_ASPNET.zip` | Todo el proyecto en un solo archivo comprimido (código fuente, scripts y respaldo) |
| `GimnasioWeb/BD/01_gimnasio_completo.sql` | Script que crea la base, las 17 tablas, los datos de prueba y los 25 procedimientos |
| `GimnasioWeb/BD/02_consultas_y_pruebas.sql` | 25 consultas sencillas, 25 multitabla, reportes por intervalo y ejemplos de procedimientos |
| `GimnasioWeb/` | Código fuente del sitio web ASP.NET (C#, .NET Framework 4.8) |

## Requisitos

- SQL Server 2019 o posterior (Express o Developer) y SQL Server Management Studio (SSMS).
- Visual Studio 2019/2022 con la carga de trabajo **Desarrollo de ASP.NET y web** (.NET Framework 4.8).
- No requiere paquetes NuGet: `System.Data.SqlClient` y el control Chart ya vienen en .NET Framework.

## 1. Crear la base de datos (elija una opción)

**Opción A: restaurar el respaldo**

1. Descargue `Respaldo/gimnasio.bak` y cópielo a una carpeta que SQL Server pueda leer (por ejemplo, la carpeta `Backup` de su instancia).
2. En SSMS: clic derecho en **Bases de datos** › **Restaurar base de datos…** › **Dispositivo** › agregue `gimnasio.bak` › **Aceptar**.

**Opción B: ejecutar el script**

1. En SSMS abra `GimnasioWeb/BD/01_gimnasio_completo.sql` y presione **F5**.
   Crea la base `gimnasio` con sus tablas, datos de prueba y procedimientos (si ya existe, la borra y la vuelve a crear).

## 2. Ejecutar la aplicación

1. En Visual Studio: **Archivo › Abrir › Sitio web…** y elija la carpeta `GimnasioWeb`.
2. En `Web.config`, escriba en `Data Source` el mismo **Nombre del servidor** que usa en SSMS:
   `.\SQLEXPRESS`, `localhost` o `(localdb)\MSSQLLocalDB`.
3. Clic derecho en `Default.aspx` › **Establecer como página de inicio** y presione **F5**.

## Estructura del sitio

- `Default.aspx`: pantalla de inicio con hipervínculos a todas las pantallas.
- `Site.master`: plantilla común con el enlace «Regresar al inicio».
- `App_Code/Db.cs`: acceso a datos (consultas parametrizadas y mensajes de error claros).
- `Tablas/*.aspx`: una página por tabla con las pantallas `?op=alta | cambio | consulta | baja`.
- `Reportes/Graficas.aspx`: reportes por intervalo de fechas con gráfica de datos agrupados.

Tablas con borrado permitido: sala, entrenador, clase, horario_clase, reservacion, ejercicio, rutina y rutina_ejercicio.
Las demás usan baja lógica o son registros históricos (sucursal, empleado, equipo, mantenimiento_equipo, socio, tipo_membresia, membresia, pago y asistencia).
