-- =====================================================================
-- Sistema de Gestion para un Gimnasio - Microsoft SQL Server (T-SQL)
-- 17 tablas, 16 relaciones, datos de prueba y 25 procedimientos
-- Ejecutar completo en SQL Server Management Studio (F5).
-- =====================================================================

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;   -- requerido por los indices filtrados (UX_..._email)
GO
USE master;
GO
IF DB_ID(N'gimnasio') IS NOT NULL
BEGIN
   ALTER DATABASE gimnasio SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
   DROP DATABASE gimnasio;
END
GO
CREATE DATABASE gimnasio;
GO
USE gimnasio;
GO

-- ===================== TABLAS =====================
-- ===================== CATALOGOS SIN LLAVE FORANEA =====================
CREATE TABLE sucursal (
   id_sucursal   INT IDENTITY(1,1) PRIMARY KEY,
   nombre        NVARCHAR(60)  NOT NULL,
   direccion     NVARCHAR(120) NOT NULL,
   telefono      VARCHAR(15)   NULL,
   hora_apertura TIME(0) NOT NULL,
   hora_cierre   TIME(0) NOT NULL,
   CHECK (hora_cierre > hora_apertura)
);

GO

CREATE TABLE socio (
   id_socio         INT IDENTITY(1,1) PRIMARY KEY,
   nombre           NVARCHAR(50) NOT NULL,
   apellido_paterno NVARCHAR(50) NOT NULL,
   apellido_materno NVARCHAR(50) NULL,
   fecha_nacimiento DATE NOT NULL,
   sexo             CHAR(1) NOT NULL CHECK (sexo IN ('F','M','O')),
   telefono         VARCHAR(15) NULL,
   email            VARCHAR(80) NULL,
   fecha_registro   DATE NOT NULL DEFAULT (CAST(GETDATE() AS DATE)),
   estatus          VARCHAR(10) NOT NULL DEFAULT 'ACTIVO'
                    CHECK (estatus IN ('ACTIVO','INACTIVO','SUSPENDIDO'))
);
CREATE UNIQUE INDEX UX_socio_email ON socio(email) WHERE email IS NOT NULL;

GO

CREATE TABLE tipo_membresia (
   id_tipo_membresia INT IDENTITY(1,1) PRIMARY KEY,
   nombre            NVARCHAR(40) NOT NULL UNIQUE,
   duracion_dias     INT NOT NULL CHECK (duracion_dias > 0),
   precio            DECIMAL(10,2) NOT NULL CHECK (precio >= 0),
   incluye_clases    BIT NOT NULL DEFAULT 1
);

GO

CREATE TABLE entrenador (
   id_entrenador    INT IDENTITY(1,1) PRIMARY KEY,
   nombre           NVARCHAR(50) NOT NULL,
   apellido_paterno NVARCHAR(50) NOT NULL,
   apellido_materno NVARCHAR(50) NULL,
   telefono         VARCHAR(15) NULL,
   email            VARCHAR(80) NULL,
   especialidad     NVARCHAR(60) NOT NULL,
   certificacion    NVARCHAR(80) NULL,
   estatus          VARCHAR(8) NOT NULL DEFAULT 'ACTIVO'
                    CHECK (estatus IN ('ACTIVO','INACTIVO'))
);
CREATE UNIQUE INDEX UX_entrenador_email ON entrenador(email) WHERE email IS NOT NULL;

GO

CREATE TABLE clase (
   id_clase     INT IDENTITY(1,1) PRIMARY KEY,
   nombre       NVARCHAR(50) NOT NULL UNIQUE,
   descripcion  NVARCHAR(150) NULL,
   duracion_min INT NOT NULL CHECK (duracion_min > 0),
   nivel        VARCHAR(10) NOT NULL CHECK (nivel IN ('BASICO','INTERMEDIO','AVANZADO'))
);

GO

CREATE TABLE ejercicio (
   id_ejercicio   INT IDENTITY(1,1) PRIMARY KEY,
   nombre         NVARCHAR(60) NOT NULL UNIQUE,
   grupo_muscular NVARCHAR(30) NOT NULL,
   descripcion    NVARCHAR(150) NULL
);

GO

-- ===================== TABLAS CON LLAVE FORANEA =====================
-- R1
CREATE TABLE empleado (
   id_empleado        INT IDENTITY(1,1) PRIMARY KEY,
   nombre             NVARCHAR(50) NOT NULL,
   apellido_paterno   NVARCHAR(50) NOT NULL,
   apellido_materno   NVARCHAR(50) NULL,
   puesto             VARCHAR(13) NOT NULL
                      CHECK (puesto IN ('RECEPCIONISTA','ADMINISTRADOR','LIMPIEZA','MANTENIMIENTO')),
   salario            DECIMAL(10,2) NOT NULL CHECK (salario > 0),
   fecha_contratacion DATE NOT NULL,
   email              VARCHAR(80) NULL,
   id_sucursal        INT NOT NULL,
   FOREIGN KEY (id_sucursal) REFERENCES sucursal(id_sucursal)
);
CREATE UNIQUE INDEX UX_empleado_email ON empleado(email) WHERE email IS NOT NULL;

GO

