-- ----------------------------------------------------------
-- MDB Tools - A library for reading MS Access database files
-- Copyright (C) 2000-2011 Brian Bruns and others.
-- Files in libmdb are licensed under LGPL and the utilities under
-- the GPL, see COPYING.LIB and COPYING files respectively.
-- Check out http://mdbtools.sourceforge.net
-- ----------------------------------------------------------

SET client_encoding = 'UTF-8';

CREATE TABLE IF NOT EXISTS "actividadesold"
 (
	"id_activ"			INTEGER, 
	"id_func"			INTEGER, 
	"hteor"			INTEGER, 
	"observaciones"			VARCHAR (30), 
	"descripcion"			VARCHAR (160)
);

-- CREATE INDEXES ...
CREATE INDEX "actividadesold_id_func_idx" ON "actividadesold" ("id_func");
ALTER TABLE "actividadesold" ADD CONSTRAINT "actividadesold_pkey" PRIMARY KEY ("id_activ");

CREATE TABLE IF NOT EXISTS "actividadesold1"
 (
	"id_activ"			DOUBLE PRECISION, 
	"nombreactividad"			VARCHAR (255), 
	"id_func"			DOUBLE PRECISION, 
	"hteor"			DOUBLE PRECISION
);

-- CREATE INDEXES ...
CREATE INDEX "actividadesold1_id_activ_idx" ON "actividadesold1" ("id_activ");
CREATE INDEX "actividadesold1_id_func_idx" ON "actividadesold1" ("id_func");

CREATE TABLE IF NOT EXISTS "~tmpclp150091"
 (
	"id_adf"			VARCHAR (255), 
	"fcinicio"			TIMESTAMP WITHOUT TIME ZONE, 
	"id_instructor"			DOUBLE PRECISION, 
	"fcfin"			TIMESTAMP WITHOUT TIME ZONE, 
	"id_rh"			DOUBLE PRECISION, 
	"apto"			BOOLEAN NOT NULL, 
	"eficacia"			BOOLEAN NOT NULL, 
	"observaciones"			VARCHAR (255), 
	"fcexamen"			TIMESTAMP WITHOUT TIME ZONE, 
	"fcfinadf"			TIMESTAMP WITHOUT TIME ZONE, 
	"id_func"			INTEGER, 
	"id_encargado"			INTEGER
);

-- CREATE INDEXES ...
CREATE INDEX "~tmpclp150091_id_adf_idx" ON "~tmpclp150091" ("id_adf");
CREATE INDEX "~tmpclp150091_id_encargado_idx" ON "~tmpclp150091" ("id_encargado");
CREATE INDEX "~tmpclp150091_id_func_idx" ON "~tmpclp150091" ("id_func");
CREATE INDEX "~tmpclp150091_id_instructor_idx" ON "~tmpclp150091" ("id_instructor");
CREATE INDEX "~tmpclp150091_id_rh_idx" ON "~tmpclp150091" ("id_rh");

CREATE TABLE IF NOT EXISTS "asistenciacursos"
 (
	"id_rh"			DOUBLE PRECISION, 
	"id_adf"			VARCHAR (255), 
	"apto"			BOOLEAN NOT NULL, 
	"eficacia"			BOOLEAN NOT NULL, 
	"id_func"			DOUBLE PRECISION, 
	"fcinicio"			TIMESTAMP WITHOUT TIME ZONE, 
	"id_encargado"			DOUBLE PRECISION, 
	"id_instructor"			DOUBLE PRECISION, 
	"fcfin"			TIMESTAMP WITHOUT TIME ZONE
);

-- CREATE INDEXES ...
CREATE INDEX "asistenciacursos_id_adf_idx" ON "asistenciacursos" ("id_adf");
CREATE INDEX "asistenciacursos_id_func_idx" ON "asistenciacursos" ("id_func");
CREATE INDEX "asistenciacursos_id_rh_idx" ON "asistenciacursos" ("id_rh");

