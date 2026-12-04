-- =====================================================================
--  CDGM FUTSAL - Sistema de Gestión de Torneos
--  Base de datos completa (MySQL 8 / MariaDB - XAMPP)
--
--  Contenido:
--    1. Creación de la base de datos
--    2. Tablas (16)
--    3. Datos de ejemplo (los mismos que muestran las vistas JSP)
--    4. Vistas (tabla de posiciones, goleadores, etc.)
--    5. Triggers de auditoría
--
--  Cómo importarla:
--    - phpMyAdmin: Importar > seleccionar este archivo > Continuar
--    - Consola:    mysql -u root -p < database/cdgm_futsal.sql
--
--  Contraseña de TODOS los usuarios de ejemplo: Futsal2026*
--  (guardada como PBKDF2-SHA256, 120000 iteraciones, salt de 16 bytes,
--   en Base64 - el mismo formato que usa AutenticacionService.java)  
-- =====================================================================

SET NAMES utf8mb4;

DROP DATABASE IF EXISTS cdgm_futsal;
CREATE DATABASE cdgm_futsal
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;
USE cdgm_futsal;

SET FOREIGN_KEY_CHECKS = 0;

-- =====================================================================
-- 2. TABLAS
-- =====================================================================

-- ---------------------------------------------------------------------
-- 2.1 Roles del sistema
-- ---------------------------------------------------------------------
CREATE TABLE roles (
  id_rol        INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nom_rol       VARCHAR(30)  NOT NULL,
  desc_rol      VARCHAR(255) NULL,
  PRIMARY KEY (id_rol),
  UNIQUE KEY uq_roles_nombre (nom_rol)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 2.2 Usuarios (login, registro y módulo Usuarios)
-- ---------------------------------------------------------------------
CREATE TABLE usuarios (
  id_usuario       INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nom_usuario      VARCHAR(100) NOT NULL,
  correo_usuario   VARCHAR(150) NOT NULL,
  pass_usuario     VARCHAR(255) NOT NULL COMMENT 'Hash PBKDF2-SHA256 en Base64',
  salt_usuario     VARCHAR(64)  NOT NULL COMMENT 'Salt en Base64',
  documento        VARCHAR(20)  NULL,
  telefono         VARCHAR(20)  NULL,
  id_rol           INT UNSIGNED NOT NULL,
  estado_usuario   ENUM('Activo','Inactivo') NOT NULL DEFAULT 'Activo',
  fecha_registro   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  ultimo_acceso    DATETIME     NULL,
  PRIMARY KEY (id_usuario),
  UNIQUE KEY uq_usuarios_correo (correo_usuario),
  KEY idx_usuarios_rol (id_rol),
  CONSTRAINT fk_usuarios_rol FOREIGN KEY (id_rol)
    REFERENCES roles (id_rol) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 2.3 Tokens de recuperación de contraseña (¿Olvidé mi contraseña?)
-- ---------------------------------------------------------------------
CREATE TABLE tokens_recuperacion (
  id_token       INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_usuario     INT UNSIGNED NOT NULL,
  token_hash     CHAR(64)     NOT NULL COMMENT 'SHA-256 del token enviado por correo',
  fecha_creacion DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  fecha_expira   DATETIME     NOT NULL,
  usado          BOOLEAN      NOT NULL DEFAULT FALSE,
  PRIMARY KEY (id_token),
  UNIQUE KEY uq_tokens_hash (token_hash),
  CONSTRAINT fk_tokens_usuario FOREIGN KEY (id_usuario)
    REFERENCES usuarios (id_usuario) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 2.4 Canchas (módulo Partidos > Canchas)
-- ---------------------------------------------------------------------
CREATE TABLE canchas (
  id_cancha         INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nom_cancha        VARCHAR(100) NOT NULL,
  direccion_cancha  VARCHAR(200) NOT NULL,
  capacidad         INT UNSIGNED NOT NULL DEFAULT 0,
  tipo_superficie   ENUM('Sintética','Parqué','Cemento','Madera') NOT NULL,
  horario           VARCHAR(60)  NULL,
  estado_cancha     ENUM('Disponible','Ocupada','Mantenimiento','Inactiva') NOT NULL DEFAULT 'Disponible',
  PRIMARY KEY (id_cancha),
  UNIQUE KEY uq_canchas_nombre (nom_cancha)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 2.5 Equipos (módulo Equipos y Jugadores > Equipos)
-- ---------------------------------------------------------------------
CREATE TABLE equipos (
  id_equipo        INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nom_equipo       VARCHAR(100) NOT NULL,
  id_delegado      INT UNSIGNED NULL COMMENT 'Usuario responsable del equipo',
  id_cancha_sede   INT UNSIGNED NULL,
  categoria        ENUM('A','B','C') NOT NULL,
  color_uniforme   VARCHAR(50)  NULL,
  descripcion      TEXT         NULL,
  estado_equipo    ENUM('Activo','Inactivo') NOT NULL DEFAULT 'Activo',
  fecha_creacion   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_equipo),
  UNIQUE KEY uq_equipos_nombre (nom_equipo),
  CONSTRAINT fk_equipos_delegado FOREIGN KEY (id_delegado)
    REFERENCES usuarios (id_usuario) ON DELETE SET NULL,
  CONSTRAINT fk_equipos_sede FOREIGN KEY (id_cancha_sede)
    REFERENCES canchas (id_cancha) ON DELETE SET NULL
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 2.6 Jugadores (módulo Equipos y Jugadores > Jugadores)
-- ---------------------------------------------------------------------
CREATE TABLE jugadores (
  id_jugador        INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_usuario        INT UNSIGNED NULL COMMENT 'Cuenta del jugador, si tiene',
  nom_jugador       VARCHAR(100) NOT NULL,
  documento         VARCHAR(20)  NOT NULL,
  correo_jugador    VARCHAR(150) NULL,
  fecha_nacimiento  DATE         NULL,
  id_equipo         INT UNSIGNED NULL,
  posicion          ENUM('Portero','Defensa','Mediocampista','Delantero') NOT NULL,
  dorsal            TINYINT UNSIGNED NOT NULL,
  estado_jugador    ENUM('Activo','Lesionado','Sancionado','Inactivo') NOT NULL DEFAULT 'Activo',
  PRIMARY KEY (id_jugador),
  UNIQUE KEY uq_jugadores_documento (documento),
  UNIQUE KEY uq_jugadores_dorsal_equipo (id_equipo, dorsal),
  CONSTRAINT chk_jugadores_dorsal CHECK (dorsal BETWEEN 1 AND 99),
  CONSTRAINT fk_jugadores_usuario FOREIGN KEY (id_usuario)
    REFERENCES usuarios (id_usuario) ON DELETE SET NULL,
  CONSTRAINT fk_jugadores_equipo FOREIGN KEY (id_equipo)
    REFERENCES equipos (id_equipo) ON DELETE SET NULL
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 2.7 Árbitros (módulo Partidos > Árbitros)
-- ---------------------------------------------------------------------
CREATE TABLE arbitros (
  id_arbitro       INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_usuario       INT UNSIGNED NULL,
  nom_arbitro      VARCHAR(100) NOT NULL,
  documento        VARCHAR(20)  NOT NULL,
  correo_arbitro   VARCHAR(150) NULL,
  telefono         VARCHAR(20)  NULL,
  nivel            ENUM('Local','Regional','Nacional') NOT NULL DEFAULT 'Local',
  licencia         VARCHAR(30)  NULL,
  estado_arbitro   ENUM('Activo','Suspendido','Inactivo') NOT NULL DEFAULT 'Activo',
  PRIMARY KEY (id_arbitro),
  UNIQUE KEY uq_arbitros_documento (documento),
  CONSTRAINT fk_arbitros_usuario FOREIGN KEY (id_usuario)
    REFERENCES usuarios (id_usuario) ON DELETE SET NULL
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 2.8 Torneos (módulo Torneos e Inscripciones > Torneos)
-- ---------------------------------------------------------------------
CREATE TABLE torneos (
  id_torneo        INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nom_torneo       VARCHAR(100) NOT NULL,
  id_organizador   INT UNSIGNED NULL,
  formato_torneo   ENUM('Liga','Eliminación directa','Grupos + Eliminación') NOT NULL DEFAULT 'Liga',
  fecha_inicio     DATE         NULL,
  fecha_fin        DATE         NULL,
  cupo_maximo      TINYINT UNSIGNED NOT NULL DEFAULT 16,
  estado_torneo    ENUM('Planificado','Inscripciones','En curso','Finalizado','Cancelado') NOT NULL DEFAULT 'Planificado',
  reglamento       TEXT         NULL,
  PRIMARY KEY (id_torneo),
  UNIQUE KEY uq_torneos_nombre (nom_torneo),
  CONSTRAINT chk_torneos_fechas CHECK (fecha_fin IS NULL OR fecha_inicio IS NULL OR fecha_fin >= fecha_inicio),
  CONSTRAINT chk_torneos_cupo CHECK (cupo_maximo >= 2),
  CONSTRAINT fk_torneos_organizador FOREIGN KEY (id_organizador)
    REFERENCES usuarios (id_usuario) ON DELETE SET NULL
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 2.9 Inscripciones de equipos a torneos
-- ---------------------------------------------------------------------
CREATE TABLE inscripciones (
  id_inscripcion      INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_equipo           INT UNSIGNED NOT NULL,
  id_torneo           INT UNSIGNED NOT NULL,
  id_delegado         INT UNSIGNED NULL,
  fecha_solicitud     DATE          NOT NULL,
  monto_inscripcion   DECIMAL(12,2) NOT NULL DEFAULT 0,
  estado_inscripcion  ENUM('Pendiente','Aprobada','Rechazada') NOT NULL DEFAULT 'Pendiente',
  PRIMARY KEY (id_inscripcion),
  UNIQUE KEY uq_inscripciones_equipo_torneo (id_equipo, id_torneo),
  CONSTRAINT fk_inscripciones_equipo FOREIGN KEY (id_equipo)
    REFERENCES equipos (id_equipo) ON DELETE CASCADE,
  CONSTRAINT fk_inscripciones_torneo FOREIGN KEY (id_torneo)
    REFERENCES torneos (id_torneo) ON DELETE CASCADE,
  CONSTRAINT fk_inscripciones_delegado FOREIGN KEY (id_delegado)
    REFERENCES usuarios (id_usuario) ON DELETE SET NULL
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 2.10 Pagos de inscripción (módulo Pagos y Auditoría > Pagos)
-- ---------------------------------------------------------------------
CREATE TABLE pagos (
  id_pago         INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_inscripcion  INT UNSIGNED NOT NULL,
  monto_pago      DECIMAL(12,2) NOT NULL,
  metodo_pago     ENUM('PSE','Transferencia','Efectivo','Nequi','Daviplata') NOT NULL,
  comp_pago       VARCHAR(50)  NULL COMMENT 'Número de comprobante',
  fecha_pago      DATE         NOT NULL,
  estado_pago     ENUM('Pendiente','Pagado','Anulado') NOT NULL DEFAULT 'Pendiente',
  PRIMARY KEY (id_pago),
  UNIQUE KEY uq_pagos_comprobante (comp_pago),
  CONSTRAINT chk_pagos_monto CHECK (monto_pago > 0),
  CONSTRAINT fk_pagos_inscripcion FOREIGN KEY (id_inscripcion)
    REFERENCES inscripciones (id_inscripcion) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 2.11 Partidos (módulo Partidos)
-- ---------------------------------------------------------------------
CREATE TABLE partidos (
  id_partido           INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_torneo            INT UNSIGNED NOT NULL,
  id_equipo_local      INT UNSIGNED NOT NULL,
  id_equipo_visitante  INT UNSIGNED NOT NULL,
  fecha_partido        DATE         NOT NULL,
  hora_partido         TIME         NOT NULL,
  id_cancha            INT UNSIGNED NULL,
  id_arbitro           INT UNSIGNED NULL,
  goles_local          TINYINT UNSIGNED NOT NULL DEFAULT 0,
  goles_visitante      TINYINT UNSIGNED NOT NULL DEFAULT 0,
  estado_partido       ENUM('Programado','En Vivo','Finalizado','Suspendido','Cancelado') NOT NULL DEFAULT 'Programado',
  PRIMARY KEY (id_partido),
  KEY idx_partidos_fecha (fecha_partido),
  CONSTRAINT chk_partidos_equipos CHECK (id_equipo_local <> id_equipo_visitante),
  CONSTRAINT fk_partidos_torneo FOREIGN KEY (id_torneo)
    REFERENCES torneos (id_torneo) ON DELETE CASCADE,
  CONSTRAINT fk_partidos_local FOREIGN KEY (id_equipo_local)
    REFERENCES equipos (id_equipo) ON DELETE RESTRICT,
  CONSTRAINT fk_partidos_visitante FOREIGN KEY (id_equipo_visitante)
    REFERENCES equipos (id_equipo) ON DELETE RESTRICT,
  CONSTRAINT fk_partidos_cancha FOREIGN KEY (id_cancha)
    REFERENCES canchas (id_cancha) ON DELETE SET NULL,
  CONSTRAINT fk_partidos_arbitro FOREIGN KEY (id_arbitro)
    REFERENCES arbitros (id_arbitro) ON DELETE SET NULL
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 2.12 Goles (módulo Estadísticas > Goles)
-- ---------------------------------------------------------------------
CREATE TABLE goles (
  id_gol       INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_partido   INT UNSIGNED NOT NULL,
  id_jugador   INT UNSIGNED NOT NULL,
  id_equipo    INT UNSIGNED NOT NULL COMMENT 'Equipo del jugador al momento del gol',
  minuto       TINYINT UNSIGNED NOT NULL,
  tipo_gol     ENUM('Normal','Penalti','Cabeza','Tiro libre','Gol propio') NOT NULL DEFAULT 'Normal',
  PRIMARY KEY (id_gol),
  CONSTRAINT chk_goles_minuto CHECK (minuto BETWEEN 0 AND 60),
  CONSTRAINT fk_goles_partido FOREIGN KEY (id_partido)
    REFERENCES partidos (id_partido) ON DELETE CASCADE,
  CONSTRAINT fk_goles_jugador FOREIGN KEY (id_jugador)
    REFERENCES jugadores (id_jugador) ON DELETE CASCADE,
  CONSTRAINT fk_goles_equipo FOREIGN KEY (id_equipo)
    REFERENCES equipos (id_equipo) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 2.13 Tarjetas y sanciones (módulo Estadísticas > Tarjetas)
-- ---------------------------------------------------------------------
CREATE TABLE tarjetas (
  id_tarjeta        INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_partido        INT UNSIGNED NOT NULL,
  id_jugador        INT UNSIGNED NOT NULL,
  id_equipo         INT UNSIGNED NOT NULL,
  tipo_tarjeta      ENUM('Amarilla','Roja','Azul') NOT NULL,
  minuto            TINYINT UNSIGNED NOT NULL,
  motivo            VARCHAR(150) NULL,
  partidos_sancion  TINYINT UNSIGNED NOT NULL DEFAULT 0,
  estado_sancion    ENUM('Activa','Cumplida') NOT NULL DEFAULT 'Cumplida',
  PRIMARY KEY (id_tarjeta),
  CONSTRAINT chk_tarjetas_minuto CHECK (minuto BETWEEN 0 AND 60),
  CONSTRAINT fk_tarjetas_partido FOREIGN KEY (id_partido)
    REFERENCES partidos (id_partido) ON DELETE CASCADE,
  CONSTRAINT fk_tarjetas_jugador FOREIGN KEY (id_jugador)
    REFERENCES jugadores (id_jugador) ON DELETE CASCADE,
  CONSTRAINT fk_tarjetas_equipo FOREIGN KEY (id_equipo)
    REFERENCES equipos (id_equipo) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 2.14 Notificaciones (módulo Pagos y Auditoría > Notificaciones)
-- ---------------------------------------------------------------------
CREATE TABLE notificaciones (
  id_notificacion  INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_usuario       INT UNSIGNED NULL COMMENT 'Destinatario (NULL = todos los administradores)',
  icono            VARCHAR(10)  NULL,
  titulo           VARCHAR(100) NOT NULL,
  descripcion      VARCHAR(255) NOT NULL,
  leida            BOOLEAN      NOT NULL DEFAULT FALSE,
  fecha            DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_notificacion),
  CONSTRAINT fk_notificaciones_usuario FOREIGN KEY (id_usuario)
    REFERENCES usuarios (id_usuario) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 2.15 Auditoría (módulo Pagos y Auditoría > Auditoría)
-- ---------------------------------------------------------------------
CREATE TABLE auditoria (
  id_auditoria     INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_usuario       INT UNSIGNED NULL,
  accion           ENUM('INSERT','UPDATE','DELETE','SELECT') NOT NULL,
  tabla_afectada   VARCHAR(50)  NOT NULL,
  detalle          VARCHAR(255) NULL,
  fecha            DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_auditoria),
  KEY idx_auditoria_fecha (fecha),
  CONSTRAINT fk_auditoria_usuario FOREIGN KEY (id_usuario)
    REFERENCES usuarios (id_usuario) ON DELETE SET NULL
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 2.16 Donaciones (rol Donante)
-- ---------------------------------------------------------------------
CREATE TABLE donaciones (
  id_donacion      INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_usuario       INT UNSIGNED NULL COMMENT 'Donante',
  id_torneo        INT UNSIGNED NULL COMMENT 'Torneo apoyado (opcional)',
  monto_donacion   DECIMAL(12,2) NOT NULL,
  metodo_pago      ENUM('PSE','Transferencia','Efectivo','Nequi','Daviplata') NOT NULL,
  mensaje          VARCHAR(255) NULL,
  fecha_donacion   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_donacion),
  CONSTRAINT chk_donaciones_monto CHECK (monto_donacion > 0),
  CONSTRAINT fk_donaciones_usuario FOREIGN KEY (id_usuario)
    REFERENCES usuarios (id_usuario) ON DELETE SET NULL,
  CONSTRAINT fk_donaciones_torneo FOREIGN KEY (id_torneo)
    REFERENCES torneos (id_torneo) ON DELETE SET NULL
) ENGINE=InnoDB;

SET FOREIGN_KEY_CHECKS = 1;

-- =====================================================================
-- 3. DATOS DE EJEMPLO
-- =====================================================================

INSERT INTO roles (id_rol, nom_rol, desc_rol) VALUES
 (1, 'Administrador', 'Control total del sistema: usuarios, torneos, equipos, pagos y auditoría.'),
 (2, 'Organizador',   'Crea y gestiona torneos, inscripciones y programación de partidos.'),
 (3, 'Árbitro',       'Registra resultados, goles y tarjetas de los partidos asignados.'),
 (4, 'Delegado',      'Administra su equipo, jugadores e inscripciones.'),
 (5, 'Jugador',       'Consulta su equipo, partidos y estadísticas personales.'),
 (6, 'Donante',       'Apoya económicamente los torneos.');

INSERT INTO usuarios (id_usuario, nom_usuario, correo_usuario, pass_usuario, salt_usuario, documento, telefono, id_rol, estado_usuario, fecha_registro) VALUES
 ( 1, 'Carlos Ruiz',   'carlos@correo.com',  '0KhK7xUzuqRyVx6nUTdpLFVHL1UwfCCFiBUpGOgBZms=', 'y6x3KTeF8sfw4JKAR0HcjA==', '1012345678', '3001112233', 1, 'Activo',   '2026-01-12 08:00:00'),
 ( 2, 'Ana López',     'ana@correo.com',     'jviPeRGfvgnGtKMX20D481wIT7HeAHfWfYWy4fcHlIU=', 'J2qk4g2d3DRmd505q6uQ1g==', '1023456780', '3002223344', 2, 'Activo',   '2026-01-15 09:30:00'),
 ( 3, 'Pedro Gil',     'pedro@correo.com',   'e0MLE6GFmfW/S+B2miiHyuoEr9N8BaWmLKngw3ibivs=', 'y8Hn55Pisq4YZzR/MUwJtA==', '1045678901', '3003334455', 3, 'Inactivo', '2026-01-18 10:00:00'),
 ( 4, 'María Torres',  'maria@correo.com',   'Vf48/27hoZw8lmBRZNqBgiLlTWjbaAfP8cAvpBq0RdY=', 'SISB5ZxK1qp2NXKjFE8Qvw==', '1034567801', '3004445566', 4, 'Activo',   '2026-01-20 11:15:00'),
 ( 5, 'Luis Herrera',  'luis@correo.com',    '5MePeYa9Mu3Fu3k++FhiQnWtYn219TupOrNGA9Iq0VM=', 'gHep91yvlELZqOBiLF0blA==', '1056789013', '3005556677', 5, 'Activo',   '2026-01-22 14:20:00'),
 ( 6, 'Sandra Mora',   'sandra@correo.com',  'vx5eYNWYO5sbBAqHXfc5y8za85FT4ypseFQgPoZZuLA=', 'ahL4/tvoaFi1mBZUSYpr/g==', '1056789012', '3006667788', 3, 'Activo',   '2026-01-23 08:45:00'),
 ( 7, 'Claudia Ríos',  'claudia@correo.com', 'r0AwqnPXtvgeP219SY7SSdJ7ue/78rtBL/mWu33ZIsU=', 'BZskSskNonaMsJnw3p1qJg==', '1078901234', '3007778899', 3, 'Activo',   '2026-01-24 09:10:00'),
 ( 8, 'Jorge Pérez',   'jorge@correo.com',   '8BH9wZn+YhvPpAjtYBazENcyQ1ak3TK/RV+zwoLf77I=', '3gYCn1p0OJR4x3Qb7lCXJg==', '1067890123', '3008889900', 3, 'Activo',   '2026-01-25 16:00:00'),
 ( 9, 'Laura Gómez',   'laura@correo.com',   'TunxCDVXd3a0cykZC75iO6kzrsYEp+zksp0QQ2vhWdI=', 'KT/yyflvCGQuUCBYvRuVsg==', '1089012345', '3009990011', 6, 'Activo',   '2026-01-26 10:30:00'),
 (10, 'Juan Pérez',    'juan@correo.com',    'R5OKRKizvK5X2kmcLXfjP33DqKStK0vGH51u5TOHWTQ=', 'a04Fx0EisUcjAxTgY8JHNA==', '1023456789', '3101112233', 5, 'Activo',   '2026-01-27 12:00:00'),
 (11, 'Miguel Torres', 'miguel@correo.com',  'dlSjmS2O/fJ1X9vixk2w8gY3iGoro7m/udcjrlbk4GE=', 'lxlzlQ96RRsW0rmOabY+DQ==', '1034567890', '3102223344', 5, 'Activo',   '2026-01-27 12:30:00'),
 (12, 'Andrés Silva',  'andres@correo.com',  '/4cXvSWaseKtWTQRRNeRv74nXloU+4EXjlR1dNadvC8=', '+h+lzqsOwvGbt6f4y8YIWQ==', '1045678902', '3103334455', 5, 'Activo',   '2026-01-28 13:00:00'),
 (13, 'Carlos Mora',   'carlosm@correo.com', '9zB5jbiuXgcVmIJrBWC8yu1hIwm/IsxIkvdR7BGDjUM=', 'KhNtTWhwbVsYbkZ/e8pzAA==', '1056789014', '3104445566', 5, 'Activo',   '2026-01-28 13:30:00'),
 (14, 'Felipe Cano',   'felipe@correo.com',  'cFiUVr50y6knWIMpF39QE4JBNrKim/DGYXs6ndIjJ+Y=', 'JVxLSRqdLop95HDsLf4tAA==', '1067890124', '3105556677', 5, 'Activo',   '2026-01-29 15:00:00');

INSERT INTO canchas (id_cancha, nom_cancha, direccion_cancha, capacidad, tipo_superficie, horario, estado_cancha) VALUES
 (1, 'Cancha Norte',   'Calle 45 # 12-34, Bogotá',   300, 'Sintética', 'L-D 6am-10pm', 'Disponible'),
 (2, 'Cancha Sur',     'Carrera 20 # 50-10, Bogotá', 250, 'Parqué',    'L-V 7am-9pm',  'Ocupada'),
 (3, 'Cancha Central', 'Av. 68 # 30-20, Bogotá',     400, 'Sintética', 'L-D 6am-11pm', 'Disponible'),
 (4, 'Coliseo CDGM',   'Calle 80 # 5-15, Bogotá',    500, 'Madera',    'L-S 8am-8pm',  'Mantenimiento');

INSERT INTO equipos (id_equipo, nom_equipo, id_delegado, id_cancha_sede, categoria, color_uniforme, descripcion, estado_equipo) VALUES
 (1, 'Halcones FC', 4, 1, 'A', 'Azul y blanco',    'Campeón del Apertura 2025.',          'Activo'),
 (2, 'Tigres',      5, 2, 'A', 'Naranja y negro',  NULL,                                  'Activo'),
 (3, 'Rayos',       1, 3, 'B', 'Amarillo',         NULL,                                  'Activo'),
 (4, 'Leones',      2, 1, 'B', 'Rojo',             NULL,                                  'Activo'),
 (5, 'Cóndores',    3, 2, 'C', 'Verde',            'Equipo inactivo por falta de jugadores.', 'Inactivo'),
 (6, 'Lobos',       6, 3, 'C', 'Gris y negro',     NULL,                                  'Activo');

INSERT INTO jugadores (id_jugador, id_usuario, nom_jugador, documento, correo_jugador, fecha_nacimiento, id_equipo, posicion, dorsal, estado_jugador) VALUES
 ( 1, 10,   'Juan Pérez',        '1023456789', 'juan@correo.com',    '2000-03-14', 1, 'Delantero',     10, 'Activo'),
 ( 2, 11,   'Miguel Torres',     '1034567890', 'miguel@correo.com',  '1998-07-22', 2, 'Portero',        1, 'Activo'),
 ( 3, 12,   'Andrés Silva',      '1045678902', 'andres@correo.com',  '2001-11-02', 3, 'Defensa',        4, 'Lesionado'),
 ( 4, 13,   'Carlos Mora',       '1056789014', 'carlosm@correo.com', '1999-05-30', 3, 'Mediocampista',  8, 'Activo'),
 ( 5, 14,   'Felipe Cano',       '1067890124', 'felipe@correo.com',  '2002-01-18', 1, 'Portero',       12, 'Sancionado'),
 ( 6, NULL, 'Sebastián Díaz',    '1078901235', NULL,                 '2000-09-09', 4, 'Delantero',      9, 'Activo'),
 ( 7, NULL, 'Julián Castro',     '1089012346', NULL,                 '1997-12-12', 4, 'Portero',        1, 'Activo'),
 ( 8, NULL, 'Daniel Ortiz',      '1090123457', NULL,                 '2003-04-25', 6, 'Mediocampista',  7, 'Activo'),
 ( 9, NULL, 'Mateo Vargas',      '1001234568', NULL,                 '2001-06-17', 6, 'Portero',        1, 'Activo'),
 (10, NULL, 'Santiago Ramírez',  '1012345679', NULL,                 '1999-08-08', 5, 'Delantero',     11, 'Inactivo'),
 (11, NULL, 'Nicolás Herrera',   '1023456790', NULL,                 '2002-10-03', 2, 'Defensa',        5, 'Activo'),
 (12, NULL, 'Camilo Suárez',     '1034567891', NULL,                 '2000-02-27', 1, 'Defensa',        3, 'Activo');

INSERT INTO arbitros (id_arbitro, id_usuario, nom_arbitro, documento, correo_arbitro, telefono, nivel, licencia, estado_arbitro) VALUES
 (1, 3, 'Pedro Gil',    '1045678901', 'pedro@correo.com',   '3003334455', 'Nacional', 'LIC-NAC-0451', 'Activo'),
 (2, 6, 'Sandra Mora',  '1056789012', 'sandra@correo.com',  '3006667788', 'Regional', 'LIC-REG-0322', 'Activo'),
 (3, 8, 'Jorge Pérez',  '1067890123', 'jorge@correo.com',   '3008889900', 'Local',    'LIC-LOC-0187', 'Suspendido'),
 (4, 7, 'Claudia Ríos', '1078901234', 'claudia@correo.com', '3007778899', 'Nacional', 'LIC-NAC-0560', 'Activo');

INSERT INTO torneos (id_torneo, nom_torneo, id_organizador, formato_torneo, fecha_inicio, fecha_fin, cupo_maximo, estado_torneo, reglamento) VALUES
 (1, 'Apertura 2026',  2, 'Liga',                 '2026-01-15', '2026-03-30', 16, 'En curso',    'Partidos de 2 tiempos de 20 minutos. Victoria 3 pts, empate 1 pt.'),
 (2, 'Clausura 2026',  2, 'Eliminación directa',  '2026-04-01', '2026-06-30', 16, 'Planificado', 'Llaves a partido único; empate se define por penales.'),
 (3, 'Copa CDGM 2026', 1, 'Grupos + Eliminación', '2026-07-01', '2026-08-31',  8, 'Planificado', 'Dos grupos de 4; clasifican los 2 primeros.'),
 (4, 'Apertura 2025',  2, 'Liga',                 '2025-01-15', '2025-03-30', 14, 'Finalizado',  NULL);

INSERT INTO inscripciones (id_inscripcion, id_equipo, id_torneo, id_delegado, fecha_solicitud, monto_inscripcion, estado_inscripcion) VALUES
 (1, 1, 1, 4, '2026-01-05', 150000, 'Aprobada'),
 (2, 2, 1, 5, '2026-01-06', 150000, 'Aprobada'),
 (3, 3, 1, 1, '2026-01-07', 150000, 'Pendiente'),
 (4, 4, 2, 2, '2026-01-08', 150000, 'Pendiente'),
 (5, 5, 2, 3, '2026-01-09', 150000, 'Rechazada'),
 (6, 6, 1, 6, '2026-01-10', 150000, 'Aprobada'),
 (7, 4, 1, 2, '2026-01-10', 150000, 'Aprobada'),
 (8, 5, 1, 3, '2026-01-11', 150000, 'Aprobada');

INSERT INTO pagos (id_pago, id_inscripcion, monto_pago, metodo_pago, comp_pago, fecha_pago, estado_pago) VALUES
 (1, 1, 150000, 'PSE',           'PSE-2026-001', '2026-01-05', 'Pagado'),
 (2, 2, 150000, 'Nequi',         'NEQ-2026-002', '2026-01-06', 'Pagado'),
 (3, 3, 150000, 'Transferencia', NULL,           '2026-01-07', 'Pendiente'),
 (4, 4, 150000, 'PSE',           'PSE-2026-004', '2026-01-08', 'Pagado'),
 (5, 5, 150000, 'Efectivo',      NULL,           '2026-01-09', 'Pendiente'),
 (6, 6, 150000, 'Daviplata',     NULL,           '2026-01-10', 'Anulado');

INSERT INTO partidos (id_partido, id_torneo, id_equipo_local, id_equipo_visitante, fecha_partido, hora_partido, id_cancha, id_arbitro, goles_local, goles_visitante, estado_partido) VALUES
 (1, 1, 1, 2, '2026-06-17', '18:00:00', 1, 1, 2, 1, 'En Vivo'),
 (2, 1, 3, 6, '2026-06-17', '18:45:00', 2, 2, 3, 0, 'Finalizado'),
 (3, 1, 4, 5, '2026-06-18', '19:00:00', 3, 4, 0, 0, 'Programado'),
 (4, 2, 1, 4, '2026-06-19', '18:00:00', 1, 1, 0, 0, 'Programado'),
 (5, 1, 2, 3, '2026-06-16', '17:00:00', 2, 2, 1, 1, 'Finalizado');

INSERT INTO goles (id_gol, id_partido, id_jugador, id_equipo, minuto, tipo_gol) VALUES
 (1, 1, 1, 1, 12, 'Normal'),
 (2, 1, 1, 1, 25, 'Penalti'),
 (3, 1, 2, 2, 33, 'Cabeza'),
 (4, 2, 3, 3,  8, 'Normal'),
 (5, 2, 4, 3, 17, 'Normal'),
 (6, 2, 4, 3, 29, 'Tiro libre'),
 (7, 5, 2, 2, 14, 'Penalti'),
 (8, 5, 3, 3, 38, 'Normal');

INSERT INTO tarjetas (id_tarjeta, id_partido, id_jugador, id_equipo, tipo_tarjeta, minuto, motivo, partidos_sancion, estado_sancion) VALUES
 (1, 1, 1, 1, 'Amarilla', 18, 'Entrada violenta',  0, 'Cumplida'),
 (2, 1, 2, 2, 'Roja',     34, 'Doble amarilla',    2, 'Activa'),
 (3, 2, 3, 3, 'Amarilla', 11, 'Protestas',         0, 'Cumplida'),
 (4, 2, 4, 3, 'Amarilla', 27, 'Juego brusco',      0, 'Cumplida'),
 (5, 1, 5, 1, 'Roja',     39, 'Agresión',          3, 'Activa'),
 (6, 5, 2, 2, 'Azul',     22, 'Falta táctica',     0, 'Cumplida'),
 (7, 1, 1, 1, 'Amarilla', 40, 'Pérdida de tiempo', 0, 'Cumplida');

INSERT INTO notificaciones (id_notificacion, id_usuario, icono, titulo, descripcion, leida, fecha) VALUES
 (1, NULL, '⚠️', 'Pago rechazado',           'La transferencia del equipo ''Cóndores'' no pudo ser procesada.',   FALSE, '2026-06-17 15:50:00'),
 (2, NULL, '👤', 'Nuevo jugador registrado', 'Felipe Cano ha completado su registro en la categoría A.',            FALSE, '2026-06-17 15:35:00'),
 (3, NULL, '✅', 'Pago confirmado',          'El equipo ''Halcones FC'' realizó el pago de inscripción.',          TRUE,  '2026-06-17 15:00:00'),
 (4, NULL, '🏆', 'Torneo actualizado',       'El torneo ''Apertura 2026'' cambió su estado a En curso.',           TRUE,  '2026-06-17 14:00:00'),
 (5, NULL, '📅', 'Partido programado',       'Nuevo partido: Lobos vs Cóndores el 19/06/2026 18:30.',              TRUE,  '2026-06-17 13:00:00');

INSERT INTO auditoria (id_auditoria, id_usuario, accion, tabla_afectada, detalle, fecha) VALUES
 (1, 1, 'UPDATE', 'pagos',         'Cambio estado pago #3 a Pagado',                          '2026-06-17 15:42:00'),
 (2, 3, 'INSERT', 'tarjetas',      'Asignada Amarilla a Juan Pérez (min 18)',                 '2026-06-17 14:15:00'),
 (3, 2, 'INSERT', 'torneos',       'Creado torneo Clausura 2026',                             '2026-06-17 13:00:00'),
 (4, 1, 'DELETE', 'inscripciones', 'Eliminada inscripción #5',                                '2026-06-17 12:30:00'),
 (5, 4, 'UPDATE', 'jugadores',     'Actualizado estado jugador Felipe Cano a Sancionado',     '2026-06-17 11:45:00'),
 (6, 2, 'INSERT', 'partidos',      'Programado partido Lobos vs Cóndores',                    '2026-06-17 10:20:00'),
 (7, 1, 'DELETE', 'usuarios',      'Baja lógica usuario #7',                                  '2026-06-16 18:00:00'),
 (8, 3, 'UPDATE', 'partidos',      'Actualizado marcador partido #1 a 2-1',                   '2026-06-16 17:30:00');

INSERT INTO donaciones (id_donacion, id_usuario, id_torneo, monto_donacion, metodo_pago, mensaje, fecha_donacion) VALUES
 (1, 9, 1, 500000, 'PSE',   'Para los premios del Apertura 2026.',  '2026-02-01 10:00:00'),
 (2, 9, 3, 300000, 'Nequi', 'Apoyo a la Copa CDGM.',                '2026-05-20 16:30:00');

-- =====================================================================
-- 4. VISTAS (consultas listas para las pantallas)
-- =====================================================================

-- Usuarios con el nombre de su rol (módulo Usuarios)
CREATE OR REPLACE VIEW v_usuarios AS
SELECT u.id_usuario, u.nom_usuario, u.correo_usuario, r.nom_rol,
       u.estado_usuario, u.fecha_registro
FROM usuarios u
JOIN roles r ON r.id_rol = u.id_rol;

-- Equipos con delegado, sede y cantidad de jugadores (módulo Equipos)
CREATE OR REPLACE VIEW v_equipos AS
SELECT e.id_equipo, e.nom_equipo, u.nom_usuario AS delegado, c.nom_cancha AS sede,
       e.categoria, e.estado_equipo,
       (SELECT COUNT(*) FROM jugadores j WHERE j.id_equipo = e.id_equipo) AS total_jugadores
FROM equipos e
LEFT JOIN usuarios u ON u.id_usuario = e.id_delegado
LEFT JOIN canchas  c ON c.id_cancha  = e.id_cancha_sede;

-- Partidos con nombres (módulo Partidos)
CREATE OR REPLACE VIEW v_partidos AS
SELECT p.id_partido, t.nom_torneo, el.nom_equipo AS equipo_local, p.goles_local,
       p.goles_visitante, ev.nom_equipo AS equipo_visitante,
       p.fecha_partido, p.hora_partido, c.nom_cancha, a.nom_arbitro, p.estado_partido
FROM partidos p
JOIN torneos t  ON t.id_torneo  = p.id_torneo
JOIN equipos el ON el.id_equipo = p.id_equipo_local
JOIN equipos ev ON ev.id_equipo = p.id_equipo_visitante
LEFT JOIN canchas  c ON c.id_cancha  = p.id_cancha
LEFT JOIN arbitros a ON a.id_arbitro = p.id_arbitro;

-- Árbitros con partidos dirigidos (módulo Partidos > Árbitros)
CREATE OR REPLACE VIEW v_arbitros AS
SELECT a.id_arbitro, a.nom_arbitro, a.documento, a.correo_arbitro, a.nivel, a.estado_arbitro,
       COUNT(p.id_partido) AS partidos_dirigidos
FROM arbitros a
LEFT JOIN partidos p ON p.id_arbitro = a.id_arbitro AND p.estado_partido IN ('En Vivo','Finalizado')
GROUP BY a.id_arbitro, a.nom_arbitro, a.documento, a.correo_arbitro, a.nivel, a.estado_arbitro;

-- Tabla de posiciones por torneo (solo partidos finalizados)
CREATE OR REPLACE VIEW v_tabla_posiciones AS
SELECT r.id_torneo, t.nom_torneo, r.id_equipo, e.nom_equipo,
       COUNT(*)                         AS pj,
       SUM(r.gf > r.gc)                 AS g,
       SUM(r.gf = r.gc)                 AS e,
       SUM(r.gf < r.gc)                 AS p,
       SUM(r.gf)                        AS gf,
       SUM(r.gc)                        AS gc,
       SUM(r.gf) - SUM(r.gc)            AS dg,
       SUM(r.gf > r.gc) * 3 + SUM(r.gf = r.gc) AS pts
FROM (
  SELECT id_torneo, id_equipo_local AS id_equipo, goles_local AS gf, goles_visitante AS gc
  FROM partidos WHERE estado_partido = 'Finalizado'
  UNION ALL
  SELECT id_torneo, id_equipo_visitante, goles_visitante, goles_local
  FROM partidos WHERE estado_partido = 'Finalizado'
) r
JOIN torneos t ON t.id_torneo = r.id_torneo
JOIN equipos e ON e.id_equipo = r.id_equipo
GROUP BY r.id_torneo, t.nom_torneo, r.id_equipo, e.nom_equipo;

-- Goleadores (dashboard y estadísticas). Los goles en propia puerta no suman.
CREATE OR REPLACE VIEW v_goleadores AS
SELECT j.id_jugador, j.nom_jugador, e.nom_equipo, t.id_torneo, t.nom_torneo,
       COUNT(*) AS goles
FROM goles g
JOIN jugadores j ON j.id_jugador = g.id_jugador
JOIN equipos   e ON e.id_equipo  = g.id_equipo
JOIN partidos  p ON p.id_partido = g.id_partido
JOIN torneos   t ON t.id_torneo  = p.id_torneo
WHERE g.tipo_gol <> 'Gol propio'
GROUP BY j.id_jugador, j.nom_jugador, e.nom_equipo, t.id_torneo, t.nom_torneo;

-- Pagos con equipo y torneo (módulo Pagos)
CREATE OR REPLACE VIEW v_pagos AS
SELECT pg.id_pago, e.nom_equipo, t.nom_torneo, pg.monto_pago, pg.metodo_pago,
       pg.comp_pago, pg.fecha_pago, pg.estado_pago
FROM pagos pg
JOIN inscripciones i ON i.id_inscripcion = pg.id_inscripcion
JOIN equipos e ON e.id_equipo = i.id_equipo
JOIN torneos t ON t.id_torneo = i.id_torneo;

-- Resumen de recaudo (tarjetas de resumen de Pagos y Reportes)
CREATE OR REPLACE VIEW v_resumen_pagos AS
SELECT
  COALESCE(SUM(CASE WHEN estado_pago = 'Pagado'    THEN monto_pago END), 0) AS total_recaudado,
  COALESCE(SUM(CASE WHEN estado_pago = 'Pendiente' THEN monto_pago END), 0) AS total_pendiente,
  COALESCE(SUM(CASE WHEN estado_pago = 'Anulado'   THEN monto_pago END), 0) AS total_anulado
FROM pagos;

-- =====================================================================
-- 5. TRIGGERS DE AUDITORÍA
--    Desde Java, antes de modificar datos, ejecutar:
--      SET @id_usuario_app = <id del usuario en sesión>;
--    para que la auditoría registre quién hizo el cambio.
-- =====================================================================
DELIMITER $$

CREATE TRIGGER trg_pagos_ai AFTER INSERT ON pagos FOR EACH ROW
BEGIN
  INSERT INTO auditoria (id_usuario, accion, tabla_afectada, detalle)
  VALUES (@id_usuario_app, 'INSERT', 'pagos',
          CONCAT('Registrado pago #', NEW.id_pago, ' por $', NEW.monto_pago, ' (', NEW.estado_pago, ')'));
END$$

CREATE TRIGGER trg_pagos_au AFTER UPDATE ON pagos FOR EACH ROW
BEGIN
  IF OLD.estado_pago <> NEW.estado_pago THEN
    INSERT INTO auditoria (id_usuario, accion, tabla_afectada, detalle)
    VALUES (@id_usuario_app, 'UPDATE', 'pagos',
            CONCAT('Cambio estado pago #', NEW.id_pago, ' de ', OLD.estado_pago, ' a ', NEW.estado_pago));
  END IF;
END$$

CREATE TRIGGER trg_pagos_ad AFTER DELETE ON pagos FOR EACH ROW
BEGIN
  INSERT INTO auditoria (id_usuario, accion, tabla_afectada, detalle)
  VALUES (@id_usuario_app, 'DELETE', 'pagos', CONCAT('Eliminado pago #', OLD.id_pago));
END$$

CREATE TRIGGER trg_partidos_au AFTER UPDATE ON partidos FOR EACH ROW
BEGIN
  IF OLD.goles_local <> NEW.goles_local OR OLD.goles_visitante <> NEW.goles_visitante THEN
    INSERT INTO auditoria (id_usuario, accion, tabla_afectada, detalle)
    VALUES (@id_usuario_app, 'UPDATE', 'partidos',
            CONCAT('Actualizado marcador partido #', NEW.id_partido, ' a ',
                   NEW.goles_local, '-', NEW.goles_visitante));
  END IF;
END$$

CREATE TRIGGER trg_inscripciones_au AFTER UPDATE ON inscripciones FOR EACH ROW
BEGIN
  IF OLD.estado_inscripcion <> NEW.estado_inscripcion THEN
    INSERT INTO auditoria (id_usuario, accion, tabla_afectada, detalle)
    VALUES (@id_usuario_app, 'UPDATE', 'inscripciones',
            CONCAT('Inscripción #', NEW.id_inscripcion, ' pasó de ',
                   OLD.estado_inscripcion, ' a ', NEW.estado_inscripcion));
  END IF;
END$$

CREATE TRIGGER trg_tarjetas_ai AFTER INSERT ON tarjetas FOR EACH ROW
BEGIN
  INSERT INTO auditoria (id_usuario, accion, tabla_afectada, detalle)
  VALUES (@id_usuario_app, 'INSERT', 'tarjetas',
          CONCAT('Asignada ', NEW.tipo_tarjeta, ' al jugador #', NEW.id_jugador,
                 ' (min ', NEW.minuto, ')'));
END$$

DELIMITER ;

-- Fin del script
