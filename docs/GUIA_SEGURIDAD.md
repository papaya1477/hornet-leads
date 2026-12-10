# Guía de desarrollo seguro

**Proyecto:** Hornet Leads (Desafío de Tripulaciones, reto Hornetsecurity) · **Equipo:** Ciberseguridad · **Para:** Full Stack y Data Science
**Basada en:** el borrador de guía del equipo de ciber, OWASP Top 10 (2021), OWASP ASVS y OWASP Proactive Controls · **Stack:** React · Node/Express · Python (FastAPI, pandas)

Lectura: 10 minutos. Si solo lees una parte, que sea el [checklist del final](#checklist-rápido-para-desarrolladores).

---

## 1. Objetivo y responsabilidades de ciber

Esta guía reúne lo que hay que hacer y lo que hay que evitar al programar para que la app no tenga las vulnerabilidades más habituales. La seguridad se aplica desde el primer commit, no al final.

Ciberseguridad se encarga de:

1. **Mantener esta guía** y resolver dudas sobre ella.
2. **Auditar el código** de Data y Full Stack de forma continua (caja blanca) y anotar los hallazgos en [`BITACORA_AUDITORIA.md`](BITACORA_AUDITORIA.md) cada 2–3 días.
3. **Revisar y aprobar las Pull Requests** antes de que lleguen a `main`. Si algo no cumple, se piden cambios explicando el motivo (registro en [`REGISTRO_PRS.md`](REGISTRO_PRS.md)).

La revisión se centra en la seguridad del código y de los datos, no en la lógica de negocio de cada vertical.

## 2. Principios

- **No confíes en la entrada del usuario.** Formularios, parámetros de URL, cabeceras, cookies, ficheros y APIs pueden traer datos maliciosos.
- **Valida en el servidor.** La validación en React es solo comodidad para el usuario: se salta con Burp o `curl`.
- **Mínimo privilegio.** Cada usuario, servicio y conexión a BD tiene solo los permisos que necesita.
- **Defensa en profundidad.** Validación + consultas parametrizadas + control de acceso + cifrado, no una sola capa.
- **Falla de forma segura.** Ante un error, denegar por defecto y no mostrar stack traces, rutas ni versiones.
- **No inventes criptografía ni autenticación.** Usa librerías probadas (`bcrypt`, `jsonwebtoken`, `helmet`).
- **Secretos fuera del código.** Siempre en variables de entorno (`.env`, que no se sube).

## 3. Entrada del usuario

Estrategia doble: **validar** (aceptar solo lo esperado: tipo, formato, longitud, con lista blanca) y, al usar el dato en un contexto peligroso (SQL, HTML, comandos, URLs), **parametrizar o escapar** según ese contexto.

Validación con esquema en Express (`zod`):

```js
import { z } from 'zod';

const DOMAIN_RE = /^(?=.{1,253}$)(?:[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?\.)+[a-z]{2,63}$/;

const leadQuery = z.object({
  domain: z.string().trim().toLowerCase().regex(DOMAIN_RE, 'Dominio no válido'),
  province: z.string().max(40).optional(),
});

router.get('/leads/search', requireAuth, (req, res) => {
  const parsed = leadQuery.safeParse(req.query);
  if (!parsed.success) return res.status(400).json({ error: 'Parámetros no válidos' });
  // ... usar parsed.data, nunca req.query directamente
});
```

En Python (FastAPI) se hace igual con modelos `pydantic`.

### 3.1 Inyección SQL y NoSQL

**Qué es.** Un dato del usuario se mezcla con la consulta y el atacante cambia su lógica: leer toda la tabla de leads, borrarla o entrar sin contraseña (`' OR '1'='1' --`).

```js
// ❌ VULNERABLE (Node + pg): concatenación
const { rows } = await pool.query(`SELECT * FROM leads WHERE domain = '${req.query.domain}'`);

// ✅ SEGURO: consulta parametrizada
const { rows } = await pool.query('SELECT * FROM leads WHERE domain = $1', [domain]);
```

```python
# ❌ VULNERABLE (Python): f-string en SQL
cur.execute(f"SELECT * FROM leads WHERE domain = '{domain}'")

# ✅ SEGURO: parámetros
cur.execute("SELECT * FROM leads WHERE domain = %s", (domain,))
```

Si la BD es **MongoDB**, el riesgo es la inyección de operadores: un body `{"email": {"$ne": null}}` hace que `User.findOne({ email: req.body.email })` devuelva el primer usuario. Solución: validar que el campo es un string con `zod` y activar `mongoose.set('sanitizeFilter', true)`.

| ✅ Hacer | ❌ No hacer |
| --- | --- |
| Consultas parametrizadas u ORM (Prisma, Sequelize, Mongoose) | Concatenar o interpolar entrada en SQL (`${}`, `+`, f-strings) |
| Validar tipo y formato antes de consultar | Fiarse de "escapar a mano" |
| Usuario de BD con permisos mínimos | Conectar la app con el usuario `postgres`/`root` |
| Mensajes de error genéricos | Devolver el error SQL al cliente |

### 3.2 Cross-Site Scripting (XSS)

**Qué es.** El navegador de otro usuario ejecuta JavaScript inyectado, por ejemplo guardado en el nombre de una empresa o en una nota. Permite robar la sesión o suplantar al usuario.

React escapa por defecto todo lo que se pinta con `{}`. El peligro está en saltarse ese escape:

```jsx
// ❌ VULNERABLE: HTML del usuario sin sanear
<div dangerouslySetInnerHTML={{ __html: lead.notes }} />

// ✅ SEGURO: React lo escapa
<div>{lead.notes}</div>

// ✅ Si de verdad hace falta HTML, sanearlo antes
import DOMPurify from 'dompurify';
<div dangerouslySetInnerHTML={{ __html: DOMPurify.sanitize(lead.notes) }} />
```

Cuidado también con los enlaces construidos con datos del usuario: `<a href={url}>` acepta `javascript:alert(1)`. Comprueba que empiezan por `https://`.

| ✅ Hacer | ❌ No hacer |
| --- | --- |
| Pintar con `{}` y dejar que React escape | `dangerouslySetInnerHTML`, `innerHTML` o `eval` con datos del usuario |
| Cabecera Content-Security-Policy (`helmet`) | Construir HTML concatenando strings |
| Cookies `HttpOnly` para la sesión | Guardar el token en `localStorage` |

### 3.3 Inyección de comandos

Si la entrada llega a un comando del sistema, el atacante ejecuta lo que quiera en el servidor (`ejemplo.com; cat /etc/passwd`).

```js
// ❌ VULNERABLE (Node): shell con entrada del usuario
exec(`nslookup ${domain}`);

// ✅ SEGURO: sin shell, argumentos como lista y dominio ya validado
import { execFile } from 'node:child_process';
execFile('nslookup', [domain], { timeout: 5000 }, callback);
```

```python
# ❌ VULNERABLE (Python)
os.system("dig MX " + domain)

# ✅ SEGURO: mejor una librería (dnspython) que un comando; si no, lista y sin shell
import subprocess
subprocess.run(["dig", "MX", domain], shell=False, timeout=5, check=False)
```

### 3.4 SSRF (Server-Side Request Forgery) — el riesgo principal de esta app

**Por qué importa aquí.** La app recibe un dominio y el servidor hace peticiones hacia fuera (DNS, la web de la empresa, endpoints de Microsoft). Si no se controla, un atacante puede introducir `localhost`, `10.0.0.5` o `169.254.169.254` (metadatos de la nube, donde están las credenciales) y usar nuestro servidor para llegar a la red interna.

Reglas para `recon-api`, `data` y cualquier código que haga peticiones salientes:

1. **Validar el dominio** con la regex del apartado 3. Nunca aceptar URLs completas, IPs, puertos ni rutas.
2. **Comprobar a qué IP resuelve** antes de conectarse y rechazar IPs privadas, de loopback o link-local.
3. **No seguir redirecciones** (o volver a validar cada salto).
4. **Lista blanca de destinos fijos** para las APIs (p. ej. `login.microsoftonline.com`, `crt.sh`).
5. **Timeouts cortos** y límite de tamaño de respuesta.

```python
import ipaddress, re, socket
import httpx

DOMAIN_RE = re.compile(r"^(?=.{1,253}$)(?:[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?\.)+[a-z]{2,63}$")

def validate_domain(raw: str) -> str:
    domain = raw.strip().lower().rstrip(".")
    if not DOMAIN_RE.fullmatch(domain):
        raise ValueError("Dominio no válido")
    return domain

def resolves_to_public_ip(host: str) -> bool:
    try:
        infos = socket.getaddrinfo(host, 443, proto=socket.IPPROTO_TCP)
    except socket.gaierror:
        return False
    return all(ipaddress.ip_address(info[4][0]).is_global for info in infos)

def fetch_homepage_headers(raw_domain: str) -> dict:
    domain = validate_domain(raw_domain)
    if not resolves_to_public_ip(domain):
        raise ValueError("El dominio resuelve a una IP no pública")
    r = httpx.get(f"https://{domain}", follow_redirects=False, timeout=5)
    return {"server": r.headers.get("server"), "x_powered_by": r.headers.get("x-powered-by")}
```

> Nota: entre la comprobación de la IP y la conexión, el DNS podría cambiar (DNS rebinding). Para el MVP basta con lo anterior; en producción se conectaría a la IP ya comprobada.

### 3.5 Exportación a CSV (CSV injection)

Si el comercial exporta leads a CSV y una celda empieza por `=`, `+`, `-` o `@`, Excel la ejecuta como fórmula (`=HYPERLINK("http://atacante/…")`). Neutralizarlo al exportar:

```js
const csvCell = (value) => {
  let s = String(value ?? '');
  if (/^[=+\-@\t\r]/.test(s)) s = `'${s}`;     // neutraliza fórmulas
  return `"${s.replace(/"/g, '""')}"`;           // escapa comillas
};
```

### 3.6 Rutas y subida de ficheros

Si en algún momento se suben ficheros (p. ej. un CSV de dominios): no usar el nombre que manda el usuario, lista blanca de extensiones y tipo MIME, límite de tamaño, guardar fuera de la carpeta pública y comprobar que la ruta final no sale del directorio base (`path.resolve` y comprobar el prefijo).

## 4. Control de acceso (IDOR y Broken Access Control)

**Qué es.** Es el riesgo n.º 1 de OWASP. Un usuario accede a datos que no le corresponden, normalmente cambiando un id: `GET /api/leads/1002` en lugar de `/1001`. En esta app, un partner podría ver los leads de otro partner o de toda España.

```js
// ❌ VULNERABLE: solo comprueba que hay sesión, no de quién es el lead
router.get('/leads/:id', requireAuth, async (req, res) => {
  const lead = await Leads.findById(req.params.id);
  res.json(lead);
});

