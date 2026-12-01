# Capturas del despliegue

Guarden aquí las capturas con estos nombres exactos (así las enlaza `../despliegue.md`). Borren este archivo si quieren; no es parte de la entrega.

| Archivo | Qué debe mostrar |
|---|---|
| `resource-map.png` | VPC → pestaña *Resource map* de `donau-vpc` |
| `compose-ps.png` | `docker compose ps` en la EC2: `proxy`, `api` y `db` arriba, `api` y `db` en `(healthy)` |
| `prueba-health.png` | `curl http://IP/api/health` → 200, con la IP visible |
| `prueba-3000.png` | `curl -m 5 http://IP:3000/api/health` → timeout, con la IP visible |
| `prueba-5432.png` | `Test-NetConnection IP -Port 5432` → `TcpTestSucceeded : False`, con la IP visible |
| `stopped.png` | Consola de EC2 con la instancia en estado *Stopped* (no *Terminated*) |
