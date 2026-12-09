USE gimnasio;
GO

-- ===================== CONSULTAS SENCILLAS =====================
-- S01 Socios activos: Lista los socios con estatus ACTIVO.
SELECT * FROM socio WHERE estatus = 'ACTIVO';

-- S02 Socios por apellido: Directorio ordenado alfabéticamente.
SELECT id_socio, nombre, apellido_paterno, apellido_materno
FROM socio
ORDER BY apellido_paterno, apellido_materno, nombre;

-- S03 Planes caros: Tipos de membresía con precio mayor a 500.
SELECT nombre, duracion_dias, precio
FROM tipo_membresia
WHERE precio > 500;

-- S04 Entrenadores activos: Instructores disponibles y su especialidad.
SELECT id_entrenador, nombre, apellido_paterno, especialidad
FROM entrenador
WHERE estatus = 'ACTIVO';

-- S05 Total de socios: Cuenta todos los socios registrados.
SELECT COUNT(*) AS total_socios FROM socio;

-- S06 Socios registrados en 2025: Uso de BETWEEN con fechas.
SELECT id_socio, nombre, fecha_registro
FROM socio
WHERE fecha_registro BETWEEN '2025-01-01' AND '2025-12-31';

-- S07 Nombres que inician con A: Búsqueda con LIKE.
SELECT nombre, apellido_paterno FROM socio WHERE nombre LIKE 'A%';

-- S08 Precio promedio de planes: Función de agregación AVG.
SELECT ROUND(AVG(precio), 2) AS precio_promedio FROM tipo_membresia;

-- S09 Pagos mayores a 1000: Cobros de monto alto.
SELECT id_pago, monto, metodo_pago, fecha_pago
FROM pago
WHERE monto > 1000;

-- S10 Pagos en efectivo: Más recientes primero.
SELECT * FROM pago
WHERE metodo_pago = 'EFECTIVO'
ORDER BY fecha_pago DESC;

-- S11 Ingresos totales: Suma de todos los pagos.
SELECT SUM(monto) AS ingresos_totales FROM pago;

-- S12 Membresías vencidas: Registros con estatus VENCIDA.
SELECT id_membresia, id_socio, fecha_fin
FROM membresia
WHERE estatus = 'VENCIDA';

-- S13 Clases avanzadas: Clases de nivel AVANZADO.
SELECT nombre, duracion_min FROM clase WHERE nivel = 'AVANZADO';

-- S14 Salas grandes: Salas con capacidad de 20 o más, de mayor a menor.
SELECT nombre, capacidad
FROM sala
WHERE capacidad >= 20
ORDER BY capacidad DESC;

-- S15 Equipo en mantenimiento: Aparatos fuera de servicio temporal.
SELECT id_equipo, nombre, marca FROM equipo WHERE estado = 'MANTENIMIENTO';

-- S16 Equipo costoso: Equipo con costo superior a 20,000.
SELECT nombre, costo
FROM equipo
WHERE costo > 20000
ORDER BY costo DESC;

-- S17 Socios por sexo: Agrupación con GROUP BY.
SELECT sexo, COUNT(*) AS total FROM socio GROUP BY sexo;

-- S18 Empleados por puesto: Cantidad de empleados de cada puesto.
SELECT puesto, COUNT(*) AS total FROM empleado GROUP BY puesto;

-- S19 Salario máximo y mínimo: Extremos de la nómina.
SELECT MAX(salario) AS salario_maximo,
       MIN(salario) AS salario_minimo
FROM empleado;

-- S20 Tres planes más caros: Uso de TOP.
SELECT TOP 3 nombre, precio
FROM tipo_membresia
ORDER BY precio DESC;

-- S21 Reservaciones canceladas: Reservas con estatus CANCELADA.
SELECT * FROM reservacion WHERE estatus = 'CANCELADA';

-- S22 Visitas sin salida: Socios que siguen dentro (fecha_salida nula).
SELECT id_asistencia, id_socio, fecha_entrada
FROM asistencia
WHERE fecha_salida IS NULL;

