# Preguntas y respuestas de seguridad

Recopilación de preguntas planteadas por el equipo de Ciberseguridad sobre la aplicación, y las respuestas preparadas.

---

### P01 · ¿Cómo protegemos contra intentos maliciosos de inicio de sesión?

Rate limiting: máximo 10 intentos por IP cada 15 minutos (bloquea fuerza bruta). El error es siempre el mismo ("Correo electrónico o contraseña incorrectos"), tanto si el usuario no existe como si la contraseña es incorrecta, para no revelar qué usuarios existen. Y la contraseña se compara con bcrypt, nunca en texto plano. Además, solo los usuarios creados por IT pueden acceder, no se pueden crear cuentas desde fuera.

---

### P02 · ¿Cómo hemos securizado la aplicación?

Contraseñas guardadas con bcrypt (nunca en texto plano), sesión con JWT firmado y cookie `httpOnly`, consultas a la base de datos parametrizadas (sin inyección SQL), CORS limitado solo a nuestro dominio, cabeceras de seguridad con `helmet`, rate limiting en el login para evitar fuerza bruta, y todos los secretos (claves, tokens) en variables de entorno, fuera del código. Las medidas cubren las categorías más relevantes del OWASP Top 10 (inyección, autenticación rota, exposición de datos sensibles, configuración insegura).

---

### P03 · ¿Cuál ha sido el proceso de seguridad del desarrollo en GitHub?

Nada llega a `main` sin pasar por una Pull Request con dos aprobaciones (una de Ciberseguridad, otra de la vertical) y cuatro checks automáticos en verde: `gitleaks` (busca secretos en todo el historial), `semgrep` (analiza el código contra las reglas del OWASP Top 10, además de reglas específicas de Node, React y Python), `dependencias` (busca librerías con fallos conocidos, incluyendo el OWASP Top 10 de dependencias/SCA) y `trivy` (configuración insegura y más secretos). Además, Dependabot avisa solo cuando una dependencia queda desactualizada o vulnerable.

---

### P04 · ¿Cómo sabéis si una empresa usa Microsoft? ¿Es legal?

Solo reconocimiento pasivo: consultamos registros DNS públicos (MX, SPF, DMARC) y si tienen tenant de M365. No escaneamos ni tocamos sus sistemas, porque eso podría ser delito (art. 197 bis del Código Penal).

---

### P05 · ¿Qué pasa si alguien manda datos raros o maliciosos en un formulario (login, búsqueda...)?

Las consultas a la base de datos van parametrizadas (no se concatenan strings), así que no hay inyección SQL (la categoría A03 del OWASP Top 10). Lo que entra se valida antes de usarse. Tampoco existen opciones para subida de archivos.

---

### P06 · ¿Qué datos maneja la aplicación y cómo los protegemos?

Solo datos de empresas (razón social, dominio, sector) y señales públicas de su correo. No guardamos datos personales de contactos, y las contraseñas de los usuarios van con bcrypt. Saber qué empresas no tienen protección de correo serviría a un atacante para elegir víctimas de phishing. Por eso en los repositorios públicos solo hay datos sintéticos, y la API de Data no es accesible desde el navegador: solo la llama nuestro backend con un token.

---

### P07 · ¿Qué protecciones tienen las cookies de sesión?

`httpOnly` (no se pueden leer desde JavaScript, bloquea robo por XSS), `Secure` en producción (solo viajan por HTTPS, no por red sin cifrar), y contienen un JWT firmado con expiración, así que aunque alguien la tuviera, caduca sola.

---

### P08 · ¿Un usuario puede ver o tocar algo que no le corresponde?

No. Todas las rutas comprueban en el servidor que hay sesión válida y un rol permitido (comercial o administrador), no solo en la interfaz. Además, los identificadores que llegan en la URL se validan antes de usarse, así que no se puede manipular la petición para acceder a otros datos.

---

### P09 · ¿Qué mejoraríais con más tiempo?

Doble factor de autenticación (MFA), poder cerrar sesiones antes de que caduquen, logs centralizados con alertas ante comportamientos raros, y un pentest completo sobre el entorno desplegado.

---

### P10 · ¿Qué vulnerabilidades encontrasteis y qué hicisteis con ellas?

Revisando las PRs encontramos, entre otras: una ruta que listaba empresas sin iniciar sesión, el token de sesión escrito en los logs, un XSS en la ficha PDF y empresas reales en los datos de prueba. Cada hallazgo se comunicó con el fichero, el riesgo y la solución, y no se aprobó el paso a producción hasta que estuvo corregido.

---

### P11 · ¿Tenéis plan de recuperación de la base de datos ante un fallo o un ataque (p. ej. ransomware)?

Hemos diseñado dos estrategias de backup (3-2-1 híbrida con NAS local + nube, o cloud completo multi-proveedor con copias en cuentas separadas para que un atacante con credenciales no pueda borrarlo todo), con copias cifradas, pruebas de restauración periódicas y credenciales de backup independientes de la aplicación — pero todavía no están implementadas, solo documentadas como propuesta para potenciales clientes.