CREATE TABLE IF NOT EXISTS "cursos_funciones"
 (
	"id_adf"			VARCHAR (255), 
	"id_func"			DOUBLE PRECISION, 
	"fcinicio"			TIMESTAMP WITHOUT TIME ZONE, 
	"id_encargado"			DOUBLE PRECISION, 
	"id_instructor"			DOUBLE PRECISION, 
	"fcfin"			TIMESTAMP WITHOUT TIME ZONE, 
	"id_rh"			DOUBLE PRECISION, 
	"apto"			BOOLEAN NOT NULL, 
	"eficacia"			BOOLEAN NOT NULL
);

-- CREATE INDEXES ...
CREATE INDEX "cursos_funciones_id_adf_idx" ON "cursos_funciones" ("id_adf");
CREATE INDEX "cursos_funciones_id_func_idx" ON "cursos_funciones" ("id_func");
CREATE INDEX "cursos_funciones_id_rh_idx" ON "cursos_funciones" ("id_rh");

CREATE TABLE IF NOT EXISTS "descrcontratos"
 (
	"contrato"			DOUBLE PRECISION, 
	"desccontrato"			VARCHAR (255)
);

-- CREATE INDEXES ...

CREATE TABLE IF NOT EXISTS "funciones"
 (
	"id_func"			INTEGER, 
	"nombrefuncion"			VARCHAR (60), 
	"hoja revision"			VARCHAR (255)
);

-- CREATE INDEXES ...
ALTER TABLE "funciones" ADD CONSTRAINT "funciones_pkey" PRIMARY KEY ("id_func");

CREATE TABLE IF NOT EXISTS "horascursosemana"
 (
	"periodo"			DOUBLE PRECISION, 
	"id_rh"			DOUBLE PRECISION, 
	"id_adf"			VARCHAR (255), 
	"id_func"			INTEGER, 
	"funcion"			VARCHAR (255), 
	"hrealizadas"			DOUBLE PRECISION, 
	"area"			VARCHAR (255), 
	"apto"			VARCHAR (255), 
	"eficacia"			VARCHAR (255), 
	"observaciones"			VARCHAR (255), 
	"conocimiento"			INTEGER, 
	"rendimiento"			INTEGER
);
COMMENT ON COLUMN "horascursosemana"."conocimiento" IS 'Valoración 1 a 4';
COMMENT ON COLUMN "horascursosemana"."rendimiento" IS 'Valoración 1 a 3';

-- CREATE INDEXES ...
CREATE INDEX "horascursosemana_id_adf_idx" ON "horascursosemana" ("id_adf");
CREATE INDEX "horascursosemana_id_func_idx" ON "horascursosemana" ("id_func");
CREATE INDEX "horascursosemana_id_rh_idx" ON "horascursosemana" ("id_rh");

CREATE TABLE IF NOT EXISTS "~tmpclp323381"
 (
	"id_rh"			INTEGER, 
	"apellidosnombre"			VARCHAR (35), 
	"contrato"			INTEGER, 
	"fcnac"			TIMESTAMP WITHOUT TIME ZONE, 
	"fcantig"			DATE, 
	"area"			VARCHAR (255), 
	"mo"			VARCHAR (4), 
	"nivel"			VARCHAR (10), 
	"rol"			VARCHAR (10), 
	"turno"			VARCHAR (255)
);

-- CREATE INDEXES ...
CREATE INDEX "~tmpclp323381_primarykey_idx" ON "~tmpclp323381" ("id_rh");
ALTER TABLE "~tmpclp323381" ADD CONSTRAINT "~tmpclp323381_pkey" PRIMARY KEY ("id_rh");

CREATE TABLE IF NOT EXISTS "area"
 (
	"area"			VARCHAR (255), 
	"id"			SERIAL
);

-- CREATE INDEXES ...
ALTER TABLE "area" ADD CONSTRAINT "area_pkey" PRIMARY KEY ("id");

CREATE TABLE IF NOT EXISTS "t_planesaccion"
 (
	"fechacreacion"			TIMESTAMP WITHOUT TIME ZONE, 
	"descripcion"			VARCHAR (255), 
	"estado"			VARCHAR (255), 
	"fechalimite"			TIMESTAMP WITHOUT TIME ZONE, 
	"relacionadocon"			VARCHAR (255), 
	"id_plan"			VARCHAR (255), 
	"responsable"			VARCHAR (255), 
	"id_responsable"			INTEGER
);