-- R2
CREATE TABLE sala (
   id_sala     INT IDENTITY(1,1) PRIMARY KEY,
   id_sucursal INT NOT NULL,
   nombre      NVARCHAR(50) NOT NULL,
   capacidad   INT NOT NULL CHECK (capacidad > 0),
   FOREIGN KEY (id_sucursal) REFERENCES sucursal(id_sucursal)
);

GO

-- R3
CREATE TABLE equipo (
   id_equipo         INT IDENTITY(1,1) PRIMARY KEY,
   id_sala           INT NOT NULL,
   nombre            NVARCHAR(60) NOT NULL,
   marca             NVARCHAR(40) NULL,
   fecha_adquisicion DATE NOT NULL,
   costo             DECIMAL(10,2) NOT NULL CHECK (costo >= 0),
   estado            VARCHAR(13) NOT NULL DEFAULT 'OPERATIVO'
                     CHECK (estado IN ('OPERATIVO','MANTENIMIENTO','BAJA')),
   FOREIGN KEY (id_sala) REFERENCES sala(id_sala)
);

GO

-- R4
CREATE TABLE mantenimiento_equipo (
   id_mantenimiento INT IDENTITY(1,1) PRIMARY KEY,
   id_equipo        INT NOT NULL,
   fecha            DATE NOT NULL,
   descripcion      NVARCHAR(150) NOT NULL,
   tecnico          NVARCHAR(80)  NOT NULL,
   costo            DECIMAL(10,2) NOT NULL CHECK (costo >= 0),
   FOREIGN KEY (id_equipo) REFERENCES equipo(id_equipo)
);

GO

-- R5, R6, R7
CREATE TABLE horario_clase (
   id_horario    INT IDENTITY(1,1) PRIMARY KEY,
   id_clase      INT NOT NULL,
   id_entrenador INT NOT NULL,
   id_sala       INT NOT NULL,
   dia_semana    VARCHAR(9) NOT NULL CHECK (dia_semana IN
                 ('LUNES','MARTES','MIERCOLES','JUEVES','VIERNES','SABADO','DOMINGO')),
   hora_inicio   TIME(0) NOT NULL,
   hora_fin      TIME(0) NOT NULL,
   cupo_maximo   INT NOT NULL CHECK (cupo_maximo > 0),
   FOREIGN KEY (id_clase)      REFERENCES clase(id_clase),
   FOREIGN KEY (id_entrenador) REFERENCES entrenador(id_entrenador),
   FOREIGN KEY (id_sala)       REFERENCES sala(id_sala),
   CHECK (hora_fin > hora_inicio)
);

GO

-- R8, R9
CREATE TABLE membresia (
   id_membresia      INT IDENTITY(1,1) PRIMARY KEY,
   id_socio          INT NOT NULL,
   id_tipo_membresia INT NOT NULL,
   fecha_inicio      DATE NOT NULL,
   fecha_fin         DATE NOT NULL,
   estatus           VARCHAR(9) NOT NULL DEFAULT 'VIGENTE'
                     CHECK (estatus IN ('VIGENTE','VENCIDA','CANCELADA')),
   FOREIGN KEY (id_socio)          REFERENCES socio(id_socio),
   FOREIGN KEY (id_tipo_membresia) REFERENCES tipo_membresia(id_tipo_membresia),
   CHECK (fecha_fin >= fecha_inicio)
);

GO

-- R10
CREATE TABLE pago (
   id_pago      INT IDENTITY(1,1) PRIMARY KEY,
   id_membresia INT NOT NULL,
   monto        DECIMAL(10,2) NOT NULL CHECK (monto > 0),
   metodo_pago  VARCHAR(13) NOT NULL
                CHECK (metodo_pago IN ('EFECTIVO','TARJETA','TRANSFERENCIA')),
   fecha_pago   DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),
   FOREIGN KEY (id_membresia) REFERENCES membresia(id_membresia)
);

GO

-- R11, R12
CREATE TABLE reservacion (
   id_reservacion    INT IDENTITY(1,1) PRIMARY KEY,
   id_socio          INT NOT NULL,
   id_horario        INT NOT NULL,
   fecha_clase       DATE NOT NULL,
   fecha_reservacion DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),
   estatus           VARCHAR(10) NOT NULL DEFAULT 'RESERVADA'
                     CHECK (estatus IN ('RESERVADA','ASISTIO','CANCELADA','NO_ASISTIO')),
   FOREIGN KEY (id_socio)   REFERENCES socio(id_socio),
   FOREIGN KEY (id_horario) REFERENCES horario_clase(id_horario)
);

GO

-- R13
CREATE TABLE asistencia (
   id_asistencia INT IDENTITY(1,1) PRIMARY KEY,
   id_socio      INT NOT NULL,
   fecha_entrada DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),
   fecha_salida  DATETIME2(0) NULL,
   FOREIGN KEY (id_socio) REFERENCES socio(id_socio),
   CHECK (fecha_salida IS NULL OR fecha_salida > fecha_entrada)
);

GO

-- R14
CREATE TABLE rutina (
   id_rutina    INT IDENTITY(1,1) PRIMARY KEY,
   id_socio     INT NOT NULL,
   nombre       NVARCHAR(60) NOT NULL,
   objetivo     NVARCHAR(100) NULL,
   fecha_inicio DATE NOT NULL,
   fecha_fin    DATE NOT NULL,
   FOREIGN KEY (id_socio) REFERENCES socio(id_socio),
   CHECK (fecha_fin > fecha_inicio)
);

