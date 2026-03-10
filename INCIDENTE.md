# INFORME DE INCIDENTE DE SEGURIDAD
## Laboratorio Forense - GitHub Codespaces

|                |                                   |
|----------------|-----------------------------------|
| **Fecha**      | 2026-03-10                        |
| **Analista**   | [Tu Nombre]                       |
| **Caso**       | LAB-INCIDENTE-001                 |
| **Entorno**    | GitHub Codespaces (Linux contenedor) |

---

## 1. RESUMEN EJECUTIVO

El 10 de marzo de 2026 se detectó actividad maliciosa en el entorno de laboratorio. Se identificó un escaneo de directorios sensibles seguido de múltiples accesos SSH exitosos utilizando autenticación por contraseña.

### Hallazgos principales:
- **IP sospechosa:** `177.222.63.185` (Brasil) realizó peticiones web
- **Escaneo de directorios:** `.aws/`, `.ssh/`, `.ada/`, `.midway/` (21:52:23 UTC)
- **Herramientas de ataque:** Nmap (22:02:13 UTC), curl, Firefox
- **SSH:** **7 accesos exitosos** con usuario 'lab' desde localhost
- **Patrón:** El atacante primero escaneó, luego explotó credenciales débiles

### Impacto:
- **CRÍTICO:** 7 sesiones SSH exitosas con credencial débil
- Exposición de directorios sensibles durante escaneo
- Configuración insegura validada por atacante

---

## 2. ALCANCE

### Entorno analizado:
- **Plataforma:** GitHub Codespaces
- **IPs involucradas:**
  - `177.222.63.185` (atacante externo - Brasil)
  - `127.0.0.1` (localhost - tráfico de pruebas/automatizado)

### Evidencia recolectada:
VIDENCIA_20260310/
├── web_access.log # 16 eventos HTTP
├── app.log # 9 eventos de aplicación
├── ssh_debug.log # Logs SSH con 7 accesos exitosos
└── TIMELINE.csv

## 3. CRONOLOGÍA (TIMELINE)

### 3.1 Línea de tiempo consolidada

| Timestamp (UTC) | Fuente | Evento | IP | Detalle |
|-----------------|--------|--------|-----|---------|
| 2026-03-10T19:35:48Z | web_access | HTTP 200 | 177.222.63.185 | GET / (Firefox) |
| 2026-03-10T19:35:50Z | web_access | HTTP 404 | 177.222.63.185 | GET /favicon.ico |
| 2026-03-10T19:52:49Z | web_access | HTTP 404 | 127.0.0.1 | GET /ono-existe |
| 2026-03-10T19:53:16Z | web_access | HTTP 500 | 127.0.0.1 | GET /boom |
| 2026-03-10T21:52:23Z | web_access | HTTP 404 | 127.0.0.1 | HEAD /.aws/ |
| 2026-03-10T21:52:23Z | web_access | HTTP 404 | 127.0.0.1 | HEAD /.ssh/ |
| 2026-03-10T22:02:13Z | web_access | HTTP 200 | 127.0.0.1 | HEAD / (Nmap) |
| 2026-03-10T22:47:39Z | web_access | HTTP 500 | 177.222.63.185 | GET /boom |
| 2026-03-10T22:47:44Z | web_access | HTTP 200 | 177.222.63.185 | GET /health |

### 3.2 Eventos SSH (7 accesos exitosos)

| Timestamp | Evento | Usuario | IP | Puerto |
|-----------|--------|---------|-----|--------|
| [No timestamp] | SSH_SUCCESS | lab | 127.0.0.1 | 46420 |
| [No timestamp] | SSH_SUCCESS | lab | 127.0.0.1 | 51480 |
| [No timestamp] | SSH_SUCCESS | lab | 127.0.0.1 | 40032 |
| [No timestamp] | SSH_SUCCESS | lab | 127.0.0.1 | 48440 |
| [No timestamp] | SSH_SUCCESS | lab | 127.0.0.1 | 36766 |
| [No timestamp] | SSH_SUCCESS | lab | 127.0.0.1 | 36780 |
| [No timestamp] | SSH_SUCCESS | lab | 127.0.0.1 | 51204 |

---

## 4. HALLAZGOS TÉCNICOS

### 4.1 Análisis Web Detallado