-- CREATE INDEXES ...
CREATE INDEX "t_planesaccion_id_planv1_idx" ON "t_planesaccion" ();

CREATE TABLE IF NOT EXISTS "t_seguimientoaccion"
 (
	"id_seguimiento"			SERIAL, 
	"fecha"			TIMESTAMP WITHOUT TIME ZONE, 
	"acción"			VARCHAR (255), 
	"id_plan"			VARCHAR (255), 
	"progreso"			INTEGER, 
	"plazo"			TIMESTAMP WITHOUT TIME ZONE, 
	"responsable"			VARCHAR (255)
);

-- CREATE INDEXES ...
CREATE INDEX "t_seguimientoaccion_id_plan_idx" ON "t_seguimientoaccion" ("id_plan");
ALTER TABLE "t_seguimientoaccion" ADD CONSTRAINT "t_seguimientoaccion_pkey" PRIMARY KEY ("id_seguimiento");

CREATE TABLE IF NOT EXISTS "tblcomiteadf"
 (
	"id_rh"			INTEGER, 
	"apellidosnombre"			VARCHAR (35), 
	"area"			VARCHAR (255), 
	"puesto"			TEXT, 
	"email"			VARCHAR (100), 
	"email2"			VARCHAR (100)
);

-- CREATE INDEXES ...

CREATE TABLE IF NOT EXISTS "tblasistenciacomite"
 (
	"periodo"			INTEGER, 
	"asistio"			BOOLEAN NOT NULL, 
	"id_rh"			INTEGER
);

-- CREATE INDEXES ...

CREATE TABLE IF NOT EXISTS "mt"
 (
	"id_rh"			DOUBLE PRECISION, 
	"apellidosnombre"			VARCHAR (255), 
	"situ"			VARCHAR (255), 
	"nº"			DOUBLE PRECISION, 
	"s"			VARCHAR (255), 
	"centro de produ"			VARCHAR (255), 
	"fcantig"			TIMESTAMP WITHOUT TIME ZONE, 
	"contrato"			DOUBLE PRECISION, 
	"fecha fin"			TIMESTAMP WITHOUT TIME ZONE, 
	"puesto"			VARCHAR (255), 
	"mo"			VARCHAR (255), 
	"area"			VARCHAR (255), 
	"nivel"			VARCHAR (255), 
	"rol"			VARCHAR (255)
);

-- CREATE INDEXES ...
CREATE INDEX "mt_id_rh_idx" ON "mt" ("id_rh");

CREATE TABLE IF NOT EXISTS "adf"
 (
	"id_adf"			VARCHAR (255), 
	"fcinicio"			TIMESTAMP WITHOUT TIME ZONE, 
	"id_encargado"			INTEGER, 
	"id_instructor"			DOUBLE PRECISION, 
	"id_func"			INTEGER, 
	"fcfin"			TIMESTAMP WITHOUT TIME ZONE, 
	"id_rh"			DOUBLE PRECISION, 
	"apto"			BOOLEAN NOT NULL, 
	"eficacia"			BOOLEAN NOT NULL, 
	"observaciones"			VARCHAR (255), 
	"fcexamen"			TIMESTAMP WITHOUT TIME ZONE, 
	"fcfinadf"			TIMESTAMP WITHOUT TIME ZONE, 
	"fcimpresion"			TIMESTAMP WITHOUT TIME ZONE, 
	"periodocierre"			INTEGER
);

-- CREATE INDEXES ...
CREATE INDEX "adf_id_adf_idx" ON "adf" ("id_adf");
CREATE INDEX "adf_id_encargado_idx" ON "adf" ("id_encargado");
CREATE INDEX "adf_id_func_idx" ON "adf" ("id_func");
CREATE INDEX "adf_id_instructor_idx" ON "adf" ("id_instructor");
CREATE INDEX "adf_id_rh_idx" ON "adf" ("id_rh");

