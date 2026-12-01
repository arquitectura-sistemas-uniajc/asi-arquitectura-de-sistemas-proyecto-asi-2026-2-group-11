-- Base de datos de DonaU: donaciones únicas y recurrentes para una fundación.
-- Se ejecuta solo la primera vez que PostgreSQL arranca con el volumen vacio.

-- Campañas
CREATE TABLE IF NOT EXISTS items (
  id        SERIAL PRIMARY KEY,
  nombre    TEXT NOT NULL,          -- Campaña
  detalle   TEXT NOT NULL,          -- Beneficiarios
  categoria TEXT NOT NULL,          -- Causa
  cantidad  NUMERIC(14,2) NOT NULL CHECK (cantidad >= 0)  -- Recaudado (COP)
);

-- Donaciones
CREATE TABLE IF NOT EXISTS registros (
  id      SERIAL PRIMARY KEY,
  item_id INTEGER REFERENCES items(id),
  persona TEXT NOT NULL,            -- Donante
  monto   NUMERIC(14,2),            -- Monto (COP)
  fecha   TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Datos de ejemplo (ficticios) para la demostración
INSERT INTO items (nombre, detalle, categoria, cantidad) VALUES
  ('Becas para estudiantes', 'Estudiantes de bajos recursos de la universidad', 'Educación', 1200000),
  ('Mercados para familias', 'Familias de barrios vulnerables', 'Alimentación', 850000),
  ('Útiles escolares', 'Niños de primaria', 'Educación', 400000),
  ('Reforestación del río', 'Comunidades cercanas al río', 'Medio ambiente', 300000),
  ('Computadores para el aula', 'Estudiantes de colegios públicos', 'Tecnología', 2500000);
