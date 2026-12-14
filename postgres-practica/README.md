# Práctica de PostgreSQL en Docker

## ¿Qué diferencia hay entre una imagen y un contenedor?

La imagen es como una plantilla que no cambia

El contenedor es una copia en marcha de esa imagen. A partir de la misma imagen se crea y borra varios contenedores durante la practica

## ¿Qué pasó en el experimento del paso 4 y por qué?

Tras borrar el contenedor y crearlo de nuevo, la base de datos eventos habia desaparecido por que los datos ya estaban dentro del contenedor

Con un volumen los datos se guardan fuera del contenedor. Al borrarlo y crear uno nuevo con el mismo volumen, los eventos seguían ahí. El contenedor es desechable, los datos tienen que ir en un volumen.

## ¿Por qué DBeaver se conecta a localhost y Adminer a db?

DBeaver se ejecuta en mi Mac, fuera de Docker. Entra por el puerto 5432 que se abre con "5432:5432"
Adminer se ejecuta en otro contenedor

## ¿Qué tres diferencias has notado entre PostgreSQL y MySQL?

1. Para los id automáticos se usa `SERIAL` en vez de `AUTO_INCREMENT`.
2. Existe `RETURNING`, que devuelve el id del registro que acabas de insertar sin hacer otra consulta.
3. En la consola psql se usan comandos con barra: `\l` para ver bases, `\c` para cambiar de base y `\dt` para ver tablas, en vez de `SHOW DATABASES` o `USE`.

## Medidas (ejercicio 5)

- Memoria de PostgreSQL en reposo: 131,9 MiB
- Imagen postgres:17: 671 MB en disco (173 MB de descarga)