CREATE TABLE IF NOT EXISTS "funcactiv"
 (
	"id_func"			DOUBLE PRECISION, 
	"id_activ"			DOUBLE PRECISION, 
	"seccionactividades"			VARCHAR (255), 
	"hteor"			DOUBLE PRECISION, 
	"revisión 09/2025"			VARCHAR (255)
);

-- CREATE INDEXES ...
CREATE INDEX "funcactiv_id_activ_idx" ON "funcactiv" ("id_activ");
CREATE INDEX "funcactiv_id_func_idx" ON "funcactiv" ("id_func");

CREATE TABLE IF NOT EXISTS "tblareascursos"
 (
	"nombreareaformación"			VARCHAR (255), 
	"idarea"			INTEGER
);

-- CREATE INDEXES ...

CREATE TABLE IF NOT EXISTS "tblformadores"
 (
	"apyno"			VARCHAR (255), 
	"especialidad"			VARCHAR (255), 
	"interno"			BOOLEAN NOT NULL, 
	"id"			INTEGER
);

-- CREATE INDEXES ...
ALTER TABLE "tblformadores" ADD CONSTRAINT "tblformadores_pkey" PRIMARY KEY ("id");

CREATE TABLE IF NOT EXISTS "tblplanformacion"
 (
	"accionformativa"			VARCHAR (255), 
	"prioridad"			VARCHAR (255), 
	"ext/int"			VARCHAR (255), 
	"año"			INTEGER
);

-- CREATE INDEXES ...

CREATE TABLE IF NOT EXISTS "tblidiomas"
 (
	"ididioma"			INTEGER, 
	"nombreidioma"			VARCHAR (255)
);

-- CREATE INDEXES ...

CREATE TABLE IF NOT EXISTS "tblaccionformativa"
 (
	"areaformacion"			VARCHAR (255), 
	"nombrecurso"			VARCHAR (255), 
	"entidadponente"			VARCHAR (255), 
	"lugar"			VARCHAR (255), 
	"dptosolicitante"			VARCHAR (255), 
	"respdptosolicitante"			VARCHAR (255), 
	"resprrhh"			VARCHAR (255), 
	"aprobadodireccion"			VARCHAR (255), 
	"idaccion"			INTEGER, 
	"horas"			INTEGER, 
	"fechainicio"			TIMESTAMP WITHOUT TIME ZONE, 
	"fechafin"			TIMESTAMP WITHOUT TIME ZONE, 
	"coste"			INTEGER, 
	"fecha"			TIMESTAMP WITHOUT TIME ZONE, 
	"observaciones"			VARCHAR (255)
);

-- CREATE INDEXES ...

CREATE TABLE IF NOT EXISTS "tblsolicitudformacion"
 (
	"id_solicitud"			INTEGER, 
	"fechassolicitud"			TIMESTAMP WITHOUT TIME ZONE, 
	"tipoformacion"			VARCHAR (255), 
	"areaformacion"			VARCHAR (255), 
	"nombrecurso"			VARCHAR (255), 
	"entidadponente"			VARCHAR (255), 
	"fechainicio"			TIMESTAMP WITHOUT TIME ZONE, 
	"fechafin"			TIMESTAMP WITHOUT TIME ZONE, 
	"horas"			INTEGER, 
	"lugar"			VARCHAR (255), 
	"coste"			INTEGER, 
	"dptosolicitante"			VARCHAR (255), 
	"id_responsabledpto"			VARCHAR (255), 
	"observaciones"			TEXT, 
	"estado"			VARCHAR (255), 
	"fechaaprobrrhh"			TIMESTAMP WITHOUT TIME ZONE, 
	"fechaaprobdireccion"			TIMESTAMP WITHOUT TIME ZONE, 
	"id_aprobadorrrhh"			INTEGER, 
	"id_aprobadordireccion"			INTEGER, 
	"fechaaprobresponsable"			TIMESTAMP WITHOUT TIME ZONE, 
	"pendienteenviar"			BOOLEAN NOT NULL, 
	"pendienteaprobar"			BOOLEAN NOT NULL, 
	"fecharealizacion"			TIMESTAMP WITHOUT TIME ZONE
);
COMMENT ON COLUMN "tblsolicitudformacion"."id_solicitud" IS 'Nº de solicitud';
COMMENT ON COLUMN "tblsolicitudformacion"."fechassolicitud" IS 'Fecha de creación';
COMMENT ON COLUMN "tblsolicitudformacion"."tipoformacion" IS '"Mejora Desempeño" / "Mejora Información"';
COMMENT ON COLUMN "tblsolicitudformacion"."areaformacion" IS 'Área temática';
COMMENT ON COLUMN "tblsolicitudformacion"."nombrecurso" IS 'Nombre del curso';
COMMENT ON COLUMN "tblsolicitudformacion"."entidadponente" IS 'Proveedor formativo';
COMMENT ON COLUMN "tblsolicitudformacion"."horas" IS 'Total horas';
COMMENT ON COLUMN "tblsolicitudformacion"."dptosolicitante" IS 'Vinculable a MT.Area';
COMMENT ON COLUMN "tblsolicitudformacion"."id_responsabledpto" IS 'Quién firma';
COMMENT ON COLUMN "tblsolicitudformacion"."estado" IS '"Pendiente" / "Aprobada" / "Denegada"/"Realizada"';