-- S23 Ejercicios de piernas: Filtro por grupo muscular.
SELECT nombre, descripcion
FROM ejercicio
WHERE grupo_muscular = 'Piernas';

-- S24 Horarios de sucursales: Apertura y cierre ordenados por nombre.
SELECT nombre, hora_apertura, hora_cierre
FROM sucursal
ORDER BY nombre;

-- S25 Socios menores de 30 años: Cálculo de la edad exacta con DATEDIFF.
SELECT nombre, apellido_paterno,
       DATEDIFF(YEAR, fecha_nacimiento, GETDATE())
         - CASE WHEN DATEADD(YEAR, DATEDIFF(YEAR, fecha_nacimiento, GETDATE()),
                             fecha_nacimiento) > GETDATE()
                THEN 1 ELSE 0 END AS edad
FROM socio
WHERE fecha_nacimiento > DATEADD(YEAR, -30, GETDATE())
ORDER BY edad;

-- ===================== CONSULTAS MULTITABLA =====================
-- M01 Salas y su sucursal: JOIN de dos tablas (R2).
SELECT sa.id_sala, sa.nombre AS sala, sa.capacidad,
       su.nombre AS sucursal
FROM sala sa
JOIN sucursal su ON su.id_sucursal = sa.id_sucursal;

-- M02 Membresías vigentes: Socio, plan y fechas de las membresías vigentes.
SELECT CONCAT(s.nombre, ' ', s.apellido_paterno) AS socio,
       t.nombre AS [plan], m.fecha_inicio, m.fecha_fin
FROM membresia m
JOIN socio s ON s.id_socio = m.id_socio
JOIN tipo_membresia t ON t.id_tipo_membresia = m.id_tipo_membresia
WHERE m.estatus = 'VIGENTE';

-- M03 Detalle de pagos: Pago con socio y plan (4 tablas).
SELECT p.id_pago, CONCAT(s.nombre, ' ', s.apellido_paterno) AS socio,
       t.nombre AS [plan], p.monto, p.metodo_pago, p.fecha_pago
FROM pago p
JOIN membresia m ON m.id_membresia = p.id_membresia
JOIN socio s ON s.id_socio = m.id_socio
JOIN tipo_membresia t ON t.id_tipo_membresia = m.id_tipo_membresia;

-- M04 Empleados por sucursal: Plantilla con su sede.
SELECT e.nombre, e.apellido_paterno, e.puesto, su.nombre AS sucursal
FROM empleado e
JOIN sucursal su ON su.id_sucursal = e.id_sucursal
ORDER BY su.nombre, e.puesto;

-- M05 Clases que imparte cada entrenador: LEFT JOIN y conteo.
SELECT CONCAT(en.nombre, ' ', en.apellido_paterno) AS entrenador,
       en.especialidad, COUNT(h.id_horario) AS clases_semanales
FROM entrenador en
LEFT JOIN horario_clase h ON h.id_entrenador = en.id_entrenador
GROUP BY en.id_entrenador, en.nombre, en.apellido_paterno, en.especialidad;

-- M06 Horario semanal de clases: Clase, entrenador, sala y sucursal (5 tablas).
SELECT c.nombre AS clase, h.dia_semana, h.hora_inicio, h.hora_fin,
       CONCAT(en.nombre, ' ', en.apellido_paterno) AS entrenador,
       sa.nombre AS sala, su.nombre AS sucursal
FROM horario_clase h
JOIN clase c ON c.id_clase = h.id_clase
JOIN entrenador en ON en.id_entrenador = h.id_entrenador
JOIN sala sa ON sa.id_sala = h.id_sala
JOIN sucursal su ON su.id_sucursal = sa.id_sucursal
ORDER BY h.dia_semana, h.hora_inicio;

-- M07 Reservaciones con socio y clase: Reservas con detalle.
SELECT r.id_reservacion, CONCAT(s.nombre, ' ', s.apellido_paterno) AS socio,
       c.nombre AS clase, r.fecha_clase, r.estatus
