WITH DOCENTES_SISTEMAS AS (
    -- 1. Buscamos docentes que dieron cursos de Sistemas en el semestre pasado (2024, ciclo 2)
    SELECT DISTINCT s.id_docente
    FROM seccion s
    INNER JOIN pensum p ON s.cod_curso = p.codigo_curso
    WHERE p.codigo_carrera = 'ICYS'
      AND s.anio = 2024
      AND s.ciclo = 2
),
CURSOS_CON_DOCENTES AS (
    -- 2. Identificamos TODAS las secciones que estos docentes han impartido (en cualquier tiempo)
    -- para saber con quiénes han tenido contacto los estudiantes
    SELECT s.cod_curso, s.id, s.anio, s.ciclo, s.id_docente
    FROM seccion s
    WHERE s.id_docente IN (SELECT id_docente FROM DOCENTES_SISTEMAS)
)
SELECT DISTINCT e.nombre
FROM estudiante e
INNER JOIN asignacion a ON e.carnet = a.carnet
INNER JOIN CURSOS_CON_DOCENTES ccd 
    ON a.id_curso = ccd.cod_curso 
    AND a.id_seccion = ccd.id 
    AND a.anio = ccd.anio 
    AND a.ciclo = ccd.ciclo
INNER JOIN pensum p 
    ON a.id_curso = p.codigo_curso
WHERE a.nota >= p.nota_aprobacion 
  AND a.zona >= p.zona_minima;