-- CREATE INDEXES ...
CREATE INDEX "tblsolicitudformacion_id_aprobadordireccion_idx" ON "tblsolicitudformacion" ("id_aprobadordireccion");
CREATE INDEX "tblsolicitudformacion_id_aprobadorrrhh_idx" ON "tblsolicitudformacion" ("id_aprobadorrrhh");
CREATE INDEX "tblsolicitudformacion_id_responsabledpto_idx" ON "tblsolicitudformacion" ("id_responsabledpto");
CREATE INDEX "tblsolicitudformacion_id_solicitud_idx" ON "tblsolicitudformacion" ("id_solicitud");

CREATE TABLE IF NOT EXISTS "tblsolicitudpersonal"
 (
	"id_linea"			SERIAL, 
	"id_solicitud"			INTEGER, 
	"id_rh"			INTEGER, 
	"id_func"			INTEGER, 
	"asistio"			BOOLEAN NOT NULL, 
	"valoracion"			INTEGER, 
	"observaciones"			TEXT
);

-- CREATE INDEXES ...
CREATE INDEX "tblsolicitudpersonal_id_func_idx" ON "tblsolicitudpersonal" ("id_func");
CREATE INDEX "tblsolicitudpersonal_id_rh_idx" ON "tblsolicitudpersonal" ("id_rh");
CREATE INDEX "tblsolicitudpersonal_id_solicitud_idx" ON "tblsolicitudpersonal" ("id_solicitud");
ALTER TABLE "tblsolicitudpersonal" ADD CONSTRAINT "tblsolicitudpersonal_pkey" PRIMARY KEY ("id_linea");

CREATE TABLE IF NOT EXISTS "tblformacion"
 (
	"id_formacion"			SERIAL, 
	"id_solicitud"			INTEGER, 
	"fechareal"			TIMESTAMP WITHOUT TIME ZONE, 
	"id_instructor"			INTEGER, 
	"id_encargado"			INTEGER, 
	"estado"			VARCHAR (255), 
	"observaciones"			TEXT
);
COMMENT ON COLUMN "tblformacion"."id_solicitud" IS 'De donde Viene';
COMMENT ON COLUMN "tblformacion"."fechareal" IS 'Cuando se impartió realmente';
COMMENT ON COLUMN "tblformacion"."id_instructor" IS 'Quién la impartió';
COMMENT ON COLUMN "tblformacion"."estado" IS '"Prevista" / "Impartida" / "Cancelada"';

-- CREATE INDEXES ...
CREATE INDEX "tblformacion_id_encargado_idx" ON "tblformacion" ("id_encargado");
CREATE INDEX "tblformacion_id_formacion_idx" ON "tblformacion" ("id_formacion");
CREATE INDEX "tblformacion_id_instructor_idx" ON "tblformacion" ("id_instructor");
CREATE INDEX "tblformacion_id_solicitud_idx" ON "tblformacion" ("id_solicitud");
ALTER TABLE "tblformacion" ADD CONSTRAINT "tblformacion_pkey" PRIMARY KEY ("id_formacion");