FROM reservacion r
JOIN socio s ON s.id_socio = r.id_socio
JOIN horario_clase h ON h.id_horario = r.id_horario
JOIN clase c ON c.id_clase = h.id_clase;

-- M08 Reservaciones activas por clase: LEFT JOIN para incluir clases sin reservas.
SELECT c.nombre AS clase, COUNT(r.id_reservacion) AS reservaciones
FROM clase c
LEFT JOIN horario_clase h ON h.id_clase = c.id_clase
LEFT JOIN reservacion r ON r.id_horario = h.id_horario
                       AND r.estatus <> 'CANCELADA'
GROUP BY c.id_clase, c.nombre;

-- M09 Ingresos por plan y método de pago: Agrupación por dos columnas.
SELECT t.nombre AS [plan], p.metodo_pago, SUM(p.monto) AS ingresos
FROM pago p
JOIN membresia m ON m.id_membresia = p.id_membresia
JOIN tipo_membresia t ON t.id_tipo_membresia = m.id_tipo_membresia
GROUP BY t.nombre, p.metodo_pago
ORDER BY t.nombre;

-- M10 Ingresos por tipo de membresía: Plan que más dinero genera.
SELECT t.nombre AS [plan], COUNT(*) AS ventas, SUM(p.monto) AS ingresos
FROM pago p
JOIN membresia m ON m.id_membresia = p.id_membresia
JOIN tipo_membresia t ON t.id_tipo_membresia = m.id_tipo_membresia
GROUP BY t.id_tipo_membresia, t.nombre
ORDER BY ingresos DESC;

-- M11 Socios sin membresía vigente: LEFT JOIN con IS NULL.
SELECT s.id_socio, s.nombre, s.apellido_paterno, s.telefono
FROM socio s
LEFT JOIN membresia m ON m.id_socio = s.id_socio AND m.estatus = 'VIGENTE'
WHERE m.id_membresia IS NULL;

-- M12 Socios que nunca han reservado: Candidatos para promoción de clases.
SELECT s.id_socio, s.nombre, s.apellido_paterno
FROM socio s
LEFT JOIN reservacion r ON r.id_socio = s.id_socio
WHERE r.id_reservacion IS NULL;

-- M13 Visitas por socio en noviembre 2026: Afluencia mensual.
SELECT CONCAT(s.nombre, ' ', s.apellido_paterno) AS socio, COUNT(*) AS visitas
FROM asistencia a
JOIN socio s ON s.id_socio = a.id_socio
WHERE YEAR(a.fecha_entrada) = 2026 AND MONTH(a.fecha_entrada) = 11
GROUP BY s.id_socio, s.nombre, s.apellido_paterno;

-- M14 Tiempo promedio de estancia por socio: Duración en minutos.
SELECT s.id_socio, CONCAT(s.nombre, ' ', s.apellido_paterno) AS socio,
       AVG(DATEDIFF(MINUTE, a.fecha_entrada, a.fecha_salida)) AS minutos
FROM asistencia a
JOIN socio s ON s.id_socio = a.id_socio
WHERE a.fecha_salida IS NOT NULL
GROUP BY s.id_socio, s.nombre, s.apellido_paterno;

-- M15 Rutinas por socio: Número de ejercicios de cada rutina.
SELECT r.nombre AS rutina, CONCAT(s.nombre, ' ', s.apellido_paterno) AS socio,
       r.fecha_inicio, r.fecha_fin, COUNT(re.id_rutina_ejercicio) AS ejercicios
FROM rutina r
JOIN socio s ON s.id_socio = r.id_socio
LEFT JOIN rutina_ejercicio re ON re.id_rutina = r.id_rutina
GROUP BY r.id_rutina, r.nombre, s.nombre, s.apellido_paterno,
         r.fecha_inicio, r.fecha_fin;

-- M16 Ejercicios de cada rutina: Detalle completo de las rutinas.
SELECT r.nombre AS rutina, ej.nombre AS ejercicio, ej.grupo_muscular,
       re.series, re.repeticiones, re.dia
