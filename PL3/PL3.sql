BEGIN;

CREATE TABLE Auditoria (
    id_auditoria SERIAL PRIMARY KEY,
    nombre_tabla TEXT,
    tipo_evento TEXT,
    usuario TEXT,
    fecha timestamp
);

CREATE OR REPLACE FUNCTION fn_auditoria() RETURNS TRIGGER AS $fn_auditoria$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO auditoria (nombre_tabla, tipo_evento, usuario, fecha) 
        VALUES (TG_TABLE_NAME, 'alta', current_user, current_timestamp);
    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO auditoria (nombre_tabla, tipo_evento, usuario, fecha) 
        VALUES (TG_TABLE_NAME, 'modificacion', current_user, current_timestamp); 
    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO auditoria (nombre_tabla, tipo_evento, usuario, fecha) 
        VALUES (TG_TABLE_NAME, 'borrado', current_user, current_timestamp); 
    END IF;
    RETURN NULL;
END;
$fn_auditoria$ LANGUAGE plpgsql;


CREATE TRIGGER tg_auditoria AFTER INSERT or UPDATE or DELETE
    ON final.disco FOR EACH ROW
    EXECUTE FUNCTION fn_auditoria();

CREATE TRIGGER tg_auditoria AFTER INSERT or UPDATE or DELETE
    ON final.grupo FOR EACH ROW
    EXECUTE FUNCTION fn_auditoria();

CREATE TRIGGER tg_auditoria AFTER INSERT or UPDATE or DELETE
    ON final.usuario FOR EACH ROW
    EXECUTE FUNCTION fn_auditoria();

CREATE TRIGGER tg_auditoria AFTER INSERT or UPDATE or DELETE
    ON final.cancion FOR EACH ROW
    EXECUTE FUNCTION fn_auditoria();

CREATE TRIGGER tg_auditoria AFTER INSERT or UPDATE or DELETE
    ON final.ediciones FOR EACH ROW
    EXECUTE FUNCTION fn_auditoria();

CREATE TRIGGER tg_auditoria AFTER INSERT or UPDATE or DELETE
    ON final.generos FOR EACH ROW
    EXECUTE FUNCTION fn_auditoria();

CREATE TRIGGER tg_auditoria AFTER INSERT or UPDATE or DELETE
    ON final.usuario_desea_disco FOR EACH ROW
    EXECUTE FUNCTION fn_auditoria();

CREATE TRIGGER tg_auditoria AFTER INSERT or UPDATE or DELETE
    ON final.usuario_dispone_edicion FOR EACH ROW
    EXECUTE FUNCTION fn_auditoria();

CREATE OR REPLACE FUNCTION fn_gestionar_ediciones() RETURNS TRIGGER AS $fn_gestionar_ediciones$
BEGIN
    DELETE FROM final.usuario_desea_disco
    WHERE nombre_usuario_usuario = NEW.nombre_usuario_usuario AND titulo_disco = NEW.titulo_disco;
    RETURN NEW ;
END;
$fn_gestionar_ediciones$ LANGUAGE plpgsql;

CREATE TRIGGER trg_gestionar_ediciones BEFORE INSERT ON final.usuario_dispone_edicion
    FOR EACH ROW
    EXECUTE FUNCTION fn_gestionar_ediciones();


INSERT INTO final.grupo (nombre, url_grupo)
VALUES ('Man with a mission', 'https://Man_with_a_mission.com');

INSERT INTO final.usuario_dispone_edicion (nombre_usuario_usuario, año_edicion, año_lanzamiento_disco, titulo_disco, pais_edicion, formato_edicion, estado)
VALUES ('pedrodíaz', 1998, 1994, 'Aquarius', 'UK', 'Vinyl', 'G');


\echo Usuario Administrador
CREATE USER bilbo WITH SUPERUSER PASSWORD 'bilbo';


\echo Usuario Gestor
CREATE USER hector WITH PASSWORD 'hector';
GRANT CONNECT ON DATABASE discos TO hector;
GRANT USAGE ON SCHEMA final TO hector;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA final TO hector;


\echo Usuario Cliente
CREATE USER julian WITH PASSWORD 'julian';
GRANT CONNECT ON DATABASE discos TO julian;
GRANT USAGE ON SCHEMA final TO julian;
GRANT SELECT, INSERT ON final.usuario_dispone_edicion TO julian;
GRANT SELECT, INSERT ON final.usuario_desea_disco TO julian;

\echo Usuario Invitado
CREATE USER invitado WITH PASSWORD 'invitado';
GRANT CONNECT ON DATABASE discos TO invitado;
GRANT USAGE ON SCHEMA final TO invitado;
GRANT SELECT ON final.grupo TO invitado;
GRANT SELECT ON final.disco TO invitado;
GRANT SELECT ON final.cancion TO invitado;

SELECT * FROM final.cancion
WHERE titulo= 'Inter Shibuya - La Mafia';

SELECT * FROM final.disco
WHERE nombre_grupo = 'Feid';

COMMIT;