GO

-- R15, R16
CREATE TABLE rutina_ejercicio (
   id_rutina_ejercicio INT IDENTITY(1,1) PRIMARY KEY,
   id_rutina           INT NOT NULL,
   id_ejercicio        INT NOT NULL,
   series              INT NOT NULL CHECK (series > 0),
   repeticiones        INT NOT NULL CHECK (repeticiones > 0),
   dia                 VARCHAR(9) NOT NULL CHECK (dia IN
                       ('LUNES','MARTES','MIERCOLES','JUEVES','VIERNES','SABADO','DOMINGO')),
   FOREIGN KEY (id_rutina)    REFERENCES rutina(id_rutina) ON DELETE CASCADE,
   FOREIGN KEY (id_ejercicio) REFERENCES ejercicio(id_ejercicio)
);
GO

-- ===================== DATOS DE PRUEBA =====================
INSERT INTO sucursal (nombre, direccion, telefono, hora_apertura, hora_cierre) VALUES
('Gym Zacatenco','Av. Wilfrido Massieu 100, GAM, CDMX','5551230001','06:00','22:00'),
('Gym Iztacalco','Av. Te 950, Iztacalco, CDMX','5551230002','06:00','21:00');

INSERT INTO tipo_membresia (nombre, duracion_dias, precio, incluye_clases) VALUES
('Mensual',30,299.00,1), ('Trimestral',90,799.00,1),
('Semestral',180,1399.00,1), ('Anual',365,2499.00,1),
('Pase libre sin clases',30,199.00,0);

INSERT INTO empleado (nombre, apellido_paterno, apellido_materno, puesto, salario,
                      fecha_contratacion, email, id_sucursal) VALUES
('Laura','Mendoza','Ruiz','ADMINISTRADOR',18000,'2022-01-10','laura@gym.mx',1),
('Carlos','Ortega','Lima','RECEPCIONISTA',9500,'2023-03-01','carlos@gym.mx',1),
('Marta','Cruz','Vega','RECEPCIONISTA',9500,'2024-02-12','marta@gym.mx',2),
('Raul','Gomez','Paz','MANTENIMIENTO',10500,'2023-07-03','raul@gym.mx',2);

INSERT INTO entrenador (nombre, apellido_paterno, apellido_materno, telefono, email,
                        especialidad, certificacion) VALUES
('Diana','Salas','Perez','5540001111','diana@gym.mx','Funcional y HIIT','NSCA-CPT'),
('Jorge','Ibarra','Soto','5540002222','jorge@gym.mx','Fuerza e hipertrofia','ACE Personal Trainer');

INSERT INTO socio (nombre, apellido_paterno, apellido_materno, fecha_nacimiento, sexo,
                   telefono, email, fecha_registro, estatus) VALUES
('Ana','Garcia','Lopez','1998-04-12','F','5512345601','ana@mail.com','2025-01-15','ACTIVO'),
('Luis','Martinez','Soto','1995-09-30','M','5512345602','luis@mail.com','2025-02-03','ACTIVO'),
('Sofia','Hernandez','Cruz','2001-12-05','F','5512345603','sofia@mail.com','2025-03-20','ACTIVO'),
('Pedro','Ramirez','Diaz','1988-07-22','M','5512345604','pedro@mail.com','2024-11-10','INACTIVO'),
('Valeria','Torres','Nunez','2000-02-18','F','5512345605','vale@mail.com','2025-06-01','ACTIVO');

INSERT INTO membresia (id_socio, id_tipo_membresia, fecha_inicio, fecha_fin, estatus) VALUES
(1,2,'2026-09-01','2026-11-30','VIGENTE'), (2,1,'2026-10-20','2026-11-19','VIGENTE'),
(3,4,'2026-03-20','2027-03-20','VIGENTE'), (4,1,'2026-04-01','2026-05-01','VENCIDA'),
(5,3,'2026-08-01','2027-01-28','VIGENTE');

INSERT INTO pago (id_membresia, monto, metodo_pago, fecha_pago) VALUES
(1,799.00,'TARJETA','2026-09-01 10:15:00'),
(2,299.00,'EFECTIVO','2026-10-20 18:30:00'),
(3,2499.00,'TRANSFERENCIA','2026-03-20 12:00:00'),
(4,299.00,'EFECTIVO','2026-04-01 09:00:00'),
(5,1399.00,'TARJETA','2026-08-01 17:45:00');

INSERT INTO clase (nombre, descripcion, duracion_min, nivel) VALUES
('Spinning','Ciclismo indoor de alta intensidad',45,'INTERMEDIO'),
('Yoga','Flexibilidad y respiracion',60,'BASICO'),
('CrossFit','Entrenamiento funcional de alta intensidad',60,'AVANZADO');

INSERT INTO sala (id_sucursal, nombre, capacidad) VALUES
(1,'Sala Cycling',20), (1,'Sala Mente y Cuerpo',25), (2,'Sala Funcional',15);

INSERT INTO horario_clase (id_clase, id_entrenador, id_sala, dia_semana,
                           hora_inicio, hora_fin, cupo_maximo) VALUES
(1,1,1,'LUNES','07:00','07:45',20), (2,1,2,'MIERCOLES','18:00','19:00',25),
(3,2,3,'VIERNES','19:00','20:00',15);