FROM rutina_ejercicio re
JOIN rutina r ON r.id_rutina = re.id_rutina
JOIN ejercicio ej ON ej.id_ejercicio = re.id_ejercicio
ORDER BY r.id_rutina, re.dia;

-- M17 Socio más frecuente: Mayor número de visitas (TOP 1).
SELECT TOP 1 s.id_socio, CONCAT(s.nombre, ' ', s.apellido_paterno) AS socio,
       COUNT(*) AS visitas
FROM asistencia a
JOIN socio s ON s.id_socio = a.id_socio
GROUP BY s.id_socio, s.nombre, s.apellido_paterno
ORDER BY visitas DESC;

-- M18 Equipo por sala y sucursal: Inventario ubicado.
SELECT eq.nombre AS equipo, eq.marca, eq.estado,
       sa.nombre AS sala, su.nombre AS sucursal
FROM equipo eq
JOIN sala sa ON sa.id_sala = eq.id_sala
JOIN sucursal su ON su.id_sucursal = sa.id_sucursal;

-- M19 Costo acumulado de mantenimiento: Equipos con gasto mayor a 500 (HAVING).
SELECT eq.nombre AS equipo, COUNT(*) AS servicios, SUM(m.costo) AS costo_total
FROM mantenimiento_equipo m
JOIN equipo eq ON eq.id_equipo = m.id_equipo
GROUP BY eq.id_equipo, eq.nombre
HAVING SUM(m.costo) > 500;

-- M20 Membresías por vencer en 15 días: Lista para contactar a los socios.
SELECT CONCAT(s.nombre, ' ', s.apellido_paterno) AS socio, s.telefono,
       t.nombre AS [plan], m.fecha_fin
FROM membresia m
JOIN socio s ON s.id_socio = m.id_socio
JOIN tipo_membresia t ON t.id_tipo_membresia = m.id_tipo_membresia
WHERE m.estatus = 'VIGENTE'
  AND m.fecha_fin BETWEEN CAST(GETDATE() AS DATE)
                      AND DATEADD(DAY, 15, CAST(GETDATE() AS DATE));

-- M21 Cupo disponible por clase en una fecha: Cupo máximo menos reservas.
SELECT c.nombre AS clase, h.dia_semana, h.cupo_maximo,
       h.cupo_maximo - COUNT(r.id_reservacion) AS lugares_libres
FROM horario_clase h
JOIN clase c ON c.id_clase = h.id_clase
LEFT JOIN reservacion r ON r.id_horario = h.id_horario
     AND r.fecha_clase = '2026-11-16'
     AND r.estatus IN ('RESERVADA','ASISTIO')
GROUP BY h.id_horario, c.nombre, h.dia_semana, h.cupo_maximo;

-- M22 Socios atendidos por entrenador: Socios distintos que han reservado sus clases.
SELECT CONCAT(en.nombre, ' ', en.apellido_paterno) AS entrenador,
       COUNT(DISTINCT r.id_socio) AS socios
FROM entrenador en
LEFT JOIN horario_clase h ON h.id_entrenador = en.id_entrenador
LEFT JOIN reservacion r ON r.id_horario = h.id_horario
GROUP BY en.id_entrenador, en.nombre, en.apellido_paterno;

-- M23 Historial de mantenimiento con ubicación: Equipo, sala y sucursal (4 tablas).
SELECT eq.nombre AS equipo, m.fecha, m.descripcion, m.tecnico, m.costo,
       sa.nombre AS sala, su.nombre AS sucursal
FROM mantenimiento_equipo m
JOIN equipo eq ON eq.id_equipo = m.id_equipo
JOIN sala sa ON sa.id_sala = eq.id_sala
JOIN sucursal su ON su.id_sucursal = sa.id_sucursal
ORDER BY m.fecha DESC;

-- M24 Socios con gasto mayor al promedio: Subconsulta en HAVING.
SELECT s.id_socio, CONCAT(s.nombre, ' ', s.apellido_paterno) AS socio,
       SUM(p.monto) AS total_pagado