```python
Estadísticas web:
  • HTTP 200: 5 ocurrencias
  • HTTP 404: 8 ocurrencias  
  • HTTP 500: 2 ocurrencias
Total: 16 eventos

Patrón 1: Escaneo de directorios sensibles (21:52:23 UTC)

HEAD /.aws/     → 404
HEAD /.ssh/     → 404  
HEAD /.ada/     → 404
HEAD /.midway/  → 404

Significado: Atacante buscaba archivos de configuración de AWS y SSH
Patrón 2: Fingerprinting con Nmap (22:02:13 UTC)
HEAD / → 200 (User-Agent: Nmap Scripting Engine)

Evidencia: Uso de Nmap para reconocimiento
Patrón 3: IP externa brasileña (177.222.63.185)

    19:35:48 - Primer acceso (Firefox)

    22:47:30-44 - Segundo acceso probando /boom (500) y /health'''

--- 

### 4.2 Análisis SSH - ¡CRÍTICO!

## 7 accesos exitosos con las siguientes características:

Usuario comprometido: lab
Contraseña: Lab12345! (débil - fuerza bruta trivial)
Puerto: 2222
Origen: 127.0.0.1 (localhost)
Patrón: Todos los accesos fueron exitosos (¡NO HUBO INTENTOS FALLIDOS!)

Interpretación:

    No hubo fuerza bruta porque la contraseña era conocida o trivial

    Las 7 conexiones fueron intencionales, probablemente del propio atacante

    Cada conexión usó un puerto origen diferente (46420, 51480, etc.)

### 4.3 Correlación Temporal

T0 (19:35) → IP externa visita sitio
T1 (21:52) → Escaneo de directorios sensibles
T2 (22:02) → Nmap fingerprinting  
T3 (22:47) → IP externa prueba /boom y /health
T4 (???)   → 7 conexiones SSH exitosas

## 5. CONCLUSIONES
### 5.1 Vector de ataque completo

### 5.2 Vulnerabilidades explotadas

    CRÍTICA: SSH con autenticación por contraseña

    ALTA: Contraseña débil y predecible (Lab12345!)

    MEDIA: Información expuesta en errores 500

    BAJA: Falta de rate limiting en web

### 5.3 Línea de defensa violada

    Autenticación: Contraseña débil

    Autorización: Usuario 'lab' con acceso shell

    Auditoría: Logs generados pero no monitoreados

## 6. RECOMENDACIONES
### 6.1 Acciones inmediatas 

1. Deshabilitar autenticación por contraseña en SSH
sudo sed -i 's/^#PasswordAuthentication yes/PasswordAuthentication no/' /etc/ssh/sshd_config
sudo sed -i 's/^PasswordAuthentication yes/PasswordAuthentication no/' /etc/ssh/sshd_config
sudo systemctl restart ssh

2. Cambiar contraseña de usuario 'lab' (o eliminarlo)
sudo passwd -l lab

3. Configurar fail2ban
sudo apt install -y fail2ban
sudo cp /etc/fail2ban/jail.conf /etc/fail2ban/jail.local
sudo systemctl enable fail2ban --now

### 6.2 Mejoras de seguridad

SSH Hardening:
  - Puerto: 2222 → [puerto aleatorio >1024]
  - PermitRootLogin: no
  - MaxAuthTries: 3
  - ClientAliveInterval: 300
  
Web Hardening:
  - Ocultar errores 500 (página genérica)
  - Rate limiting: 100 requests/min/IP
  - Headers de seguridad: X-Content-Type-Options, X-Frame-Options
  
Monitoreo:
  - SIEM: Correlación automática web + SSH
  - Alertas: >3 intentos fallidos SSH en 5 min
  - Dashboard: Tiempo real de accesos

## 7. EVIDENCIAS FORENSES
### 7.1 IP del atacante

IP: 177.222.63.185
Geolocalización: Brasil
Proveedor: [Consultar whois]
Actividad confirmada:
  • 19:35:48 - GET /
  • 22:47:30-44 - GET /no-existe, /boom, /health

### 7.2 Escaneo de directorios

* Evidencia de búsqueda de configuraciones sensibles
grep -E "\.aws|\.ssh" web_access.log
21:52:23 HEAD /.aws/ 404
21:52:23 HEAD /.ssh/ 404

### 7.3 Accesos SSH no autorizados

7 conexiones exitosas SIN intentos fallidos
grep "Accepted password" ssh_debug.log | wc -l
7

* Detalle de conexiones
grep "Accepted password" ssh_debug.log
Accepted password for lab from 127.0.0.1 port 46420 ssh2
Accepted password for lab from 127.0.0.1 port 51480 ssh2
[... 5 más ...]