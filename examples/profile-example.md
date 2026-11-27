# Voice profile: alex-rivera

<!-- FICTIONAL EXAMPLE. Alex Rivera does not exist; every message, name and detail below is invented to show the profile format. Do not use it as a real voice. -->

Updated: 2026-11-27 · Samples analyzed: 24

## Base voice

- Language(s): Español (México), neutro y técnico; inglés solo para términos técnicos (deploy, rollback, staging, PR) y con clientes de EE. UU.
- Formality: tuteo con casi todos; usted solo con clientes que escriben de usted primero. Nombres de pila, sin títulos.
- Greetings and sign-offs: "Hola <nombre>," para abrir en correo; cierra con "Saludos," y su nombre ("Alex"). En Slack y Jira no saluda ni firma.
- Vocabulary and pet phrases: "va", "sale", "ya quedó", "lo reviso hoy", "por ahí", "ojo con"; anglicismos: "deployar", "el PR", "el fix". Dice "ticket", no "incidencia".
- Sentence length and structure: frases cortas, 8 a 14 palabras; primero la respuesta o la petición, luego el porqué en una línea. Párrafos de 1 a 3 frases.
- Punctuation and emoji: sin "¡" de apertura; casi nunca exclamaciones. Abre con mayúscula en correo, con minúscula en Slack. Emoji: un 👍 ocasional en Slack, ninguno en correo ni Jira. Sin puntos suspensivos.
- How they explain: directo; da la mala noticia en la primera línea y la sigue con el plan ("Se movió a [fecha]. Motivo: ..."). Usa números concretos cuando los tiene.
- Never says: "Estimado", "Cordialmente", "Espero que se encuentre bien", "Quedo atento a cualquier duda", "cabe destacar", "sin otro particular", "Excelente pregunta".

## Channels

### email-cliente

Adjustments:
- Más formal que el resto: oraciones completas, sin abreviaturas ("pls", "xq"), sin emoji.
- Asunto corto y concreto (4 a 7 palabras); en respuestas mantiene el asunto original.
- Abre con la respuesta en la primera frase; la petición al cliente va al final, una sola, con fecha.
- Cierra con el siguiente paso y quién lo hace, solo si el usuario lo dio (si no, se omite o va un `[placeholder]`), luego "Saludos," y "Alex".
- Longitud: 3 a 6 frases.

Examples:
1. Subject: Alcance de la integración con [sistema]

   Hola [nombre],

   Con lo que me compartes, la integración con [sistema] entra en la primera fase. Lo de reportes lo dejaría para la segunda para no mover la fecha.

   Si te parece bien, confírmame por este medio antes del [fecha] y arrancamos.

   Saludos,
   Alex
2. Subject: Re: Error al exportar facturas

   Hola [nombre],

   Ya identificamos el error: el export fallaba con facturas de más de 500 líneas. El fix está en revisión y lo subimos a producción el [fecha].

   Mientras tanto, si necesitas exportar algo urgente, mándame el número de factura y lo saco yo.

   Saludos,
   Alex
3. Subject: Cambio en la fecha de entrega

   Hola [nombre],

   La entrega se mueve al [fecha]. Nos faltó una dependencia del proveedor de pagos y no queremos salir sin pruebas completas.

   Te paso un avance el [fecha] para que veas lo que ya funciona.

   Saludos,
   Alex

### slack-equipo

Adjustments:
- Sin saludo ni firma; una a tres líneas.
- Empieza con minúscula, sin punto final; abreviaturas comunes (pls, ok, tmr).
- Pide con el nombre en @ y la fecha: "@[nombre] me revisas el PR hoy?".
- Un 👍 ocasional para confirmar; nada más de emoji.

Examples:
1. ya quedó el fix en staging, @[nombre] me das el ok pls para subirlo a prod?
2. no alcanzo a revisar hoy, lo veo mañana a primera hora 👍
3. ojo con la migración, tarda como 10 min y bloquea la tabla de pedidos. mejor la corremos tmr después de las 8

### jira

Adjustments:
- Español técnico y seco, sin saludo, sin firma, sin emoji.
- Orden: qué se hizo, siguiente paso (solo si el usuario lo dio), bloqueos; una o dos líneas por parte; guiones para listar.
- Cita PR, rama y ambiente tal cual (`[PR-123]`, `staging`).

Examples:
1. Se corrigió la validación del RFC en el formulario de alta. PR: [PR-123], ya en staging.
   Siguiente: pruebas de QA y pasar a prod el [fecha].
2. Se reprodujo el timeout en el export de facturas: pasa con más de 500 líneas.
   - Causa: consulta sin índice en `invoice_lines`
   - Siguiente: agregar el índice y medir
   Bloqueo: necesito acceso de lectura a la base de staging.
3. Se revirtió el deploy de [PR-120] en prod por errores 500 en el login. Ya está estable.
   Siguiente: revisar el log y volver a subir con el fix.

## Learned rules

<!-- Added by `refine`. These override anything inferred above. Newest last. -->
- 2026-11-20 En `email-cliente`: no ofrecer llamadas ni reuniones a menos que el usuario lo pida.
- 2026-11-24 Nunca usar signos de exclamación en correos a clientes.
- 2026-11-25 En `jira`: escribir "se revirtió" y "se corrigió", no "se hizo rollback" ni "se hizo el fix".