// ✅ SEGURO: comprueba que el lead pertenece al usuario (o que es admin)
router.get('/leads/:id', requireAuth, async (req, res) => {
  const lead = await Leads.findById(req.params.id);
  const allowed = lead && (lead.ownerId === req.user.id || req.user.role === 'admin');
  if (!allowed) return res.status(404).json({ error: 'No encontrado' });
  res.json(lead);
});
```

| ✅ Hacer | ❌ No hacer |
| --- | --- |
| Comprobar permisos en el servidor en **cada** petición | Fiarse de ocultar botones o rutas en el front |
| Denegar por defecto | Usar ids secuenciales como única "protección" |
| Centralizar la autorización en un middleware (`requireRole('admin')`) | Leer el rol de un parámetro que manda el cliente |
| Filtrar también los listados (`WHERE owner_id = $1`) | Comprobar el rol solo al pintar el menú |

## 5. Autenticación y sesiones

- **Contraseñas** solo con hash fuerte y sal: `bcrypt` (coste ≥ 12) o Argon2id. Nunca texto plano, MD5 ni SHA1.
- **Rate limiting** en `/login` contra fuerza bruta.
- **HTTPS** siempre, para que credenciales y tokens no viajen en claro.

Login correcto: **se busca por usuario y se compara el hash**, nunca `WHERE user = ? AND pass = ?`:

```js
import bcrypt from 'bcrypt';

