CREATE TABLE unidad_academica (
    id  INTEGER CONSTRAINT unidad_id_pk PRIMARY KEY,
    nombre_unidad VARCHAR2(100) CONSTRAINT unidad_nombre_nn NOT NULL
);

CREATE TABLE carrera (
    id     VARCHAR2(10)    CONSTRAINT carrera_id_pk PRIMARY KEY,
    nombre_carrera  VARCHAR2(100)   CONSTRAINT carrera_nombre_nn NOT NULL,
    cod_unidad      NUMBER(5)       CONSTRAINT carrera_unidad_nn NOT NULL,
    CONSTRAINT carrera_unidad_fk FOREIGN KEY (cod_unidad)
        REFERENCES unidad_academica(id)
);

CREATE TABLE estudiante (
    carnet          VARCHAR2(15)    CONSTRAINT estudiante_carnet_pk PRIMARY KEY,
    nombre     VARCHAR2(150)   CONSTRAINT estudiante_nombre_nn NOT NULL,
    ingreso_familiar    NUMBER(10,2)    CONSTRAINT estudiante_ingreso_ck 
                                        CHECK (ingreso_familiar >= 0),
    fecha_nacimiento    DATE            CONSTRAINT estudiante_fecha_nn NOT NULL
);

CREATE TABLE inscripcion (
    id_carrera         VARCHAR2(10)    CONSTRAINT inscripcion_carrera_nn NOT NULL,
    carnet          VARCHAR2(15)    CONSTRAINT inscripcion_carnet_nn NOT NULL,
    fecha_inscripcion   DATE            CONSTRAINT inscripcion_fecha_nn NOT NULL,
    CONSTRAINT inscripcion_idcarrera_pk PRIMARY KEY (id_carrera, carnet),
    CONSTRAINT inscripcion_carrera_fk FOREIGN KEY (id_carrera)
        REFERENCES carrera(id),
    CONSTRAINT inscripcion_carnet_fk FOREIGN KEY (carnet)
        REFERENCES estudiante(carnet)
);

CREATE TABLE plan (
    cod_carrera         VARCHAR2(10)    CONSTRAINT plan_carrera_nn NOT NULL,
    cod_plan            VARCHAR2(10)    CONSTRAINT plan_cod_nn NOT NULL,
    nombre_plan         VARCHAR2(100)   CONSTRAINT plan_nombre_nn NOT NULL,
    anio_inicio         NUMBER(4)       CONSTRAINT plan_anio_ini_nn NOT NULL,
    ciclo_inicio        NUMBER(1)       CONSTRAINT plan_ciclo_ini_ck 
                                        CHECK (ciclo_inicio IN (1,2)),
    anio_fin            NUMBER(4),
    ciclo_fin           NUMBER(1)       CONSTRAINT plan_ciclo_fin_ck 
                                        CHECK (ciclo_fin IN (1,2)),
    creditos_necesarios NUMBER(5)       CONSTRAINT plan_creditos_nn NOT NULL,
    CONSTRAINT plan_pk PRIMARY KEY (cod_carrera, cod_plan),
    CONSTRAINT plan_carrera_fk FOREIGN KEY (cod_carrera)
        REFERENCES carrera(id)
);

CREATE TABLE curso (
    id       VARCHAR2(10)    CONSTRAINT curso_id_pk PRIMARY KEY,
    nombre    VARCHAR2(100)   CONSTRAINT curso_nombre_nn NOT NULL
);

CREATE TABLE pensum (
    codigo_carrera         VARCHAR2(10)    CONSTRAINT pensum_carrera_nn NOT NULL,
    codigo_plan            VARCHAR2(10)    CONSTRAINT pensum_plan_nn NOT NULL,
    codigo_curso           VARCHAR2(10)    CONSTRAINT pensum_curso_nn NOT NULL,
    obligatorio         CHAR(1)         CONSTRAINT pensum_oblig_nn NOT NULL,
    num_creditos        NUMBER(3)       CONSTRAINT pensum_creditos_nn NOT NULL,
    nota_aprobacion     NUMBER(5,2)     CONSTRAINT pensum_nota_nn NOT NULL,
    zona_minima         NUMBER(5,2)     CONSTRAINT pensum_zona_nn NOT NULL,
    codigo_prerrequisito   VARCHAR2(10),
    CONSTRAINT pensum_pk PRIMARY KEY (codigo_carrera, codigo_plan, codigo_curso),
    CONSTRAINT pensum_plan_fk FOREIGN KEY (codigo_carrera, codigo_plan)
        REFERENCES plan(cod_carrera, cod_plan),
    CONSTRAINT pensum_curso_fk FOREIGN KEY (codigo_curso)
        REFERENCES curso(id),
    CONSTRAINT pensum_prereq_fk FOREIGN KEY (codigo_prerrequisito)
        REFERENCES curso(id),
    CONSTRAINT pensum_oblig_ck CHECK (obligatorio IN ('S','N')),
    CONSTRAINT pensum_creditos_ck CHECK (num_creditos > 0),
    CONSTRAINT pensum_nota_ck CHECK (nota_aprobacion BETWEEN 0 AND 100),
    CONSTRAINT pensum_zona_ck CHECK (zona_minima BETWEEN 0 AND 100)
);

CREATE TABLE docente (
    id         INTEGER    CONSTRAINT docente_id_pk PRIMARY KEY,
    nombre     VARCHAR2(150)   CONSTRAINT docente_nombre_nn NOT NULL,
    sueldo_mensual      NUMBER(10,2)    CONSTRAINT docente_sueldo_ck 
                                        CHECK (sueldo_mensual > 0)
);

