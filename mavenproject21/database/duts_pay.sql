-- =====================================================================
-- DUTS-Pay · Base de datos MySQL
-- Ejecutar en MySQL Workbench / phpMyAdmin / consola mysql.
--
-- La aplicación también crea las tablas automáticamente al arrancar
-- (ver InicializadorBD.java), por lo que este script es opcional.
-- =====================================================================

CREATE DATABASE IF NOT EXISTS duts_pay
  CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;

USE duts_pay;

CREATE TABLE IF NOT EXISTS usuarios (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nombres VARCHAR(80) NOT NULL,
  apellidos VARCHAR(80) NOT NULL,
  tipo_doc VARCHAR(40) NULL,
  documento VARCHAR(30) NULL,
  facultad VARCHAR(120) NULL,
  programa VARCHAR(150) NULL,
  sede VARCHAR(60) NULL,
  semestre INT DEFAULT 1,
  correo VARCHAR(120) NOT NULL UNIQUE,
  clave VARCHAR(128) NOT NULL,
  telefono VARCHAR(30) NULL,
  nacimiento DATE NULL,
  ciudad VARCHAR(80) NULL,
  direccion VARCHAR(150) NULL,
  codigo VARCHAR(30) NULL,
  jornada VARCHAR(30) NULL,
  ingreso INT DEFAULT 0,
  emerg_nombre VARCHAR(120) NULL,
  emerg_tel VARCHAR(30) NULL,
  rol VARCHAR(20) NOT NULL DEFAULT 'ESTUDIANTE',
  saldo DECIMAL(12,2) NOT NULL DEFAULT 0,
  ultimo_acceso DATETIME NULL,
  creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS eventos (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(150) NOT NULL,
  categoria VARCHAR(40) NULL,
  fecha DATE NOT NULL,
  sede VARCHAR(60) NULL,
  duts DECIMAL(12,2) NOT NULL DEFAULT 0,
  cupos INT NOT NULL DEFAULT 0,
  descripcion VARCHAR(500) NULL,
  organizador VARCHAR(120) NULL,
  imagen VARCHAR(120) NULL,
  creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS movimientos (
  id INT AUTO_INCREMENT PRIMARY KEY,
  usuario_id INT NOT NULL,
  concepto VARCHAR(200) NOT NULL,
  tipo VARCHAR(30) NOT NULL,
  monto DECIMAL(12,2) NOT NULL,
  fecha DATE NOT NULL,
  evento_id INT NULL,
  creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_mov_usuario (usuario_id),
  CONSTRAINT fk_mov_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE,
  CONSTRAINT fk_mov_evento FOREIGN KEY (evento_id) REFERENCES eventos(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS inscripciones (
  id INT AUTO_INCREMENT PRIMARY KEY,
  usuario_id INT NOT NULL,
  evento_id INT NOT NULL,
  estado VARCHAR(30) NOT NULL DEFAULT 'Inscrito',
  fecha_inscripcion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uk_inscripcion (usuario_id, evento_id),
  CONSTRAINT fk_ins_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE,
  CONSTRAINT fk_ins_evento FOREIGN KEY (evento_id) REFERENCES eventos(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS cobros (
  id INT AUTO_INCREMENT PRIMARY KEY,
  solicitante_id INT NOT NULL,
  pagador_id INT NOT NULL,
  monto DECIMAL(12,2) NOT NULL,
  motivo VARCHAR(140) NULL,
  estado VARCHAR(12) NOT NULL DEFAULT 'PENDIENTE',
  creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_cobro_pagador (pagador_id, estado),
  CONSTRAINT fk_cobro_solicitante FOREIGN KEY (solicitante_id) REFERENCES usuarios(id) ON DELETE CASCADE,
  CONSTRAINT fk_cobro_pagador FOREIGN KEY (pagador_id) REFERENCES usuarios(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS noticias (
  id INT AUTO_INCREMENT PRIMARY KEY,
  titulo VARCHAR(200) NOT NULL,
  contenido TEXT NOT NULL,
  categoria VARCHAR(50) NULL,
  autor VARCHAR(120) NULL,
  fecha DATE NOT NULL,
  creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ---------------------------------------------------------------------
-- Datos de demostración (opcionales; la app también los inserta sola)
-- Claves: admin123 / uts2026
-- ---------------------------------------------------------------------
INSERT INTO usuarios (nombres, apellidos, tipo_doc, documento, facultad, programa, sede, semestre,
  correo, clave, telefono, ciudad, codigo, jornada, ingreso, rol, saldo)
VALUES
('Administrador', 'DUTS-Pay', 'Cédula de ciudadanía', '0000000000', 'Bienestar Institucional',
 'Coordinación DUTS-Pay', 'Bucaramanga', 1, 'admin@uts.edu.co',
 'befa27800c5b4b32bc8dd390c6ff43782999487e0a9d8ecb2bfb9f1821217b6f', '6076917700',
 'Bucaramanga', 'ADMIN-001', 'Diurna', 2026, 'ADMIN', 0),
('Samuel Andrés', 'González Pedraza', 'Cédula de ciudadanía', '1098000001',
 'Ciencias Naturales e Ingenierías', 'Tecnología en Desarrollo de Sistemas Informáticos',
 'Bucaramanga', 5, 'samuel.gonzalez@correo.uts.edu.co',
 '705b622b9e92540049bc9f32565f77cf6c2694ee105e22854455e574a8dd0562', '3001234567',
 'Bucaramanga', '2023-0001', 'Diurna', 2023, 'ESTUDIANTE', 18450);

INSERT INTO eventos (nombre, categoria, fecha, sede, duts, cupos, descripcion, organizador, imagen)
VALUES
('Rally de Observación UTS', 'Cultural', DATE_ADD(CURDATE(), INTERVAL 3 DAY), 'Bucaramanga', 1500, 120,
 'Recorrido de observación y trabajo en equipo por la sede principal.', 'Bienestar Institucional', 'evento-rally.jpg'),
('Semana por la Paz', 'Cultural', DATE_ADD(CURDATE(), INTERVAL 10 DAY), 'Todas las sedes', 800, 500,
 'Jornadas culturales y académicas de convivencia y paz.', 'Extensión Universitaria', 'evento-paz.jpg'),
('Desafío Uteísta', 'Deportivo', DATE_ADD(CURDATE(), INTERVAL 17 DAY), 'Bucaramanga', 2000, 200,
 'Retos académicos y deportivos entre programas y facultades.', 'Coordinaciones Académicas', 'evento-desafio.jpg'),
('Torneos ASCUN', 'Deportivo', DATE_ADD(CURDATE(), INTERVAL 24 DAY), 'Bucaramanga', 2500, 80,
 'Competencias deportivas y culturales entre universidades.', 'Bienestar Institucional', 'evento-ascun.jpg');

INSERT INTO noticias (titulo, contenido, categoria, autor, fecha)
VALUES
('DUTS-Pay inicia su piloto con estudiantes de las UTS',
 'La plataforma de moneda digital estudiantil abre su primera fase de prueba en las cuatro sedes. Los estudiantes podrán acumular DUTS participando en eventos institucionales y transferirlos entre compañeros.',
 'Institucional', 'Bienestar Institucional', CURDATE()),
('Nueva alianza con el DUTS Store',
 'Ya puedes canjear tus DUTS por beneficios como parqueadero, souvenirs y bonos de cafetería. Consulta el catálogo desde la sección de funcionalidades.',
 'Beneficios', 'Coordinación DUTS-Pay', DATE_SUB(CURDATE(), INTERVAL 5 DAY)),
('Calendario de eventos del semestre',
 'El Rally de Observación, la Semana por la Paz, el Desafío Uteísta y los Torneos ASCUN otorgarán DUTS a los participantes. Inscríbete desde el portal para reservar tu cupo.',
 'Eventos', 'Extensión Universitaria', DATE_SUB(CURDATE(), INTERVAL 9 DAY));

INSERT INTO movimientos (usuario_id, concepto, tipo, monto, fecha)
SELECT id, 'Asistencia Desafío Uteísta', 'Evento', 2000, DATE_SUB(CURDATE(), INTERVAL 3 DAY) FROM usuarios WHERE correo = 'samuel.gonzalez@correo.uts.edu.co';
INSERT INTO movimientos (usuario_id, concepto, tipo, monto, fecha)
SELECT id, 'Semana por la Paz', 'Evento', 800, DATE_SUB(CURDATE(), INTERVAL 8 DAY) FROM usuarios WHERE correo = 'samuel.gonzalez@correo.uts.edu.co';
INSERT INTO movimientos (usuario_id, concepto, tipo, monto, fecha)
SELECT id, 'Transferencia recibida', 'Recibido', 150, DATE_SUB(CURDATE(), INTERVAL 15 DAY) FROM usuarios WHERE correo = 'samuel.gonzalez@correo.uts.edu.co';
INSERT INTO movimientos (usuario_id, concepto, tipo, monto, fecha)
SELECT id, 'Torneos ASCUN', 'Evento', 5100, DATE_SUB(CURDATE(), INTERVAL 30 DAY) FROM usuarios WHERE correo = 'samuel.gonzalez@correo.uts.edu.co';
INSERT INTO movimientos (usuario_id, concepto, tipo, monto, fecha)
SELECT id, 'Rally de Observación UTS', 'Evento', 6350, DATE_SUB(CURDATE(), INTERVAL 60 DAY) FROM usuarios WHERE correo = 'samuel.gonzalez@correo.uts.edu.co';
INSERT INTO movimientos (usuario_id, concepto, tipo, monto, fecha)
SELECT id, 'Bono de bienvenida DUTS-Pay', 'Ingreso', 4050, DATE_SUB(CURDATE(), INTERVAL 120 DAY) FROM usuarios WHERE correo = 'samuel.gonzalez@correo.uts.edu.co';
