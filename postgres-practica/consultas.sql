-- =========================================================
-- Práctica de PostgreSQL en Docker
-- Base de datos: eventos
-- =========================================================

-- ---------- Paso 3: tablas ----------
CREATE TABLE evento (
  id          SERIAL PRIMARY KEY,
  titulo      VARCHAR(120) NOT NULL,
  fecha       DATE NOT NULL,
  plazas      INTEGER NOT NULL CHECK (plazas > 0)
);

CREATE TABLE inscripcion (
  id          SERIAL PRIMARY KEY,
  evento_id   INTEGER NOT NULL REFERENCES evento(id) ON DELETE CASCADE,
  nombre      VARCHAR(80) NOT NULL,
  email       VARCHAR(120) NOT NULL,
  creada_en   TIMESTAMP NOT NULL DEFAULT now(),
  UNIQUE (evento_id, email)
);

-- ---------- Paso 3: datos de prueba (inventados) ----------
INSERT INTO evento (titulo, fecha, plazas) VALUES
  ('Taller de Git', '2027-01-15', 20),
  ('Charla de ciberseguridad', '2027-01-22', 50),
  ('Hackathon de invierno', '2027-02-05', 30);

INSERT INTO inscripcion (evento_id, nombre, email) VALUES
  (1, 'Ana', 'ana@ejemplo.com'),
  (1, 'Luis', 'luis@ejemplo.com'),
  (2, 'Ana', 'ana@ejemplo.com'),
  (3, 'Marta', 'marta@ejemplo.com');

-- ---------- Paso 3: consultas ----------
-- Todos los eventos ordenados por fecha
SELECT * FROM evento ORDER BY fecha;

-- Inscritos de cada evento (JOIN)
SELECT e.titulo, i.nombre, i.email
FROM inscripcion i
JOIN evento e ON e.id = i.evento_id
ORDER BY e.titulo;

-- Plazas libres por evento (LEFT JOIN + GROUP BY)
SELECT e.titulo, e.plazas, COUNT(i.id) AS inscritos,
       e.plazas - COUNT(i.id) AS libres
FROM evento e
LEFT JOIN inscripcion i ON i.evento_id = e.id
GROUP BY e.id
ORDER BY libres;

-- ---------- Paso 3: pruebas de restricciones (deben fallar) ----------
-- Falla por UNIQUE (evento_id, email): Ana ya está inscrita en el evento 1
-- INSERT INTO inscripcion (evento_id, nombre, email) VALUES (1, 'Ana', 'ana@ejemplo.com');
-- Falla por la clave foránea: no existe el evento 99
-- INSERT INTO inscripcion (evento_id, nombre, email) VALUES (99, 'Pepe', 'pepe@ejemplo.com');
-- Falla por CHECK (plazas > 0)
-- INSERT INTO evento (titulo, fecha, plazas) VALUES ('Evento raro', '2027-03-01', 0);

-- ---------- Ejercicio 1: tabla ponente ----------
CREATE TABLE ponente (
  id            SERIAL PRIMARY KEY,
  nombre        VARCHAR(80) NOT NULL,
  especialidad  VARCHAR(80)
);

INSERT INTO ponente (nombre, especialidad) VALUES
  ('Carlos', 'Control de versiones'),
  ('Elena', 'Seguridad'),
  ('Javier', 'Desarrollo web');

ALTER TABLE evento ADD COLUMN ponente_id INTEGER REFERENCES ponente(id);

UPDATE evento SET ponente_id = 1 WHERE id = 1;
UPDATE evento SET ponente_id = 2 WHERE id = 2;
UPDATE evento SET ponente_id = 3 WHERE id = 3;

-- Cada evento con el nombre de su ponente
SELECT e.titulo, e.fecha, p.nombre AS ponente
FROM evento e
LEFT JOIN ponente p ON p.id = e.ponente_id
ORDER BY e.fecha;

-- ---------- Ejercicio 3: INSERT ... RETURNING ----------
INSERT INTO evento (titulo, fecha, plazas)
VALUES ('Mesa redonda de IA', '2027-03-12', 2)
RETURNING id;

-- Llenamos el evento para probar el ejercicio 2
INSERT INTO inscripcion (evento_id, nombre, email) VALUES
  ((SELECT id FROM evento WHERE titulo = 'Mesa redonda de IA'), 'Sara', 'sara@ejemplo.com'),
  ((SELECT id FROM evento WHERE titulo = 'Mesa redonda de IA'), 'Pablo', 'pablo@ejemplo.com');

-- ---------- Ejercicio 2: eventos llenos ----------
SELECT e.titulo, e.plazas, COUNT(i.id) AS inscritos
FROM evento e
LEFT JOIN inscripcion i ON i.evento_id = e.id
GROUP BY e.id
HAVING COUNT(i.id) = e.plazas;

-- ---------- Ejercicio 4: copia de seguridad (desde la terminal del Mac) ----------
-- docker exec pg-practicas pg_dump -U postgres eventos > backup.sql
-- docker exec pg-practicas createdb -U postgres eventos_copia
-- docker exec -i pg-practicas psql -U postgres -d eventos_copia < backup.sql

-- ---------- Ejercicio 5: medidas ----------
-- docker stats: pg-practicas usa 131,9 MiB de RAM y 0 % de CPU en reposo
-- docker images: postgres:17 ocupa 671 MB en disco (173 MB de descarga)