DROP TABLE docente;

CREATE TABLE edificio (
    id    VARCHAR2(10)  CONSTRAINT edificio_cod_pk PRIMARY KEY,
    nombre_edificio VARCHAR2(50)    CONSTRAINT edificio_nombre_nn NOT NULL
);

CREATE TABLE salon (
    id_edificio    VARCHAR2(10)    CONSTRAINT salon_edificio_nn NOT NULL,
    id       INTEGER    CONSTRAINT salon_id_nn NOT NULL,
    capacidad       INTEGER       CONSTRAINT salon_capacidad_ck 
                                    CHECK (capacidad > 0),
    CONSTRAINT salon_pk PRIMARY KEY (id_edificio, id),
    CONSTRAINT salon_edificio_fk FOREIGN KEY (id_edificio)
        REFERENCES edificio(id)
);

CREATE TABLE dia (
    id     INTEGER       CONSTRAINT dia_id_pk PRIMARY KEY,
    nombre_dia  VARCHAR2(15)    CONSTRAINT dia_nombre_nn NOT NULL,
    CONSTRAINT dia_num_ck CHECK (id BETWEEN 1 AND 6)
);

CREATE TABLE periodo (
    id     INTEGER    CONSTRAINT periodo_cod_pk PRIMARY KEY,
    hora_inicio     VARCHAR2(8)     CONSTRAINT periodo_ini_nn NOT NULL,
    hora_fin        VARCHAR2(8)     CONSTRAINT periodo_fin_nn NOT NULL
);

CREATE TABLE seccion (
    cod_curso       VARCHAR2(10)    CONSTRAINT seccion_curso_nn NOT NULL,
    id     VARCHAR2(5)     CONSTRAINT seccion_cod_nn NOT NULL,
    anio            INTEGER       CONSTRAINT seccion_anio_nn NOT NULL,
    ciclo           INTEGER       CONSTRAINT seccion_ciclo_ck 
                                    CHECK (ciclo IN (1,2)),
    id_docente     INTEGER    CONSTRAINT seccion_docente_nn NOT NULL,
    CONSTRAINT seccion_pk PRIMARY KEY (cod_curso, id, anio, ciclo),
    CONSTRAINT seccion_curso_fk FOREIGN KEY (cod_curso)
        REFERENCES curso(id),
    CONSTRAINT seccion_docente_fk FOREIGN KEY (id_docente)
        REFERENCES docente(id)
);

CREATE TABLE horario_seccion (
    cod_curso       VARCHAR2(10)    CONSTRAINT horario_curso_nn NOT NULL,
    id_seccion     VARCHAR2(5)     CONSTRAINT horario_seccion_nn NOT NULL,
    anio            INTEGER       CONSTRAINT horario_anio_nn NOT NULL,
    ciclo           INTEGER       CONSTRAINT horario_ciclo_nn NOT NULL,
    id_periodo     INTEGER    CONSTRAINT horario_periodo_nn NOT NULL,
    num_dia         INTEGER       CONSTRAINT horario_dia_nn NOT NULL,
    id_edificio    VARCHAR2(10)    CONSTRAINT horario_edificio_nn NOT NULL,
    id_salon       INTEGER    CONSTRAINT horario_salon_nn NOT NULL,
    CONSTRAINT horario_pk PRIMARY KEY 
        (cod_curso, id_seccion, anio, ciclo, id_periodo, num_dia),
    CONSTRAINT horario_seccion_fk FOREIGN KEY 
        (cod_curso, id_seccion, anio, ciclo)
        REFERENCES seccion(cod_curso, id, anio, ciclo),
    CONSTRAINT horario_periodo_fk FOREIGN KEY (id_periodo)
        REFERENCES periodo(id),
    CONSTRAINT horario_dia_fk FOREIGN KEY (num_dia)
        REFERENCES dia(id),
    CONSTRAINT horario_salon_fk FOREIGN KEY (id_edificio, id_salon)
        REFERENCES salon(id_edificio, id)
);

CREATE TABLE asignacion (
    carnet      VARCHAR2(15)    CONSTRAINT asign_carnet_nn NOT NULL,
    id_curso       VARCHAR2(10)    CONSTRAINT asign_curso_nn NOT NULL,
    id_seccion     VARCHAR2(5)     CONSTRAINT asign_seccion_nn NOT NULL,
    anio            INTEGER       CONSTRAINT asign_anio_nn NOT NULL,
    ciclo           INTEGER       CONSTRAINT asign_ciclo_ck 
                                    CHECK (ciclo IN (1,2)),
    zona            NUMBER(5,2)     CONSTRAINT asign_zona_ck 
                                    CHECK (zona BETWEEN 0 AND 100),
    nota            NUMBER(5,2)     CONSTRAINT asign_nota_ck 
                                    CHECK (nota BETWEEN 0 AND 100),
    CONSTRAINT asignacion_pk PRIMARY KEY 
        (carnet, id_curso, id_seccion, anio, ciclo),
    CONSTRAINT asignacion_estudiante_fk FOREIGN KEY (carnet)
        REFERENCES estudiante(carnet),
    CONSTRAINT asignacion_seccion_fk FOREIGN KEY 
        (id_curso, id_seccion, anio, ciclo)
        REFERENCES seccion(cod_curso,id, anio, ciclo)
);