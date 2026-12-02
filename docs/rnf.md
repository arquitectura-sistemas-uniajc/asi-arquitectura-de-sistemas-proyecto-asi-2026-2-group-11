# Requisitos no funcionales de DonaU

Ocho requisitos, cada uno con las cinco partes: **atributo, métrica, umbral numérico, condición de carga y cómo se verifica**. Uno es de costo (RNF-7) y otro de recuperación con RTO y RPO (RNF-6).

Los umbrales están pensados para una sola instancia `t3.micro` (2 vCPU y 1 GiB de memoria). Se validan con las pruebas de la clase del parcial; si un número no se cumple, se cambia con un ADR nuevo y no a escondidas.

| # | Atributo | Métrica | Umbral |
|---|---|---|---|
| RNF-1 | Rendimiento (lectura) | Latencia p95 de `GET /api/items` | < 300 ms |
| RNF-2 | Rendimiento (escritura) | Latencia p95 de `POST /api/registros` y tasa de error | < 500 ms y < 1 % |
| RNF-3 | Disponibilidad | Porcentaje mensual en horario operativo | ≥ 99,5 % |
| RNF-4 | Integridad financiera | Cobros duplicados por suscripción y periodo | 0 |
| RNF-5 | Seguridad (aislamiento) | Puertos internos alcanzables desde internet | 0 de 2 |
| RNF-6 | Recuperación (RTO y RPO) | Tiempo de recuperación y pérdida máxima de datos | RTO ≤ 60 min, RPO ≤ 24 h |
| RNF-7 | Costo | Gasto mensual de AWS del grupo | ≤ 1,00 USD |
| RNF-8 | Exactitud de la conciliación | Discrepancias detectadas y tiempo de la conciliación | 100 % en ≤ 5 min |

---

## RNF-1 · Rendimiento de lectura

- **Atributo:** rendimiento (tiempo de respuesta).
- **Métrica:** latencia del percentil 95 de `GET /api/items` (lista de campañas).
- **Umbral:** menor a 300 ms.
- **Condición de carga:** 50 usuarios concurrentes durante 5 minutos, contra la instancia desplegada en AWS, con la base de datos de ejemplo.
- **Verificación:** prueba de carga con `autocannon` o `k6` desde un computador; se guarda el reporte con el p95 en `docs/despliegue/`.

## RNF-2 · Rendimiento de escritura (donar)

- **Atributo:** rendimiento y fiabilidad de la operación crítica.
- **Métrica:** latencia p95 de `POST /api/registros` (registrar una donación) y porcentaje de respuestas con error.
- **Umbral:** p95 menor a 500 ms y errores menores al 1 %.
- **Condición de carga:** 20 donaciones concurrentes durante 5 minutos.
- **Verificación:** misma prueba de carga con método POST; los errores se cuentan por código HTTP 5xx.

## RNF-3 · Disponibilidad

- **Atributo:** disponibilidad.
- **Métrica:** porcentaje de minutos del mes en que `GET /api/health` responde 200.
- **Umbral:** al menos 99,5 %. En un mes de 30 días con 16 horas operativas al día son 28.800 minutos, así que se toleran como máximo 144 minutos (2,4 horas) de caída.
- **Condición de carga:** se mide solo en horario operativo (16 h al día) y con el uso normal de la fundación (hasta 50 usuarios activos).
- **Verificación:** un monitor externo (UptimeRobot o un script con `curl`) consulta `/api/health` cada minuto; al final del mes se divide los minutos con 200 entre los minutos totales.

## RNF-4 · Integridad financiera (que no se cobre doble)

- **Atributo:** integridad de los datos financieros (consistencia).
- **Métrica:** número de cobros repetidos para la misma suscripción y el mismo periodo (mes).
- **Umbral:** cero.
- **Condición de carga:** (a) 100 reintentos simultáneos del mismo cobro con la misma clave y (b) el proceso mensual ejecutado dos veces seguidas por error.
- **Verificación:** prueba automática que dispara los dos casos y luego una consulta SQL, `SELECT suscripcion_id, periodo, count(*) FROM cobros GROUP BY 1, 2 HAVING count(*) > 1`, que debe devolver cero filas. Ver [ADR-0001](adr/0001-cobro-unico-con-clave-de-idempotencia.md).

## RNF-5 · Seguridad: aislamiento de la API y la base de datos

- **Atributo:** seguridad (superficie de ataque).
- **Métrica:** cantidad de puertos internos (3000 de la API y 5432 de la base) alcanzables desde internet.
- **Umbral:** 0 de 2. Solo el puerto 80 responde desde afuera.
- **Condición de carga:** instancia encendida y funcionando con la aplicación abierta (no vale probar con la instancia apagada).
- **Verificación:** las tres pruebas de `docs/despliegue.md`: `curl http://IP/api/health` da 200, `curl IP:3000` da timeout y `Test-NetConnection IP -Port 5432` da `False`, todas con la IP visible en la captura.

## RNF-6 · Recuperación (RTO y RPO)

- **Atributo:** recuperabilidad.
- **Métrica:** RTO (tiempo para volver a funcionar) y RPO (datos que se pueden perder).
- **Umbral:** RTO de 60 minutos como máximo y RPO de 24 horas como máximo.
- **Condición de carga:** pérdida total de la instancia EC2 (solo hay una) estando la base con datos reales de un mes de operación.
- **Verificación:** simulacro. Se hace un respaldo diario con `pg_dump` guardado fuera de la instancia; se crea una instancia nueva con `infra/nube/user-data.sh`, se restaura el respaldo y se cronometra hasta que `/api/health` responde 200. El respaldo automático se construye en el Hito 2.

## RNF-7 · Costo

- **Atributo:** costo.
- **Métrica:** gasto mensual de la cuenta de AWS del grupo, visto en Billing → Bills.
- **Umbral:** máximo 1,00 USD al mes (el presupuesto del grupo).
- **Condición de carga:** una sola `t3.micro` con disco de 10 GiB, sin NAT Gateway, encendida máximo 10 horas al mes (clases y pruebas) y detenida el resto del tiempo.
- **Verificación:** revisar Billing → Bills y Cost Explorer después de cada clase; el cálculo estimado está en la sección de costo de [despliegue.md](despliegue.md).

## RNF-8 · Exactitud de la conciliación

- **Atributo:** auditabilidad (exactitud de los reportes).
- **Métrica:** porcentaje de discrepancias detectadas entre los cobros de DonaU y el reporte de la pasarela, y tiempo que tarda la conciliación.
- **Umbral:** 100 % de las discrepancias en 5 minutos o menos.
- **Condición de carga:** 10.000 cobros en el reporte del día, con 10 diferencias sembradas a propósito (cobro faltante, monto distinto, cobro de más).
- **Verificación:** se siembran las 10 diferencias, se ejecuta el trabajo de conciliación y se compara su lista con la sembrada y el tiempo medido.