INSERT INTO reservacion (id_socio, id_horario, fecha_clase, estatus) VALUES
(1,1,'2026-11-16','RESERVADA'), (2,1,'2026-11-09','ASISTIO'),
(1,2,'2026-11-11','ASISTIO'), (3,3,'2026-11-13','ASISTIO'),
(5,2,'2026-11-18','CANCELADA');

INSERT INTO asistencia (id_socio, fecha_entrada, fecha_salida) VALUES
(1,'2026-11-09 07:00:00','2026-11-09 08:30:00'),
(2,'2026-11-09 07:00:00','2026-11-09 08:15:00'),
(1,'2026-11-11 18:00:00','2026-11-11 19:30:00'),
(3,'2026-11-13 19:00:00','2026-11-13 20:20:00'),
(5,'2026-11-12 06:30:00',NULL);

INSERT INTO equipo (id_sala, nombre, marca, fecha_adquisicion, costo, estado) VALUES
(1,'Bicicleta spinning A','Keiser','2024-01-10',18500,'OPERATIVO'),
(1,'Bicicleta spinning B','Keiser','2024-01-10',18500,'MANTENIMIENTO'),
(3,'Rack de sentadillas','Rogue','2023-06-05',22000,'OPERATIVO');

INSERT INTO mantenimiento_equipo (id_equipo, fecha, descripcion, tecnico, costo) VALUES
(2,'2026-11-05','Cambio de banda y ajuste de pedales','Servicio Keiser Mexico',850.00),
(3,'2026-09-15','Revision de soportes y pintura','Taller FitRepair',400.00);

INSERT INTO ejercicio (nombre, grupo_muscular, descripcion) VALUES
('Sentadilla','Piernas','Flexion de rodilla con barra'),
('Press de banca','Pecho','Empuje horizontal con barra'),
('Peso muerto','Espalda','Levantamiento desde el suelo'),
('Plancha abdominal','Core','Isometrico en antebrazos');

INSERT INTO rutina (id_socio, nombre, objetivo, fecha_inicio, fecha_fin) VALUES
(1,'Rutina tonificacion','Tonificar y mejorar condicion','2026-09-05','2026-12-05'),
(3,'Rutina fuerza','Ganar masa muscular','2026-03-25','2026-09-25');

INSERT INTO rutina_ejercicio (id_rutina, id_ejercicio, series, repeticiones, dia) VALUES
(1,1,4,12,'LUNES'), (1,4,3,45,'LUNES'), (2,2,5,5,'MARTES'), (2,3,4,6,'JUEVES');
GO

-- ===================== PROCEDIMIENTOS ALMACENADOS =====================
-- SP01 sp_registrar_socio: Da de alta un socio; exige edad mínima de 12 años y devuelve su id.
CREATE PROCEDURE sp_registrar_socio
  @p_nombre NVARCHAR(50), @p_ap_pat NVARCHAR(50), @p_ap_mat NVARCHAR(50),
  @p_fecha_nac DATE, @p_sexo CHAR(1), @p_telefono VARCHAR(15),
  @p_email VARCHAR(80), @p_id_socio INT OUTPUT
AS
BEGIN
  SET NOCOUNT ON;
  IF DATEADD(YEAR, 12, @p_fecha_nac) > CAST(GETDATE() AS DATE)
    THROW 50001, 'Edad minima de inscripcion: 12', 1;
  INSERT INTO socio (nombre, apellido_paterno, apellido_materno, fecha_nacimiento,
                     sexo, telefono, email)
  VALUES (@p_nombre, @p_ap_pat, @p_ap_mat, @p_fecha_nac, @p_sexo, @p_telefono, @p_email);
  SET @p_id_socio = SCOPE_IDENTITY();
END;
GO

-- SP02 sp_actualizar_contacto_socio: Cambia teléfono y correo de un socio existente.
CREATE PROCEDURE sp_actualizar_contacto_socio
  @p_id_socio INT, @p_telefono VARCHAR(15), @p_email VARCHAR(80)
AS
BEGIN
  SET NOCOUNT ON;
  IF NOT EXISTS (SELECT 1 FROM socio WHERE id_socio = @p_id_socio)
    THROW 50001, 'Socio no encontrado', 1;
  UPDATE socio SET telefono = @p_telefono, email = @p_email
  WHERE id_socio = @p_id_socio;
END;
GO

-- SP03 sp_cambiar_estatus_socio: Cambia el estatus a ACTIVO, INACTIVO o SUSPENDIDO.
CREATE PROCEDURE sp_cambiar_estatus_socio
  @p_id_socio INT, @p_estatus VARCHAR(10)
AS
BEGIN
  SET NOCOUNT ON;
  IF @p_estatus NOT IN ('ACTIVO','INACTIVO','SUSPENDIDO')
    THROW 50001, 'Estatus invalido', 1;
  IF NOT EXISTS (SELECT 1 FROM socio WHERE id_socio = @p_id_socio)
    THROW 50001, 'Socio no encontrado', 1;
  UPDATE socio SET estatus = @p_estatus WHERE id_socio = @p_id_socio;
END;
GO

-- SP04 sp_dar_baja_socio: Inactiva al socio, cancela su membresía vigente y sus reservas futuras en una transacción (baja lógica).
CREATE PROCEDURE sp_dar_baja_socio
  @p_id_socio INT
