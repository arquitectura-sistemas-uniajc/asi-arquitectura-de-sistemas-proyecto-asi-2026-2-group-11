# ADR-0004: Una sola EC2 con Docker Compose en una subred pública

- **Estado:** aceptada
- **Fecha:** 2026-12-01

## Contexto

Hay que desplegar la aplicación (proxy, API y base de datos) en AWS con un presupuesto de 1 USD al mes y entenderla lo suficiente como para defenderla en vivo. El paquete base del curso ya trae un `docker-compose.yml` que funciona igual en el computador y en la nube.

## Decisión

Una instancia **EC2 `t3.micro`** (Ubuntu 24.04, disco de 10 GiB) en la **subred pública** de una VPC propia, con una IP pública que cambia cada vez que se enciende. Los tres contenedores corren con Docker Compose. La instancia se deja **detenida** cuando no se usa. No se crea NAT Gateway. Ver el [diagrama de despliegue](../arquitectura/despliegue.png).

## Alternativas descartadas

| Alternativa | Lo bueno | Por qué se descartó |
|---|---|---|
| Base de datos gestionada (RDS) | Respaldos y recuperación automáticos | Cobra por hora mientras está encendida y se pasa del presupuesto de 1 USD al mes |
| ECS con Fargate | No se administra el servidor | Más conceptos que configurar y, sin NAT, hay que darle IP pública a cada tarea; más caro y más difícil de explicar |
| Elastic Beanstalk | Despliegue con pocos pasos | Esconde la red y los grupos de seguridad, que son justo lo que hay que mostrar y defender |
| NAT Gateway para la subred privada | Permite salida a internet desde subredes privadas | Cobra por hora aunque no se use; hoy no hay nada en la subred privada |

## Consecuencias

- **A favor:** costo mínimo (casi todo el gasto es el disco mientras está detenida), igual que el entorno local y fácil de defender.
- **En contra:** una sola máquina es un punto único de falla; la IP cambia en cada encendido; no hay réplicas ni respaldos automáticos todavía.

## RNF que la justifica

[RNF-7](../rnf.md) (costo ≤ 1 USD al mes) y [RNF-6](../rnf.md) (se puede recrear la instancia con `user-data.sh` y restaurar un respaldo).

## Evento que obligaría a revertirla

Si la disponibilidad medida queda por debajo de 99,5 % en dos meses seguidos o si el RPO de 24 horas deja de ser aceptable para la fundación. Entonces se pasa a una base gestionada (RDS) o a una IP elástica con réplica, con un ADR nuevo que reemplace a este.
