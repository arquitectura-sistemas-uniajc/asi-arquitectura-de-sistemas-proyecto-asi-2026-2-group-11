\# Revisión interna del Hito 1



Revisado por: Jarol David Palechor · Fecha: 2026-12-01



| Punto de la lista de verificación | Estado | Observación |

|---|---|---|

| README con descripción, integrantes con usuario y enlaces | falta | Faltan los dos usuarios de GitHub en la tabla de integrantes (los completa Luis) |

| rnf.md con ocho RNF de cinco partes (uno de costo y uno de RTO/RPO) | ok | 8 RNF con atributo, métrica, umbral, condición de carga y verificación |

| C1 y C2 en draw.io (.drawio y .png), sin Docker en el C2 | ok | Ambos con su .drawio y .png; el C2 no muestra Docker |

| C3 de la API en draw.io | ok | c3-componentes.drawio + png |

| Diagrama de despliegue con VPC, subredes, EC2 y contenedores | ok | despliegue.drawio + png |

| red.drawio, red.png y red.md, y coincide con AWS | ok | Contrastado con resource-map.png |

| Mínimo tres ADR completos (contexto, decisión, alternativas, RNF, reversión) | ok | 4 ADR; el 0001 trata el reto (cobro único con clave de idempotencia) |

| despliegue.md con región, fecha, recursos, estado, tabla del SG, pruebas y costo | ok | Con las capturas de las tres pruebas, resource map, compose ps e instancia detenida |

| docker-compose.yml: db sin ports:, solo el proxy publica | ok | El servicio db no tiene ports: |

| Sin .env, .pem ni claves en el repositorio | ok | git ls-files no muestra .env ni .pem; solo .env.example |

| Instancia detenida (no terminada) y VPC existente | ok | Según stopped.png y resource-map.png |

