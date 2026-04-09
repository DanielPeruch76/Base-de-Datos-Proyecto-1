WITH ESTUDIANTE_REFERENTE AS (
    -- 1. Definimos el carnet del estudiante que ya cerró
    -- (Puedes cambiar el literal '2020001' por el carnet deseado)
    SELECT carnet 
    FROM estudiante 
    WHERE carnet = '2020001' 
),
CURSOS_REFERENTE AS (
    -- 2. Obtenemos el listado único de cursos que llevó el referente
    SELECT DISTINCT id_curso
    FROM asignacion
    WHERE carnet = (SELECT carnet FROM ESTUDIANTE_REFERENTE)
),
TOTAL_CURSOS_REFERENTE AS (
    -- 3. Contamos cuántos cursos llevó en total el referente
    SELECT COUNT(*) as total FROM CURSOS_REFERENTE
),
COINCIDENCIAS AS (
    -- 4. Buscamos estudiantes que llevaron los mismos cursos que el referente
    SELECT 
        a.carnet, 
        COUNT(DISTINCT a.id_curso) as cursos_compartidos
    FROM asignacion a
    INNER JOIN CURSOS_REFERENTE cr ON a.id_curso = cr.id_curso
    WHERE a.carnet <> (SELECT carnet FROM ESTUDIANTE_REFERENTE) -- Excluimos al referente
    GROUP BY a.carnet
)
-- 5. Resultado final: Estudiantes cuyo conteo de coincidencias 
-- sea igual al total de cursos del referente
SELECT 
    e.nombre
FROM estudiante e
INNER JOIN COINCIDENCIAS c ON e.carnet = c.carnet
CROSS JOIN TOTAL_CURSOS_REFERENTE tcr
WHERE c.cursos_compartidos = tcr.total;