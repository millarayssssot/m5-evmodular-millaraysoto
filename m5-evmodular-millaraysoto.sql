-- 1. Creación de la base de datos
CREATE DATABASE clinica_veterinaria;
USE clinica_veterinaria;

-- 2. Creación de tablas con integridad referencial
CREATE TABLE Dueno (
    id_dueno INT PRIMARY KEY AUTO_INCREMENT,
    nombre VARCHAR(100) NOT NULL,
    direccion VARCHAR(200),
    telefono VARCHAR(20)
);

CREATE TABLE Mascota (
    id_mascota INT PRIMARY KEY AUTO_INCREMENT,
    nombre VARCHAR(100) NOT NULL,
    tipo VARCHAR(50), -- Ejemplo: Perro, Gato
    fecha_nacimiento DATE,
    id_dueno INT,
    FOREIGN KEY (id_dueno) REFERENCES Dueno(id_dueno) ON DELETE CASCADE
);

CREATE TABLE Profesional (
    id_profesional INT PRIMARY KEY AUTO_INCREMENT,
    nombre VARCHAR(100) NOT NULL,
    especialidad VARCHAR(100)
);

CREATE TABLE Atencion (
    id_atencion INT PRIMARY KEY AUTO_INCREMENT,
    fecha_atencion DATE,
    descripcion TEXT,
    id_mascota INT,
    id_profesional INT,
    FOREIGN KEY (id_mascota) REFERENCES Mascota(id_mascota) ON DELETE CASCADE,
    FOREIGN KEY (id_profesional) REFERENCES Profesional(id_profesional)
);

-- 3. Inserción de datos iniciales
INSERT INTO Dueno (id_dueno, nombre, direccion, telefono) 
VALUES  (1, 'Juan Pérez', 'Calle Falsa 123', '555-1234'),
        (2, 'Ana Gómez', 'Avenida Siempre Viva 456', '555-5678'),
        (3, 'Carlos Ruiz', 'Calle 8 de Octubre 789', '555-8765');

INSERT INTO Mascota (id_mascota, nombre, tipo, fecha_nacimiento, id_dueno) 
VALUES  (1, 'Rex', 'Perro', '2020-05-10', 1),
        (2, 'Luna', 'Gato', '2019-02-20', 2),
        (3, 'Fido', 'Perro', '2021-03-15', 3);

INSERT INTO Profesional (id_profesional, nombre, especialidad) 
VALUES  (1, 'Dr. Martínez', 'Veterinario'),
        (2, 'Dr. Pérez', 'Especialista en dermatología'),
        (3, 'Dr. López', 'Cardiólogo veterinario');

INSERT INTO Atencion (id_atencion, fecha_atencion, descripcion, id_mascota, id_profesional) 
VALUES  (1, '2025-03-01', 'Chequeo general', 1, 1),
        (2, '2025-03-05', 'Tratamiento dermatológico', 2, 2),
        (3, '2025-03-07', 'Consulta cardiológica', 3, 3);

-- 4. Consultas solicitadas
-- Obtener todos los dueños y sus mascotas
SELECT d.nombre AS Dueno, m.nombre AS Mascota, m.tipo
FROM Dueno d
JOIN Mascota m ON d.id_dueno = m.id_dueno;

-- Obtener atenciones con detalles del profesional
SELECT a.fecha_atencion, a.descripcion, m.nombre AS Mascota, p.nombre AS Profesional, p.especialidad
FROM Atencion a
JOIN Mascota m ON a.id_mascota = m.id_mascota
JOIN Profesional p ON a.id_profesional = p.id_profesional;

-- Contar cantidad de atenciones por profesional
SELECT p.nombre, COUNT(a.id_atencion) AS total_atenciones
FROM Profesional p
LEFT JOIN Atencion a ON p.id_profesional = a.id_profesional
GROUP BY p.id_profesional, p.nombre;

-- Actualizar dirección de Juan Pérez
UPDATE Dueno 
SET direccion = 'Nueva Dirección 456' 
WHERE nombre = 'Juan Pérez';

-- Eliminar atención con id 2
DELETE 
FROM Atencion 
WHERE id_atencion = 2;

-- 5. Transacción: Nueva mascota, atención y actualización
START TRANSACTION;
    -- Agregar nueva mascota para Ana Gómez (id_dueno 2)
    INSERT INTO Mascota (nombre, tipo, fecha_nacimiento, id_dueno) 
    VALUES ('Michi', 'Gato', '2023-01-10', 2);
    
    -- Obtener el ID de la mascota recién creada y agregar atención
    SET @ultima_mascota = LAST_INSERT_ID();
    INSERT INTO Atencion (fecha_atencion, descripcion, id_mascota, id_profesional) 
    VALUES (CURDATE(), 'Vacunación inicial', @ultima_mascota, 1);
    
    -- Actualizar teléfono del dueño
    UPDATE Dueno SET telefono = '555-0000' WHERE id_dueno = 2;
COMMIT;