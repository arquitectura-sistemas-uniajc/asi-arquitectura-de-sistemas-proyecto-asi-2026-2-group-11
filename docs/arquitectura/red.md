# Plan de red de DonaU

Diagrama: ![Plan de red](red.png) (fuente editable: [red.drawio](red.drawio)).

> **Importante:** este plan debe coincidir con lo creado en AWS. Antes de entregar se revisan los CIDR y los nombres en la consola (VPC → *Your VPCs*, *Subnets* y *Route tables*) y, si algo es distinto, se corrige este documento.

## VPC y subredes

| Recurso | Nombre | CIDR | Para qué sirve |
|---|---|---|---|
| VPC | `donau-vpc` | 10.0.0.0/16 | Red privada del proyecto en us-east-2 (Ohio) |
| Subred pública | `donau-publica` | 10.0.1.0/24 | Aquí vive la EC2 `donau-web` con IP pública |
| Subred privada | `donau-privada` | 10.0.2.0/24 | Vacía por ahora; reservada para una base de datos gestionada |
| Internet Gateway | `donau-igw` | — | Salida y entrada a internet de la subred pública |
| NAT Gateway | ninguno | — | Cobra por hora y hoy no hace falta (ver [ADR-0004](../adr/0004-una-ec2-con-docker-compose.md)) |

## Tablas de rutas

| Tabla | Destino | Salida | Efecto |
|---|---|---|---|
| Pública (`donau-rt-publica`) | 10.0.0.0/16 | local | Comunicación dentro de la VPC |
| Pública | 0.0.0.0/0 | `donau-igw` | **Esta ruta es lo que hace pública a la subred** |
| Privada (`donau-rt-privada`) | 10.0.0.0/16 | local | Solo tráfico interno; sin ruta a internet |

## Una regla por cada comunicación

Hay dos capas de control: el **grupo de seguridad** de AWS (`sg-donau-web`) y las **redes de Docker** dentro de la instancia (`publica`, `aplicacion` y `datos`, estas dos últimas con `internal: true`).

| # | Origen → Destino | Puerto y protocolo | Quién lo permite | Estado | Justificación |
|---|---|---|---|---|---|
| 1 | Internet → proxy | TCP 80 (HTTP) | Entrada del grupo de seguridad desde `0.0.0.0/0` | Permitido | Los donantes, el administrador y el contador entran a la aplicación. Es el único puerto publicado |
| 2 | Administrador → EC2 | TCP 22 (SSH) | Entrada del grupo de seguridad solo desde la IP del administrador (`/32`) | Permitido | Solo un equipo administra el servidor; abrir el 22 al mundo invita a ataques de fuerza bruta |
| 3 | proxy → api | TCP 3000 (HTTP) | Red Docker `aplicacion` | Permitido | El proxy reenvía las peticiones `/api/` a la API |
| 4 | api → db | TCP 5432 (PostgreSQL) | Red Docker `datos` | Permitido | La API es la única que lee y escribe en la base |
| 5 | Internet → api | TCP 3000 | Nadie: el grupo de seguridad no tiene regla y Docker no publica el puerto | **Bloqueado** | La API solo debe recibir tráfico del proxy |
| 6 | Internet → db | TCP 5432 | Nadie: sin regla y sin `ports:` en el Compose | **Bloqueado** | La base de datos no tiene camino desde internet, aunque alguien conozca la clave |
| 7 | proxy → db | TCP 5432 | Nadie: no comparten red | **Bloqueado** | Si el proxy se compromete, no llega a los datos |
| 8 | EC2 → Internet (salida) | TCP 80 y 443 | Salida del grupo de seguridad (por defecto, todo) | Permitido | La instancia descarga Docker y las imágenes al arrancar (`user-data.sh`) |
| 9 | api → pasarela y correo | TCP 443 (HTTPS) y 587 (SMTP/TLS) | Todavía nadie: la red `aplicacion` es interna y no tiene salida | **Pendiente (Hito 2)** | La integración con la pasarela y el correo se construye después. Habilitarla cambia la red de la API, y ese cambio se registra con un ADR nuevo |

## Las dos barreras

La API y la base están protegidas por dos barreras independientes: el grupo de seguridad no abre los puertos 3000 ni 5432, y Docker tampoco los publica. Si se quitara solo una, la otra seguiría protegiendo; por eso se prueban las dos desde afuera (ver [despliegue.md](../despliegue.md)).