FROM socio s
JOIN membresia m ON m.id_socio = s.id_socio
JOIN pago p ON p.id_membresia = m.id_membresia
GROUP BY s.id_socio, s.nombre, s.apellido_paterno
HAVING SUM(p.monto) > (SELECT AVG(monto) FROM pago);

-- M25 Clases más reservadas por sucursal: Popularidad por sede (5 tablas).
SELECT su.nombre AS sucursal, c.nombre AS clase,
       COUNT(r.id_reservacion) AS reservaciones
FROM reservacion r
JOIN horario_clase h ON h.id_horario = r.id_horario
JOIN clase c ON c.id_clase = h.id_clase
JOIN sala sa ON sa.id_sala = h.id_sala
JOIN sucursal su ON su.id_sucursal = sa.id_sucursal
GROUP BY su.nombre, c.nombre
ORDER BY su.nombre, reservaciones DESC;

-- ===================== REPORTES POR INTERVALO DE FECHAS =====================
DECLARE @inicio DATE = '2026-01-01', @fin DATE = '2026-12-31';

-- Ingresos por tipo de membresía
SELECT t.nombre AS grupo, SUM(p.monto) AS valor
FROM pago p
JOIN membresia m ON m.id_membresia = p.id_membresia
JOIN tipo_membresia t ON t.id_tipo_membresia = m.id_tipo_membresia
WHERE CAST(p.fecha_pago AS DATE) BETWEEN @inicio AND @fin
GROUP BY t.nombre
ORDER BY valor DESC;

-- Ingresos por método de pago
SELECT p.metodo_pago AS grupo, SUM(p.monto) AS valor
FROM pago p
WHERE CAST(p.fecha_pago AS DATE) BETWEEN @inicio AND @fin
GROUP BY p.metodo_pago
ORDER BY valor DESC;

-- Ingresos por mes
SELECT FORMAT(p.fecha_pago, 'yyyy-MM') AS grupo, SUM(p.monto) AS valor
FROM pago p
WHERE CAST(p.fecha_pago AS DATE) BETWEEN @inicio AND @fin
GROUP BY FORMAT(p.fecha_pago, 'yyyy-MM')
ORDER BY grupo;

-- Visitas por socio
SELECT CONCAT(s.nombre, ' ', s.apellido_paterno) AS grupo, COUNT(*) AS valor
FROM asistencia a
JOIN socio s ON s.id_socio = a.id_socio
WHERE CAST(a.fecha_entrada AS DATE) BETWEEN @inicio AND @fin
GROUP BY s.id_socio, s.nombre, s.apellido_paterno
ORDER BY valor DESC;

-- Reservaciones por clase
SELECT c.nombre AS grupo, COUNT(*) AS valor
FROM reservacion r
JOIN horario_clase h ON h.id_horario = r.id_horario
JOIN clase c ON c.id_clase = h.id_clase
WHERE r.fecha_clase BETWEEN @inicio AND @fin
  AND r.estatus <> 'CANCELADA'
GROUP BY c.nombre
ORDER BY valor DESC;

GO
-- ===================== EJEMPLOS DE PROCEDIMIENTOS =====================
DECLARE @id_socio INT, @id_membresia INT, @id_reserva INT, @lugares INT;

EXEC sp_registrar_socio 'Mario', 'Lopez', 'Gil', '2002-05-10', 'M', '5598765432',
                        'mario@mail.com', @id_socio OUTPUT;
SELECT @id_socio AS id_socio;

EXEC sp_vender_membresia @id_socio, 2, 'TARJETA', @id_membresia OUTPUT;
EXEC sp_registrar_entrada @id_socio;
EXEC sp_reservar_clase @id_socio, 1, '2026-12-07', @id_reserva OUTPUT;   -- lunes
EXEC sp_cupo_disponible 1, '2026-12-07', @lugares OUTPUT;
SELECT @lugares AS lugares_libres;
EXEC sp_reporte_ingresos '2026-01-01', '2026-12-31';
EXEC sp_consultar_rutina 1;
GO
