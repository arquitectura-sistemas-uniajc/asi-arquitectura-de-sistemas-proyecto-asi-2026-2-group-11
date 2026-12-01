# Despliegue en AWS

> **Estado del documento:** plantilla lista. Los campos marcados con **COMPLETAR** se llenan con los datos reales después de desplegar (guía: parte E de [MANUAL.md](../MANUAL.md)). Las capturas van en `docs/despliegue/` (ver [despliegue/LEEME.md](despliegue/LEEME.md)).

- **Región:** us-east-2 (Ohio)
- **Fecha del despliegue:** COMPLETAR (AAAA-MM-DD)
- **Recursos:** `donau-vpc`, `sg-donau-web`, `donau-web` (t3.micro)
- **Estado actual:** COMPLETAR (debe decir: detenida; la IP pública cambia cada vez que se enciende)

## Arquitectura de despliegue

Diagrama de despliegue: VPC, subredes, EC2 y los contenedores `proxy`, `api` y `db`.

![Diagrama de despliegue](arquitectura/despliegue.png)

Fuente editable: [despliegue.drawio](arquitectura/despliegue.drawio). El plan de red está en [red.md](arquitectura/red.md).

## Grupo de seguridad

Grupo `sg-donau-web`. No hay reglas para los puertos 3000 ni 5432.

| Tipo | Puerto | Origen | Justificación |
|---|---|---|---|
| HTTP | 80 | 0.0.0.0/0 | Los usuarios entran a la aplicación; es el único puerto publicado |
| SSH | 22 | IP del administrador (My IP, `/32`) | Solo el equipo del administrador administra el servidor |

## Prueba de aislamiento

Se hacen desde el computador (no desde el servidor), con la instancia encendida y **la IP visible en la captura**.

| Prueba | Resultado esperado | Resultado obtenido | Captura |
|---|---|---|---|
| `curl http://IP/api/health` | 200 OK | COMPLETAR | ![](despliegue/prueba-health.png) |
| `curl IP:3000` | timeout | COMPLETAR | ![](despliegue/prueba-3000.png) |
| `Test-NetConnection IP -Port 5432` | False | COMPLETAR | ![](despliegue/prueba-5432.png) |

## Evidencia

- Resource map de la VPC: ![](despliegue/resource-map.png)
- `docker compose ps`: ![](despliegue/compose-ps.png)
- Instancia detenida: ![](despliegue/stopped.png)

## Costo

Precios de lista en us-east-2 Ohio (a verificar en la calculadora de AWS y en Billing → Bills; si la cuenta tiene capa gratuita, el gasto real puede ser menor):

| Concepto | Precio | Encendida las 24 h (730 h) | Encendida 10 h al mes | Detenida |
|---|---|---|---|---|
| EC2 `t3.micro` | 0,0104 USD por hora | 7,59 USD | 0,10 USD | 0 |
| IPv4 pública | 0,005 USD por hora | 3,65 USD | 0,05 USD | 0 (se libera al detener) |
| Disco gp3 de 10 GiB | 0,08 USD por GiB al mes | 0,80 USD | 0,80 USD | 0,80 USD |
| **Total estimado** | | **12,04 USD** | **0,95 USD** | **0,80 USD** |

**Comparación con el RNF de costo ([RNF-7](rnf.md): ≤ 1,00 USD al mes):** dejarla encendida todo el mes pasa del presupuesto unas 12 veces; encendida solo unas 10 horas al mes y detenida el resto, el estimado queda en 0,95 USD y cumple. Por eso la instancia se detiene al terminar cada práctica.

- **Gasto acumulado de la cuenta (Billing → Bills):** COMPLETAR (USD y fecha de la consulta).
- **Costo real del mes frente a la estimación:** COMPLETAR.