router.post('/login', loginLimiter, async (req, res) => {
  const { email, password } = loginSchema.parse(req.body);
  const { rows } = await pool.query(
    'SELECT id, role, password_hash FROM users WHERE email = $1', [email]);
  const user = rows[0];
  const ok = user && await bcrypt.compare(password, user.password_hash);
  if (!ok) return res.status(401).json({ error: 'Credenciales no válidas' }); // mismo mensaje siempre
  // ... emitir el token (ver 5.2)
});

// Al registrar: const hash = await bcrypt.hash(password, 12);
```

### 5.1 Cookies de sesión

| Atributo | Para qué sirve |
| --- | --- |
| `HttpOnly` | JavaScript no puede leer la cookie → mitiga el robo por XSS |
| `Secure` | Solo viaja por HTTPS |
| `SameSite=Strict` o `Lax` | No se envía en peticiones de otros sitios → mitiga CSRF |
| `maxAge` | Caducidad corta: menos tiempo para un atacante |

```js
res.cookie('session', token, {
  httpOnly: true,
  secure: process.env.NODE_ENV === 'production',
  sameSite: 'strict',
  maxAge: 15 * 60 * 1000, // 15 minutos
});
```

### 5.2 JSON Web Tokens (JWT)

```js
import jwt from 'jsonwebtoken';