AS
BEGIN
  SET NOCOUNT ON;
  BEGIN TRY
    BEGIN TRANSACTION;
      UPDATE socio SET estatus = 'INACTIVO' WHERE id_socio = @p_id_socio;
      UPDATE membresia SET estatus = 'CANCELADA'
        WHERE id_socio = @p_id_socio AND estatus = 'VIGENTE';
      UPDATE reservacion SET estatus = 'CANCELADA'
        WHERE id_socio = @p_id_socio AND estatus = 'RESERVADA'
          AND fecha_clase >= CAST(GETDATE() AS DATE);
    COMMIT TRANSACTION;
  END TRY
  BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    THROW;
  END CATCH;
END;
GO

-- SP05 sp_vender_membresia: Crea la membresía con fechas calculadas según el plan y registra el pago, todo en una transacción.
CREATE PROCEDURE sp_vender_membresia
  @p_id_socio INT, @p_id_tipo INT, @p_metodo VARCHAR(13),
  @p_id_membresia INT OUTPUT
AS
BEGIN
  SET NOCOUNT ON;
  DECLARE @v_dias INT, @v_precio DECIMAL(10,2), @hoy DATE = CAST(GETDATE() AS DATE);
  IF NOT EXISTS (SELECT 1 FROM socio
                 WHERE id_socio = @p_id_socio AND estatus = 'ACTIVO')
    THROW 50001, 'Socio inexistente o no activo', 1;
  SELECT @v_dias = duracion_dias, @v_precio = precio
  FROM tipo_membresia WHERE id_tipo_membresia = @p_id_tipo;
  IF @v_dias IS NULL
    THROW 50001, 'Tipo de membresia inexistente', 1;
  BEGIN TRY
    BEGIN TRANSACTION;
      INSERT INTO membresia (id_socio, id_tipo_membresia, fecha_inicio, fecha_fin)
      VALUES (@p_id_socio, @p_id_tipo, @hoy, DATEADD(DAY, @v_dias, @hoy));
      SET @p_id_membresia = SCOPE_IDENTITY();
      INSERT INTO pago (id_membresia, monto, metodo_pago)
      VALUES (@p_id_membresia, @v_precio, @p_metodo);
    COMMIT TRANSACTION;
  END TRY
  BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    THROW;
  END CATCH;
END;
GO

-- SP06 sp_renovar_membresia: Extiende la membresía desde su fecha de fin (o desde hoy si ya venció) y cobra la renovación.
CREATE PROCEDURE sp_renovar_membresia
  @p_id_membresia INT, @p_metodo VARCHAR(13)
AS
BEGIN
  SET NOCOUNT ON;
  DECLARE @v_fin DATE, @v_dias INT, @v_precio DECIMAL(10,2),
          @hoy DATE = CAST(GETDATE() AS DATE);
  SELECT @v_fin = m.fecha_fin, @v_dias = t.duracion_dias, @v_precio = t.precio
  FROM membresia m
  JOIN tipo_membresia t ON t.id_tipo_membresia = m.id_tipo_membresia
  WHERE m.id_membresia = @p_id_membresia AND m.estatus <> 'CANCELADA';
  IF @v_fin IS NULL
    THROW 50001, 'Membresia inexistente o cancelada', 1;
  BEGIN TRY
    BEGIN TRANSACTION;
      UPDATE membresia
      SET fecha_fin = DATEADD(DAY, @v_dias,
                      CASE WHEN @v_fin > @hoy THEN @v_fin ELSE @hoy END),
          estatus = 'VIGENTE'
      WHERE id_membresia = @p_id_membresia;
      INSERT INTO pago (id_membresia, monto, metodo_pago)
      VALUES (@p_id_membresia, @v_precio, @p_metodo);
    COMMIT TRANSACTION;
  END TRY
  BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    THROW;
  END CATCH;
END;
GO

-- SP07 sp_cancelar_membresia: Cancela una membresía vigente.
CREATE PROCEDURE sp_cancelar_membresia
  @p_id_membresia INT
AS
BEGIN
  SET NOCOUNT ON;
  IF NOT EXISTS (SELECT 1 FROM membresia
                 WHERE id_membresia = @p_id_membresia AND estatus = 'VIGENTE')
    THROW 50001, 'No existe una membresia vigente', 1;
  UPDATE membresia SET estatus = 'CANCELADA' WHERE id_membresia = @p_id_membresia;
END;
GO

-- SP08 sp_vencer_membresias: Marca como VENCIDAS las membresías cuya fecha de fin ya pasó (se puede programar con un trabajo del Agente SQL Server).
CREATE PROCEDURE sp_vencer_membresias
AS
BEGIN
  SET NOCOUNT ON;
  UPDATE membresia SET estatus = 'VENCIDA'
  WHERE estatus = 'VIGENTE' AND fecha_fin < CAST(GETDATE() AS DATE);
  SELECT @@ROWCOUNT AS membresias_vencidas;
END;
GO

-- SP09 sp_reporte_ingresos: Resume pagos por método dentro de un periodo, con total general (ROLLUP).
CREATE PROCEDURE sp_reporte_ingresos
  @p_inicio DATE, @p_fin DATE
AS
BEGIN
  SET NOCOUNT ON;
  SELECT ISNULL(metodo_pago, 'TOTAL') AS metodo_pago,
         COUNT(*) AS pagos, SUM(monto) AS total
  FROM pago
  WHERE CAST(fecha_pago AS DATE) BETWEEN @p_inicio AND @p_fin
  GROUP BY ROLLUP(metodo_pago);