CREATE TABLE IF NOT EXISTS "tblformacionpersonal"
 (
	"id_linea"			SERIAL, 
	"id_formacion"			INTEGER, 
	"id_rh"			INTEGER, 
	"id_func"			INTEGER, 
	"apto"			BOOLEAN NOT NULL, 
	"observaciones"			TEXT
);

-- CREATE INDEXES ...
CREATE INDEX "tblformacionpersonal_id_formacion_idx" ON "tblformacionpersonal" ("id_formacion");
CREATE INDEX "tblformacionpersonal_id_func_idx" ON "tblformacionpersonal" ("id_func");
CREATE INDEX "tblformacionpersonal_id_linea_idx" ON "tblformacionpersonal" ("id_linea");
CREATE INDEX "tblformacionpersonal_id_rh_idx" ON "tblformacionpersonal" ("id_rh");
ALTER TABLE "tblformacionpersonal" ADD CONSTRAINT "tblformacionpersonal_pkey" PRIMARY KEY ("id_linea");

CREATE TABLE IF NOT EXISTS "tblplanformacion 08062026"
 (
	"año"			INTEGER, 
	"accionformativa"			VARCHAR (255), 
	"prioridad"			VARCHAR (255), 
	"ext/int"			VARCHAR (255)
);

-- CREATE INDEXES ...

CREATE TABLE IF NOT EXISTS "tblvaloracionformacion"
 (
	"organizacion"			INTEGER, 
	"profesorado"			INTEGER, 
	"medios didácticos / documentación"			INTEGER, 
	"aprovechamiento"			INTEGER, 
	"autoevaluacion"			INTEGER, 
	"observaciones"			TEXT, 
	"id_valoracion"			SERIAL, 
	"id_linea"			INTEGER
);
COMMENT ON COLUMN "tblvaloracionformacion"."id_linea" IS 'Persona evaluada';

-- CREATE INDEXES ...
CREATE INDEX "tblvaloracionformacion_id_linea_idx" ON "tblvaloracionformacion" ("id_linea");
CREATE INDEX "tblvaloracionformacion_id_valoracion_idx" ON "tblvaloracionformacion" ("id_valoracion");

CREATE TABLE IF NOT EXISTS "adf_pendientesimprimir"
 (
	"id_adf"			VARCHAR (255), 
	"fcinicio"			TIMESTAMP WITHOUT TIME ZONE, 
	"pendienteimprimir"			BOOLEAN NOT NULL, 
	"id_encargado"			INTEGER, 
	"id_func"			INTEGER, 
	"id_rh"			DOUBLE PRECISION, 
	"apyno"			VARCHAR (255), 
	"id_instructor"			INTEGER, 
	"nom_funcion"			VARCHAR (255), 
	"nom_encargado"			VARCHAR (255), 
	"nom_instructor"			VARCHAR (255), 
	"fcimpresion"			TIMESTAMP WITHOUT TIME ZONE
);

-- CREATE INDEXES ...
CREATE INDEX "adf_pendientesimprimir_id_adf_idx" ON "adf_pendientesimprimir" ("id_adf");
CREATE INDEX "adf_pendientesimprimir_id_encargado_idx" ON "adf_pendientesimprimir" ("id_encargado");
CREATE INDEX "adf_pendientesimprimir_id_func_idx" ON "adf_pendientesimprimir" ("id_func");
CREATE INDEX "adf_pendientesimprimir_id_instructor_idx" ON "adf_pendientesimprimir" ("id_instructor");
CREATE INDEX "adf_pendientesimprimir_id_rh_idx" ON "adf_pendientesimprimir" ("id_rh");


-- CREATE Relationships ...
-- Relationship from "Cursos_Funciones" ("id_func") to "ActividadesOLD"("id_func") does not enforce integrity.