// Emitir
const token = jwt.sign({ sub: user.id, role: user.role }, process.env.JWT_SECRET,
  { algorithm: 'HS256', expiresIn: '15m', issuer: 'hornet-leads' });

// Verificar: fijar el algoritmo y exigir firma y expiración
const payload = jwt.verify(token, process.env.JWT_SECRET,
  { algorithms: ['HS256'], issuer: 'hornet-leads' });
// Nunca jwt.decode() para autenticar: no comprueba la firma
```

| ✅ Hacer | ❌ No hacer |
| --- | --- |
| Secreto largo y aleatorio (64 bytes) en `.env` | Aceptar `alg: none` o el algoritmo que diga el token |
| Validar firma, `exp` e `iss` | Meter datos sensibles en el payload (va en base64, no cifrado) |
| Expiración corta + refresh o volver a iniciar sesión | Tokens sin caducidad |
| Guardar el token en cookie `HttpOnly` | Guardarlo en `localStorage` |

## 6. Secretos y datos sensibles

- **Nunca al repositorio:** contraseñas, API keys, tokens, certificados, `.env`, volcados de BD, datos personales reales.
- **Variables de entorno** + `.env.example` sin valores (ya está en el repo).
- **En el front no hay secretos:** todo lo que va en el bundle de React (incluidas las variables `VITE_*` o `REACT_APP_*`) lo puede leer cualquiera. Las claves de APIs se usan desde el backend.
- **Si se filtra un secreto, se rota enseguida.** Borrarlo del historial no basta: alguien puede tener el repo clonado.
- **Datos sintéticos:** Data no usa datos personales reales (nombres o emails de personas). Los datos de empresa (dominio, sector, provincia) sí se pueden usar.
- **Modelos de Data:** no cargar ficheros `pickle`/`joblib` de fuentes no fiables: cargarlos puede ejecutar código.

El pipeline pasa **Gitleaks** en cada PR. Comprobación manual:

```bash
git log -p | grep -iE 'password|api_key|secret|token|BEGIN RSA'
```

## 7. Configuración segura del backend

```js
import express from 'express';
import helmet from 'helmet';
import cors from 'cors';
import rateLimit from 'express-rate-limit';