END;
GO

-- SP10 sp_finalizar_mantenimiento: Regresa un equipo a estado OPERATIVO.
CREATE PROCEDURE sp_finalizar_mantenimiento
  @p_id_equipo INT
AS
BEGIN
  SET NOCOUNT ON;
  IF NOT EXISTS (SELECT 1 FROM equipo
                 WHERE id_equipo = @p_id_equipo AND estado = 'MANTENIMIENTO')
    THROW 50001, 'El equipo no esta en mantenimiento', 1;
  UPDATE equipo SET estado = 'OPERATIVO' WHERE id_equipo = @p_id_equipo;
END;
GO

-- SP11 sp_registrar_mantenimiento: Registra un servicio técnico (con el técnico que lo realizó) y marca el equipo en MANTENIMIENTO.
CREATE PROCEDURE sp_registrar_mantenimiento
  @p_id_equipo INT, @p_descripcion NVARCHAR(150),
  @p_tecnico NVARCHAR(80), @p_costo DECIMAL(10,2)
AS
BEGIN
  SET NOCOUNT ON;
  BEGIN TRY
    BEGIN TRANSACTION;
      INSERT INTO mantenimiento_equipo (id_equipo, fecha, descripcion, tecnico, costo)
      VALUES (@p_id_equipo, CAST(GETDATE() AS DATE), @p_descripcion, @p_tecnico, @p_costo);
      UPDATE equipo SET estado = 'MANTENIMIENTO' WHERE id_equipo = @p_id_equipo;
    COMMIT TRANSACTION;
  END TRY
  BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    THROW;
  END CATCH;
END;
GO

-- SP12 sp_registrar_entrada: Registra la entrada si el socio tiene membresía vigente y no tiene otra entrada abierta.
CREATE PROCEDURE sp_registrar_entrada
  @p_id_socio INT
AS
BEGIN
  SET NOCOUNT ON;
  IF NOT EXISTS (SELECT 1 FROM membresia
                 WHERE id_socio = @p_id_socio AND estatus = 'VIGENTE'
                   AND CAST(GETDATE() AS DATE) BETWEEN fecha_inicio AND fecha_fin)
    THROW 50001, 'Socio sin membresia vigente', 1;
  IF EXISTS (SELECT 1 FROM asistencia
             WHERE id_socio = @p_id_socio AND fecha_salida IS NULL)
    THROW 50001, 'El socio ya tiene una entrada abierta', 1;
  INSERT INTO asistencia (id_socio) VALUES (@p_id_socio);
END;
GO

-- SP13 sp_registrar_salida: Cierra la última entrada abierta del socio.
CREATE PROCEDURE sp_registrar_salida
  @p_id_socio INT
AS
BEGIN
  SET NOCOUNT ON;
  DECLARE @v_id INT;
  SELECT TOP 1 @v_id = id_asistencia FROM asistencia
  WHERE id_socio = @p_id_socio AND fecha_salida IS NULL
  ORDER BY fecha_entrada DESC;
  IF @v_id IS NULL
    THROW 50001, 'No hay entrada abierta', 1;
  UPDATE asistencia SET fecha_salida = SYSDATETIME() WHERE id_asistencia = @v_id;
END;
GO

-- SP14 sp_historial_asistencia: Muestra las visitas de un socio en un rango de fechas con su duración.
CREATE PROCEDURE sp_historial_asistencia
  @p_id_socio INT, @p_inicio DATE, @p_fin DATE
AS
BEGIN
  SET NOCOUNT ON;
  SELECT a.fecha_entrada, a.fecha_salida,
         DATEDIFF(MINUTE, a.fecha_entrada, a.fecha_salida) AS minutos
  FROM asistencia a
  WHERE a.id_socio = @p_id_socio
    AND CAST(a.fecha_entrada AS DATE) BETWEEN @p_inicio AND @p_fin
  ORDER BY a.fecha_entrada DESC;
END;
GO

-- SP15 sp_reservar_clase: Valida fecha, día de la clase, membresía con clases incluidas, cupo y duplicados antes de reservar.
CREATE PROCEDURE sp_reservar_clase
  @p_id_socio INT, @p_id_horario INT, @p_fecha DATE, @p_id_reservacion INT OUTPUT
