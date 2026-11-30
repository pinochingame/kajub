# Kajub! Classroom Online — Cloudflare

Adaptación del HTML original de Kajub, con portada de dos perfiles y servidor WebSocket propio en Cloudflare Workers + Durable Objects. No necesita instalar nada en los ordenadores de los alumnos. El profesor mantiene su navegador abierto durante toda la partida.

## 1. Instalación desde Windows

1. Descomprime el ZIP en una carpeta (no ejecutes directamente desde el ZIP).
2. Si no tienes Node.js, instala la versión LTS desde https://nodejs.org/.
3. Abre `INSTALAR-WINDOWS.cmd`. Instala Wrangler, abre la autorización de Cloudflare, publica el Worker y pide la contraseña del profesor. Inicia sesión en tu cuenta de Cloudflare cuando el navegador lo solicite. Utiliza una contraseña larga, única y que solo conozcan los profesores. No es el PIN de los alumnos.
4. Conserva la dirección `https://kajub-classroom.TU-SUBDOMINIO.workers.dev` que muestre Wrangler (la dirección real depende de tu cuenta). Si tu cuenta no tiene subdominio workers.dev, configúralo en el panel o sigue la indicación de Wrangler.

Alternativamente, abre PowerShell o CMD dentro de la carpeta y ejecuta estos comandos, uno por uno:

```powershell
npm install
npx wrangler login
npx wrangler deploy
npx wrangler secret put TEACHER_PASSWORD
```

En PowerShell, si la política de ejecución bloquea npm/npx, usa `npm.cmd` y `npx.cmd` o abre CMD. El último comando pide la contraseña de profesor sin guardarla en el HTML. Si necesitas cambiarla más adelante, repite el último comando.

## 2. Conectar tu dominio

En https://dash.cloudflare.com/:

1. Entra en **Workers & Pages** y abre **kajub-classroom**.
2. Ve a **Settings → Domains & Routes → Add → Custom Domain**.
3. Introduce el dominio o subdominio que poseas y tengas activo en Cloudflare. Si ya tienes una web en el dominio raíz, usa un subdominio independiente, por ejemplo `juego.tudominio.com`, para no sustituir tu sitio anterior.
4. Confirma la asociación y espera a que el estado del dominio y el certificado HTTPS estén activos. Cloudflare crea el DNS y certificado al añadir un Custom Domain; no hace falta crear un registro manual duplicado. Si el nombre tiene un CNAME o una asociación previa incompatible, resuelve ese conflicto antes de continuar.

No hay que modificar el HTML para añadir el dominio: la aplicación genera los enlaces al alumno y las conexiones WebSocket a partir del origen de la web. No publiques exclusivamente `public/index.html` en Pages/R2, porque la parte multijugador necesita el Worker y su Durable Object.

En las siguientes direcciones, sustituye `juego.tudominio.com` por tu nombre real:

- `https://juego.tudominio.com/` — portada.
- `https://juego.tudominio.com/profe` — profesor.
- `https://juego.tudominio.com/alumno` — alumno.
- `https://juego.tudominio.com/alumno?pin=123456` — enlace de ejemplo; el juego crea su PIN real.

## 3. Probar una partida

1. En un navegador, abre el área de profesor, usa el cuestionario de demostración o importa uno propio.
2. Pulsa Jugar, elige Móviles u ordenadores en vivo, deja activada la opción de mostrar pregunta y respuestas en los dispositivos y pulsa Abrir sala.
3. Introduce la contraseña configurada anteriormente. Debe aparecer un PIN de seis cifras y la indicación «Sala conectada a Cloudflare».
4. En dos ordenadores, o en dos perfiles de navegador distintos, abre el área del alumno e introduce el PIN y dos alias diferentes. El profesor verá ambos jugadores. Los alumnos no necesitan contraseña de profesor.
5. Pulsa Empezar. Comprueba que cada alumno recibe la pregunta, puede responder con el ratón o con las teclas 1–4 y recibe su puntuación; el profesor ve la distribución de respuestas y controla el ritmo.
6. Al terminar, abre Resultados y análisis y descarga el CSV para Excel. También se puede abrir el informe durante la partida desde el botón 📊 de los controles del profesor.
7. Comprueba que una contraseña errónea no permite crear una sala y un PIN que no existe da un aviso.

