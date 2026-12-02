# ADR-0002: Una sola API (monolito modular), sin cola ni microservicios

- **Estado:** aceptada
- **Fecha:** 2026-12-01

## Contexto

La primera versión del C2 del grupo tenía una cola de mensajes (Redis o RabbitMQ), un worker de cobros, un servicio de conciliación y un generador de certificados, todos como contenedores aparte. El paquete base del curso trae tres contenedores (proxy, API y base de datos) y se despliega en una sola `t3.micro` de 1 GiB de memoria con un presupuesto de 1 USD al mes.

## Decisión

El backend es **una sola API en Node.js con Express**, organizada por módulos: donaciones, suscripciones, planificador de cobros mensuales, receptor de webhooks, conciliación y certificados (ver el [C3](../arquitectura/c3-componentes.png)). El planificador y la conciliación corren dentro de la misma API con `node-cron`. No hay cola ni worker aparte.

## Alternativas descartadas

| Alternativa | Lo bueno | Por qué se descartó |
|---|---|---|
| Microservicios (un servicio por función) | Se escala y se despliega cada pieza por separado | Cada servicio es un proceso más en 1 GiB de memoria y más cosas que aprender y desplegar; el volumen de una fundación no lo exige |
| Cola (Redis o RabbitMQ) más worker de cobros | Aguanta picos de cobros y reintenta con calma | Agrega dos contenedores que consumen memoria y se pueden caer. Para unos cientos de cobros al mes, un ciclo dentro de la API es suficiente |

## Consecuencias

- **A favor:** menos piezas que desplegar, menos memoria y menos costo; un solo lugar donde mirar los registros.
- **En contra:** si el cobro mensual consume mucha CPU, puede hacer lenta la API en ese rato; y si la API se cae, también se detiene el planificador.

## RNF que la justifica

[RNF-7](../rnf.md) (costo, una sola instancia pequeña) y [RNF-3](../rnf.md) (menos piezas que fallen).

## Evento que obligaría a revertirla

Si durante el cobro mensual el p95 de `GET /api/items` supera 300 ms, o el cobro tarda más de 15 minutos. Entonces se separa un worker con su cola y se escribe un ADR nuevo.
