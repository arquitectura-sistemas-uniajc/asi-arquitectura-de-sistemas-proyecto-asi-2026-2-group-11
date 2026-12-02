# DonaU

**Donaciones únicas y recurrentes para una fundación.** Plataforma web para donar una vez o cada mes, con cobro mensual automático, certificados de donación y conciliación contra el reporte de la pasarela de pagos. Su reto de arquitectura es la **idempotencia financiera**: que nunca se le cobre dos veces al mismo donante.

Proyecto del curso **Arquitectura de Sistemas Computacionales**, UNIAJC, grupo de proyecto 11 (2026-2).

## Integrantes

| Nombre | Usuario de GitHub |
|---|---|
| Juan Camilo López Botero | juan-lop-arquitec |
| Luis Alberto Yampuezan C. | LuisYampuezan95 |
| Jarol David Palechor | jpalechorn |

## Documentos del Hito 1

| Documento | Enlace |
|---|---|
| Requisitos no funcionales (ocho RNF) | [docs/rnf.md](docs/rnf.md) |
| C1 · Contexto | [PNG](docs/arquitectura/c1-contexto.png) · [draw.io](docs/arquitectura/c1-contexto.drawio) |
| C2 · Contenedores | [PNG](docs/arquitectura/c2-contenedores.png) · [draw.io](docs/arquitectura/c2-contenedores.drawio) |
| C3 · Componentes de la API | [PNG](docs/arquitectura/c3-componentes.png) · [draw.io](docs/arquitectura/c3-componentes.drawio) |
| Diagrama de despliegue | [PNG](docs/arquitectura/despliegue.png) · [draw.io](docs/arquitectura/despliegue.drawio) |
| Plan de red | [red.md](docs/arquitectura/red.md) · [PNG](docs/arquitectura/red.png) · [draw.io](docs/arquitectura/red.drawio) |
| ADR 0001 · Cobro único con clave de idempotencia (el reto) | [docs/adr/0001-cobro-unico-con-clave-de-idempotencia.md](docs/adr/0001-cobro-unico-con-clave-de-idempotencia.md) |
| ADR 0002 · Una sola API, sin cola ni microservicios | [docs/adr/0002-api-unica-sin-cola-ni-microservicios.md](docs/adr/0002-api-unica-sin-cola-ni-microservicios.md) |
| ADR 0003 · Un solo puerto publicado y redes internas | [docs/adr/0003-un-solo-puerto-publicado-y-redes-internas.md](docs/adr/0003-un-solo-puerto-publicado-y-redes-internas.md) |
| ADR 0004 · Una EC2 con Docker Compose | [docs/adr/0004-una-ec2-con-docker-compose.md](docs/adr/0004-una-ec2-con-docker-compose.md) |
| Evidencia del despliegue en AWS | [docs/despliegue.md](docs/despliegue.md) |
| Manual de ejecución y despliegue | [MANUAL.md](MANUAL.md) |

## Cómo ejecutarlo en local

```bash
cp .env.example .env      # y cambiar DB_PASSWORD por una clave propia
docker compose up -d --build
```

Abrir http://localhost:8080. Solo el proxy publica un puerto; la API y la base de datos no son alcanzables desde afuera.

## Estructura

```text
src/web      página (HTML, CSS y JavaScript)
src/api      API en Node.js + Express y su Dockerfile
src/db       init.sql con las tablas y los datos de ejemplo
infra/nginx  configuración del proxy
infra/nube   user-data.sh con que arranca la instancia EC2
docs         requisitos, arquitectura, ADR y evidencia del despliegue
```

Los cambios de arquitectura después de este hito se registran con un ADR nuevo que reemplaza al anterior.