const app = express();
app.disable('x-powered-by');                         // no revelar que es Express
app.use(helmet());                                   // CSP, HSTS, nosniff, frame-ancestors...
app.use(cors({ origin: process.env.CORS_ORIGINS.split(','), credentials: true })); // nunca '*'
app.use(express.json({ limit: '100kb' }));
app.use(rateLimit({ windowMs: 15 * 60 * 1000, limit: 300 }));

export const loginLimiter = rateLimit({ windowMs: 15 * 60 * 1000, limit: 10 });

// ... rutas ...

// Manejador de errores al final: mensaje genérico al cliente, detalle solo en el log
app.use((err, req, res, next) => {
  console.error(err);
  res.status(500).json({ error: 'Error interno' });
});
```

- `NODE_ENV=production` en el despliegue; sin modo debug ni paneles de administración expuestos.
- La API de Data y `recon-api` solo se llaman desde el backend (red interna) y piden un token de servicio.
- La BD no publica puertos fuera de la red interna de Docker.

## 8. Dependencias

- Instalar solo lo necesario y de paquetes conocidos (cuidado con nombres parecidos: `expres`, `reqeusts`).
- Subir siempre `package-lock.json` y fijar versiones en `requirements.txt`.
- El pipeline pasa `npm audit`, `pip-audit` y Trivy; Dependabot abre PRs de actualización.
- No bajar una dependencia a una versión vulnerable ni desactivar un control para que "pase el CI".

## 9. Cómo trabajamos con ciber

- **Pull Requests:** plantilla con checklist en cada PR (`.github/pull_request_template.md`). Ciber aprueba o pide cambios explicando hallazgo, riesgo, severidad y corrección, con referencia a esta guía.
- **Auditoría de caja blanca:** cada 2–3 días ciber revisa el código por categorías (entrada, SSRF, acceso, sesiones, secretos, configuración, dependencias) y lo anota en la bitácora.
- **Dudas:** antes de implementar algo sensible (login, exportación, peticiones salientes), preguntad a ciber. Es más rápido que rehacer la PR.

---

## Checklist rápido para desarrolladores

- [ ] Valido toda la entrada en el servidor (`zod`/`pydantic`) y dejo que React escape la salida.
- [ ] Uso consultas parametrizadas u ORM, nunca concatenación.
- [ ] Compruebo autorización sobre cada recurso, no solo que hay sesión.
- [ ] Si hago peticiones salientes con datos del usuario: dominio validado, IP pública, sin redirecciones, timeout.
- [ ] Contraseñas con `bcrypt`/Argon2id; login buscando por usuario y comparando el hash.
- [ ] Cookies `HttpOnly` + `Secure` + `SameSite`; JWT firmados, con algoritmo fijo y expiración.
- [ ] Secretos en `.env`, nunca en el repo ni en el front.
- [ ] `helmet`, CORS con lista blanca, rate limiting y errores genéricos.
- [ ] Dependencias necesarias, con lockfile y sin vulnerabilidades altas.
- [ ] Datos sintéticos, sin datos personales reales.

## Referencias

- [OWASP Top 10 (2021)](https://owasp.org/Top10/)
- [OWASP ASVS](https://owasp.org/www-project-application-security-verification-standard/)
- [OWASP Proactive Controls](https://owasp.org/www-project-proactive-controls/)
- [OWASP Cheat Sheet Series](https://cheatsheetseries.owasp.org/) (SQLi, XSS, SSRF, JWT, sesiones, control de acceso)
- [OWASP Code Review Guide](https://owasp.org/www-project-code-review-guide/)