## 4. Qué se ha cambiado y qué se conserva

- Original: página única para USB, editor, importador PDF/TXT/CSV/JSON, puntuación, cronómetro, podio y modos locales. Para el juego online dependía de MQTT y PeerJS públicos, y contenía una dirección GitHub Pages concreta.
- Nuevo: portada y rutas profesor/alumno, enlace y QR del dominio actual, sala con PIN y transporte WebSocket propio en el mismo dominio, un Durable Object por PIN, contraseña de creación de salas validada por el servidor, hasta 100 conexiones de alumno simultáneas por sala (límite programado, no capacidad probada), separación de mensajes por alumno y controles del profesor conservados.
- Nuevo informe: jugadores, preguntas evaluadas, aciertos entre las respuestas recibidas, clasificación y análisis individual por pregunta. El porcentaje excluye preguntas sin respuesta del denominador; la columna de respuestas permite distinguirlas. El CSV mantiene las respuestas individuales y los totales por pregunta.
- Conservados: edición/importación, cuestionario de demostración, tiempo de lectura, música, pausas, puntuación, expulsión, modos locales y exportaciones originales. El QR, PDF y confeti usan las bibliotecas CDN del original; si una biblioteca no carga, las funciones que dependen de ella pueden no estar disponibles. La entrada manual con PIN no necesita QR.

## 5. Seguridad, persistencia y límites

- Los alumnos acceden por PIN y alias, sin cuenta personal. Usa alias sin datos identificativos, especialmente si son menores. La contraseña del profesor protege la creación online de salas, no el acceso a la interfaz de edición local (que no comparte cuestionarios con otros ordenadores). No se ha implementado un sistema de cuentas individuales.
- El juego se ejecuta en el navegador del profesor; Cloudflare retransmite mensajes, no almacena un historial permanente de notas ni de partidas. No cierres ni recargues la página del profesor: perderás la sesión y debes crear otra sala si se desconecta. Si se desconecta un alumno temporalmente, se intenta reconectar mientras la sala siga abierta.
- Los cuestionarios se guardan en localStorage del navegador que los edita, no se sincronizan entre profesores. Descarga el archivo .kajub.json como copia y el CSV al finalizar. Si cambias de dominio, el almacenamiento local no se comparte automáticamente.
- El PIN no sustituye un sistema de autenticación de alumnos. Para uso institucional público, considera Cloudflare Access para los profesores, limitación de conexiones por IP/reglas WAF compatibles con el plan, y políticas de privacidad/retención del centro. No se ha configurado Cloudflare Access/WAF automáticamente. No pongas un reto de navegador en las rutas WebSocket `/api/sala/*` sin comprobar antes la compatibilidad.
- La API de IA opcional del importador es la que venía en el original; se realiza desde el navegador y puede usar servicios externos. No envíes datos personales de alumnos a dichos servicios.
- Workers y Durable Objects SQLite están disponibles en el plan gratuito sujetos a las cuotas y límites de Cloudflare; revisa el consumo. No garantizamos 100 alumnos simultáneos sin una prueba de carga real.

## 6. Validación y archivos

`public/index.html`: interfaz y lógica del juego.
`src/worker.js`: enrutamiento y servidor de salas.
`wrangler.jsonc`: configuración Workers, assets y Durable Objects SQLite.
`tests/room.test.js`: pruebas con sockets simulados (`npm test`, no necesita instalar dependencias).

Se verificó la sintaxis JavaScript del cliente y servidor, y se superaron cuatro pruebas automatizadas simuladas: autenticación y colisiones, separación de mensajes y cierre de sala, límites de mensajes y ausencia de anfitrión, y protección de origen/rutas. No se pudo instalar Wrangler en el entorno de creación por falta de acceso a npm, y Chromium bloqueó la navegación de prueba. Por tanto, aún es necesario validar en Cloudflare con dos ordenadores reales, incluyendo la reconexión y la exportación. No se ha publicado ni asociado ningún dominio desde aquí.

Documentación oficial:
- https://developers.cloudflare.com/durable-objects/best-practices/websockets/
- https://developers.cloudflare.com/workers/static-assets/binding/
- https://developers.cloudflare.com/workers/configuration/routing/custom-domains/
- https://developers.cloudflare.com/workers/configuration/secrets/
- https://developers.cloudflare.com/workers/platform/pricing/