AS
BEGIN
  SET NOCOUNT ON;
  DECLARE @v_cupo INT, @v_dia VARCHAR(9), @v_ocupados INT, @v_dia_fecha VARCHAR(9);
  SELECT @v_cupo = cupo_maximo, @v_dia = dia_semana
  FROM horario_clase WHERE id_horario = @p_id_horario;
  IF @v_cupo IS NULL
    THROW 50001, 'Horario inexistente', 1;
  IF @p_fecha < CAST(GETDATE() AS DATE)
    THROW 50001, 'No se puede reservar en fecha pasada', 1;
  -- El 1 de enero de 1900 fue lunes: residuo 0 = LUNES (no depende de DATEFIRST)
  SET @v_dia_fecha = CHOOSE(DATEDIFF(DAY, '19000101', @p_fecha) % 7 + 1,
      'LUNES','MARTES','MIERCOLES','JUEVES','VIERNES','SABADO','DOMINGO');
  IF @v_dia <> @v_dia_fecha
    THROW 50001, 'La fecha no corresponde al dia de la clase', 1;
  IF NOT EXISTS (SELECT 1 FROM membresia m
                 JOIN tipo_membresia t ON t.id_tipo_membresia = m.id_tipo_membresia
                 WHERE m.id_socio = @p_id_socio AND m.estatus = 'VIGENTE'
                   AND t.incluye_clases = 1
                   AND @p_fecha BETWEEN m.fecha_inicio AND m.fecha_fin)
    THROW 50001, 'Sin membresia vigente con clases', 1;
  IF EXISTS (SELECT 1 FROM reservacion
             WHERE id_socio = @p_id_socio AND id_horario = @p_id_horario
               AND fecha_clase = @p_fecha AND estatus IN ('RESERVADA','ASISTIO'))
    THROW 50001, 'Ya existe una reservacion activa', 1;
  SELECT @v_ocupados = COUNT(*) FROM reservacion
  WHERE id_horario = @p_id_horario AND fecha_clase = @p_fecha
    AND estatus IN ('RESERVADA','ASISTIO');
  IF @v_ocupados >= @v_cupo
    THROW 50001, 'Clase sin cupo disponible', 1;
  INSERT INTO reservacion (id_socio, id_horario, fecha_clase)
  VALUES (@p_id_socio, @p_id_horario, @p_fecha);
  SET @p_id_reservacion = SCOPE_IDENTITY();
END;
GO

-- SP16 sp_cancelar_reservacion: Cancela una reservación que aún está en estatus RESERVADA.
CREATE PROCEDURE sp_cancelar_reservacion
  @p_id_reservacion INT
AS
BEGIN
  SET NOCOUNT ON;
  IF NOT EXISTS (SELECT 1 FROM reservacion
                 WHERE id_reservacion = @p_id_reservacion AND estatus = 'RESERVADA')
    THROW 50001, 'La reservacion no se puede cancelar', 1;
  UPDATE reservacion SET estatus = 'CANCELADA'
  WHERE id_reservacion = @p_id_reservacion;
END;
GO

-- SP17 sp_marcar_asistencia_clase: Marca como ASISTIO una reservación (uso del entrenador).
CREATE PROCEDURE sp_marcar_asistencia_clase
  @p_id_reservacion INT
AS
BEGIN
  SET NOCOUNT ON;
  IF NOT EXISTS (SELECT 1 FROM reservacion
                 WHERE id_reservacion = @p_id_reservacion AND estatus = 'RESERVADA')
    THROW 50001, 'Reservacion no valida para asistencia', 1;
  UPDATE reservacion SET estatus = 'ASISTIO'
  WHERE id_reservacion = @p_id_reservacion;
END;
GO

-- SP18 sp_cupo_disponible: Devuelve los lugares libres de un horario en una fecha concreta.
CREATE PROCEDURE sp_cupo_disponible
  @p_id_horario INT, @p_fecha DATE, @p_lugares INT OUTPUT
AS
BEGIN
  SET NOCOUNT ON;
  SELECT @p_lugares = h.cupo_maximo - COUNT(r.id_reservacion)
  FROM horario_clase h
  LEFT JOIN reservacion r ON r.id_horario = h.id_horario
       AND r.fecha_clase = @p_fecha AND r.estatus IN ('RESERVADA','ASISTIO')
  WHERE h.id_horario = @p_id_horario
  GROUP BY h.id_horario, h.cupo_maximo;
END;
GO

-- SP19 sp_agregar_horario_clase: Programa una clase validando cupo contra la sala y traslapes de sala o entrenador.
CREATE PROCEDURE sp_agregar_horario_clase
  @p_id_clase INT, @p_id_entrenador INT, @p_id_sala INT,
  @p_dia VARCHAR(9), @p_inicio TIME(0), @p_fin TIME(0), @p_cupo INT,
  @p_id_horario INT OUTPUT
AS
BEGIN
  SET NOCOUNT ON;
  DECLARE @v_capacidad INT;
  SELECT @v_capacidad = capacidad FROM sala WHERE id_sala = @p_id_sala;
  IF @v_capacidad IS NULL OR @p_cupo > @v_capacidad
    THROW 50001, 'Sala inexistente o cupo excede capacidad', 1;
  IF @p_fin <= @p_inicio
    THROW 50001, 'La hora de fin debe ser mayor al inicio', 1;
  IF EXISTS (SELECT 1 FROM horario_clase
             WHERE dia_semana = @p_dia
               AND (id_sala = @p_id_sala OR id_entrenador = @p_id_entrenador)
               AND @p_inicio < hora_fin AND @p_fin > hora_inicio)
    THROW 50001, 'Traslape de sala o entrenador', 1;
  INSERT INTO horario_clase (id_clase, id_entrenador, id_sala, dia_semana,
                             hora_inicio, hora_fin, cupo_maximo)
  VALUES (@p_id_clase, @p_id_entrenador, @p_id_sala, @p_dia, @p_inicio, @p_fin, @p_cupo);
  SET @p_id_horario = SCOPE_IDENTITY();
END;
GO

