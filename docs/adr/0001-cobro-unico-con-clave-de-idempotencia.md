# ADR-0001: Cobro único con clave de idempotencia

- **Estado:** aceptada
- **Fecha:** 2026-12-01
- **Reto del proyecto:** evitar que a un donante se le cobre dos veces.

## Contexto

DonaU cobra cada mes los aportes recurrentes. Hay dos situaciones donde un donante podría pagar doble: (1) el cobro llega a la pasarela pero la respuesta se pierde en la red, y el sistema reintenta; (2) el proceso mensual se ejecuta dos veces por error. Un cobro doble es un daño económico y de confianza que la fundación no puede reparar con unos milisegundos más de latencia.

## Decisión

Cada cobro tiene una **clave única formada por la suscripción y el periodo** (por ejemplo, `suscripcion-42:2026-12`). La clave se guarda en la base de datos con una restricción `UNIQUE` y se envía a la pasarela en el encabezado `Idempotency-Key`. Antes de cobrar, la API revisa si la clave ya existe; si no hubo respuesta, **consulta el estado** del cobro con esa misma clave y reintenta con la misma clave, nunca con una nueva. Todo el registro se hace dentro de una transacción.

La API base ya usa este mismo patrón en pequeño: transacción más restricción `UNIQUE` como última barrera, y responde 409 si hay duplicado. El cobro mensual completo se construye en el Hito 2.

## Alternativas descartadas

| Alternativa | Lo bueno | Por qué se descartó |
|---|---|---|
| Cobrar sin verificar y reintentar a ciegas | Es lo más simple y rápido de hacer | Si la respuesta se pierde, el reintento cobra dos veces. Es justo el problema que hay que evitar |
| Confiar solo en la idempotencia de la pasarela | Menos código propio | Depende de un tercero: no sabemos si la pasarela real la soporta y no podemos comprobarlo. Además no cubre que el proceso mensual corra dos veces |
| Cola con entrega "exactamente una vez" (por ejemplo Kafka) | Garantía fuerte en teoría | Demasiado compleja y cara para una `t3.micro` y para el volumen de una fundación |

## Consecuencias

- **A favor:** no se cobra doble aunque haya reintentos, caídas o procesos repetidos; la restricción `UNIQUE` funciona aunque falle el código.
- **En contra:** más complejidad (hay que guardar y consultar claves) y unos milisegundos extra por cobro.

## RNF que la justifica

[RNF-4](../rnf.md) (cero cobros duplicados) y [RNF-8](../rnf.md) (la conciliación detecta cualquier diferencia que se escape).

## Evento que obligaría a revertirla

Si el volumen sube a más de 50.000 cobros al mes y la verificación de claves hace que el proceso mensual pase de 15 minutos, o si la pasarela real ofrece una garantía propia que se compruebe con pruebas. En ese caso se escribe un ADR nuevo que reemplace a este.
