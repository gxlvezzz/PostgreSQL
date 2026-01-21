import psycopg2

def main():
    try:
        (host, port, user, password, database) = ask_conn_parameters()
        connstring = f'host={host} port={port} user={user} password={password} dbname={database}'
        conn=psycopg2.connect(connstring)
        cur=conn.cursor()

        # Solicitar datos al usuario
        grupo = input("Nombre del grupo: ")
        url_grupo = input("Url del grupo: ")
        titulo_disco = input("Título del disco: ")
        año_lanzamiento = int(input("Año de lanzamiento del disco: "))
        url_portada = input("URL de la portada del disco: ")
        
        canciones = []
        while True:
            titulo_cancion = input("Título de la cancion ( o deja vacío para terminar): ")
            if titulo_cancion == "":
                break
            duracion = input("Duración de la canción (formato HH:MM:SS): ")
            canciones.append((titulo_cancion, duracion))
        # Iniciar transacción
        conn.autocommit = False

        # 1. Insertar Grupo (si no existe)
        cur.execute("""
            DO $$
            BEGIN
                IF NOT EXISTS (
                    SELECT 1 FROM final.grupo WHERE nombre = %s
                ) THEN
                    INSERT INTO final.grupo (nombre, url_grupo)
                    VALUES (%s, %s);
                END IF;
            END $$;
        """, (grupo, grupo, url_grupo))
        
        # 2. Insertar Disco
        cur.execute("""
            INSERT INTO final.disco (titulo_disco, año_lanzamiento, url_portada, nombre_grupo)
            VALUES (%s, %s, %s, %s)
            ON CONFLICT DO NOTHING;
        """, (titulo_disco, año_lanzamiento, url_portada, grupo))
        
        # 3. Insertar Canciones
        for cancion in canciones:
                cur.execute("""
                    INSERT INTO final.cancion ( titulo_cancion, titulo_disco, año_lanzamiento_disco, duracion)
                    VALUES(%s, %s, %s, %s)
                    ON CONFLICT DO NOTHING;
                """, (cancion[0], titulo_disco, año_lanzamiento, cancion[1]))
        
        # Confirmar la transacción
        conn.commit()
        print(" ¡Grupo, disco y canciones insertados correctamente!")

        query= """
                SELECT final.usuario.nombre, COUNT(DISTINCT final.usuario_dispone_edicion.titulo_disco) AS num_discos
                FROM final.usuario
                JOIN final.usuario_dispone_edicion ON final.usuario.nombre_usuario = final.usuario_dispone_edicion.nombre_usuario_usuario
                GROUP BY final.usuario.nombre
                ORDER BY num_discos DESC
                LIMIT 1;
               """
        cur.execute(query)
        for record in cur.fetchall():
            print(record)
        cur.close
        conn.close
    except KeyboardInterrupt:
        print('chingas a tu puta madre')
    finally:
        print('Programa finalizado :, negro')

def ask_conn_parameters():
    host = 'localhost'
    port = ask_port('TCP port number: ')
    user = 'bilbo'
    password= 'bilbo'
    database= 'discos'
    return(host, port, user, password, database)

def ask_port(prompt):
    while True:
        try:
            port = int(input(prompt))
            if 1 <= port <= 65535:
                return port
            else:
                print("Por favor, ingresa un número de puerto válido entre 1 y 65535.")
        except ValueError:
            print("Error: Debes ingresar un número entero para el puerto.")

main()