-- SP20 sp_contratar_empleado: Inserta un empleado con la fecha de hoy como contratación.
CREATE PROCEDURE sp_contratar_empleado
  @p_nombre NVARCHAR(50), @p_ap_pat NVARCHAR(50), @p_ap_mat NVARCHAR(50),
  @p_puesto VARCHAR(13), @p_salario DECIMAL(10,2), @p_email VARCHAR(80),
  @p_id_sucursal INT, @p_id_empleado INT OUTPUT
AS
BEGIN
  SET NOCOUNT ON;
  INSERT INTO empleado (nombre, apellido_paterno, apellido_materno, puesto,
                        salario, fecha_contratacion, email, id_sucursal)
  VALUES (@p_nombre, @p_ap_pat, @p_ap_mat, @p_puesto, @p_salario,
          CAST(GETDATE() AS DATE), @p_email, @p_id_sucursal);
  SET @p_id_empleado = SCOPE_IDENTITY();
END;
GO

-- SP21 sp_registrar_entrenador: Da de alta un entrenador; valida que el correo no esté repetido.
CREATE PROCEDURE sp_registrar_entrenador
  @p_nombre NVARCHAR(50), @p_ap_pat NVARCHAR(50), @p_ap_mat NVARCHAR(50),
  @p_telefono VARCHAR(15), @p_email VARCHAR(80),
  @p_especialidad NVARCHAR(60), @p_certificacion NVARCHAR(80),
  @p_id_entrenador INT OUTPUT
AS
BEGIN
  SET NOCOUNT ON;
  IF EXISTS (SELECT 1 FROM entrenador WHERE email = @p_email)
    THROW 50001, 'Ya existe un entrenador con ese correo', 1;
  INSERT INTO entrenador (nombre, apellido_paterno, apellido_materno, telefono,
                          email, especialidad, certificacion)
  VALUES (@p_nombre, @p_ap_pat, @p_ap_mat, @p_telefono, @p_email,
          @p_especialidad, @p_certificacion);
  SET @p_id_entrenador = SCOPE_IDENTITY();
END;
GO

-- SP22 sp_actualizar_salario: Aplica un aumento porcentual (0 a 50 %) al salario de un empleado.
CREATE PROCEDURE sp_actualizar_salario
  @p_id_empleado INT, @p_porcentaje DECIMAL(5,2)
AS
BEGIN
  SET NOCOUNT ON;
  IF @p_porcentaje < 0 OR @p_porcentaje > 50
    THROW 50001, 'El porcentaje debe estar entre 0 y 50', 1;
  IF NOT EXISTS (SELECT 1 FROM empleado WHERE id_empleado = @p_id_empleado)
    THROW 50001, 'Empleado no encontrado', 1;
  UPDATE empleado
  SET salario = ROUND(salario * (1 + @p_porcentaje / 100), 2)
  WHERE id_empleado = @p_id_empleado;
END;
GO

-- SP23 sp_crear_rutina: Crea una rutina para un socio activo y devuelve su id.
CREATE PROCEDURE sp_crear_rutina
  @p_id_socio INT, @p_nombre NVARCHAR(60), @p_objetivo NVARCHAR(100),
  @p_inicio DATE, @p_fin DATE, @p_id_rutina INT OUTPUT
AS
BEGIN
  SET NOCOUNT ON;
  IF @p_fin <= @p_inicio
    THROW 50001, 'La fecha de fin debe ser posterior', 1;
  IF NOT EXISTS (SELECT 1 FROM socio
                 WHERE id_socio = @p_id_socio AND estatus = 'ACTIVO')
    THROW 50001, 'Socio inexistente o no activo', 1;
  INSERT INTO rutina (id_socio, nombre, objetivo, fecha_inicio, fecha_fin)
  VALUES (@p_id_socio, @p_nombre, @p_objetivo, @p_inicio, @p_fin);
  SET @p_id_rutina = SCOPE_IDENTITY();
END;
GO

-- SP24 sp_agregar_ejercicio_rutina: Agrega un ejercicio con series y repeticiones a una rutina.
CREATE PROCEDURE sp_agregar_ejercicio_rutina
  @p_id_rutina INT, @p_id_ejercicio INT, @p_series INT,
  @p_repeticiones INT, @p_dia VARCHAR(9)
AS
BEGIN
  SET NOCOUNT ON;
  IF @p_series <= 0 OR @p_repeticiones <= 0
    THROW 50001, 'Series y repeticiones deben ser mayores a 0', 1;
  INSERT INTO rutina_ejercicio (id_rutina, id_ejercicio, series, repeticiones, dia)
  VALUES (@p_id_rutina, @p_id_ejercicio, @p_series, @p_repeticiones, @p_dia);
END;
GO

-- SP25 sp_consultar_rutina: Muestra el detalle de una rutina con sus ejercicios.
CREATE PROCEDURE sp_consultar_rutina
  @p_id_rutina INT
AS
BEGIN
  SET NOCOUNT ON;
  SELECT r.nombre AS rutina, CONCAT(s.nombre, ' ', s.apellido_paterno) AS socio,
         ej.nombre AS ejercicio, ej.grupo_muscular,
         re.series, re.repeticiones, re.dia
  FROM rutina r
  JOIN socio s ON s.id_socio = r.id_socio
  JOIN rutina_ejercicio re ON re.id_rutina = r.id_rutina
  JOIN ejercicio ej ON ej.id_ejercicio = re.id_ejercicio
  WHERE r.id_rutina = @p_id_rutina
  ORDER BY re.dia;
END;
GO
