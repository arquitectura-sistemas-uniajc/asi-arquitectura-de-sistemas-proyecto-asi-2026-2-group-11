# ADR-0003: Un solo puerto publicado y redes internas

- **Estado:** aceptada
- **Fecha:** 2026-12-01

## Contexto

DonaU maneja datos de donantes y cobros. La base de datos y la API no deben ser alcanzables desde internet: un atacante que conozca la IP pública de la instancia no debería poder ni intentar conectarse a la base.

## Decisión

1. Solo el **proxy (Nginx)** publica un puerto: el 80.
2. La API (3000) y la base (5432) **no tienen `ports:`** en el `docker-compose.yml`.
3. Las redes de Docker `aplicacion` y `datos` son `internal: true`: el proxy ve a la API pero no a la base, y esas redes no tienen salida a internet.
4. El grupo de seguridad `sg-donau-web` solo abre el 80 (desde cualquier lugar) y el 22 (solo desde la IP del administrador).

Así hay dos barreras independientes (grupo de seguridad y Docker) más una tercera de redes. El detalle está en [red.md](../arquitectura/red.md).

## Alternativas descartadas

| Alternativa | Lo bueno | Por qué se descartó |
|---|---|---|
| Publicar también la API (puerto 3000) | Más fácil probar la API directamente | Cualquiera podría saltarse el proxy y atacar la API sin filtros |
| Publicar la base con una clave fuerte | Se puede mirar con un cliente desde el computador | La clave deja de ser la única defensa y hay escaneos automáticos buscando el 5432 abierto. Para mirar datos se entra por SSH |
| Bastión o VPN para administrar | Más seguro que SSH directo | Agrega otra instancia o servicio con costo; limitar el 22 a la IP del administrador es suficiente por ahora |

## Consecuencias

- **A favor:** la superficie de ataque es un solo puerto web; si falla una barrera, la otra sigue protegiendo.
- **En contra:** la API no puede llamar a internet (pasarela y correo) hasta que se habilite una salida controlada; y si cambia la IP del administrador hay que editar la regla del 22.

## RNF que la justifica

[RNF-5](../rnf.md) (cero puertos internos alcanzables desde internet).

## Evento que obligaría a revertirla

Cuando la API necesite hablar con la pasarela y el correo reales (Hito 2): hará falta una salida para la red de la API. También si se agrega un balanceador o una base gestionada (RDS). En ambos casos se escribe un ADR nuevo con las reglas nuevas.
