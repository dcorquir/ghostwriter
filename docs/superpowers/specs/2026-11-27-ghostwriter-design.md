# Ghostwriter — Design

Fecha: 2026-11-27 · Estado: borrador para aprobación

## Intención y por qué

Una skill de Claude **genérica y open source** que redacta mensajes con la voz de quien la usa. El usuario la "entrena" con textos propios y la skill destila un **perfil de voz** que luego aplica al redactar. Debe ser **portable**: se instala globalmente en Claude Code (sirve para todos los proyectos) y también en Claude Desktop/claude.ai. Se publica en GitHub sin datos personales: el motor es público y los perfiles son privados.

Canales objetivo de la v1: **correo a clientes**, **Slack con el equipo** y **comentarios en Jira**.

## Objetivos

- Redactar borradores que suenen como el usuario, ajustados al canal.
- Entrenamiento simple: pegar textos o apuntar a archivos o carpetas.
- Mejora con el uso: las correcciones del usuario quedan en el perfil.
- Soportar varios perfiles (otra persona o variantes de uno mismo).
- Funcionar igual en Claude Code y en Desktop.

## No-objetivos (v1)

- Enviar o publicar por defecto: la skill **solo redacta**.
- Fine-tuning de modelos, embeddings o servidores. El "entrenamiento" es destilar los textos en un markdown.
- Sincronizar perfiles entre máquinas (se hace a mano: copiar la carpeta o usar un repo privado del usuario).

## Anti-objetivos (sería un fracaso aunque funcione)

- Que el repo público contenga o filtre textos o perfiles de alguien.
- Que suene a "IA genérica": frases de relleno, entusiasmo artificial, estructura de plantilla.
- Que invente compromisos, fechas o datos hacia un cliente que el usuario no dio.
- Que envíe algo sin que el usuario lo confirme de forma explícita.

## Enfoques considerados

- **A. Una sola skill con subcomandos (elegido).** Un `SKILL.md` que enruta por acción y carga referencias por canal. Es la única opción portable a Desktop (que acepta skills en zip, no plugins) y además se puede distribuir como plugin marketplace para Claude Code.
- B. Plugin con varias skills: más modular, pero en Desktop habría que instalar cada pieza por separado.
- C. Skill más servidor MCP para los perfiles: permite sincronizar, pero exige correr un servidor. Es excesivo para la v1.

## Interfaz (decidida)

Nombre: **`ghostwriter`**. Uso: `/ghostwriter <acción> [args]`. También se activa con lenguaje natural ("respóndele al cliente…", "escríbele al equipo en Slack…").

| Acción | Qué hace |
|---|---|
| `train [perfil]` | Recibe textos (pegados, archivos o carpetas), los clasifica por canal, extrae patrones y crea o actualiza el perfil. |
| `write [canal] <pedido>` | Redacta usando el perfil activo. Si no se da el canal, lo infiere o lo pregunta. |
| `refine <corrección>` | Guarda una corrección del usuario ("nunca digo 'estimado'") como regla en el perfil. |
| `profiles` | Lista los perfiles, muestra el activo y permite cambiarlo. |

Sin acción explícita, se asume `write`.

## Perfil de voz (decidido)

Un markdown autocontenido por perfil, en `~/.ghostwriter/profiles/<nombre>.md`, con dos capas:

1. **Voz base:** idioma(s), tuteo/usted, vocabulario y muletillas, largo de frases, puntuación, emojis, cómo explica, palabras que nunca usa.
2. **Registro por canal** (`email-cliente`, `slack-equipo`, `jira`): ajustes de tono y estructura, más 3 a 5 ejemplos reales representativos.
3. **Reglas aprendidas:** lista que crece con `refine`, y que tiene prioridad sobre lo inferido.

Las muestras crudas se guardan opcionalmente en `~/.ghostwriter/samples/<perfil>/` para poder reentrenar. Fuera de Claude Code (Desktop), el perfil se incluye dentro del zip de la skill o se pega en la conversación; por eso tiene que ser un solo archivo legible.

## Canales extensibles (decidido)

Los tres canales (`email-cliente`, `slack-equipo`, `jira`) vienen como ejemplo y listos para usar, pero un canal es solo una sección del perfil. `train` puede crear canales nuevos (WhatsApp, LinkedIn…) y `write` infiere el canal según los que existan en el perfil. Los `channel-*.md` del repo son guías opcionales de convenciones; un canal sin guía usa solo lo que dice el perfil.

## Comportamiento en Desktop (decidido)

En Desktop/claude.ai no hay acceso al disco del usuario. `write` usa el perfil que viene dentro del zip (o uno pegado en la conversación). `train` y `refine` funcionan, pero al final entregan **el perfil actualizado completo** para que el usuario lo guarde y vuelva a empaquetar. Flujo sugerido: entrenar en Claude Code y usarla en ambos lados.

## Decisiones del builder (para revisar)

- **Perfil activo:** se guarda en `~/.ghostwriter/config.md`. En Desktop se usa el perfil empaquetado (si hay varios, se pregunta cuál).
- **Privacidad:** guardar las muestras crudas es opt-in (por defecto no). `package-desktop.sh` nunca incluye muestras, solo el perfil elegido. Los ejemplos dentro del perfil se consideran sensibles y `.gitignore` excluye `profiles/` y `samples/`.
- **Idioma:** `SKILL.md` y las referencias se escriben en inglés. La `description` lleva frases de activación en inglés y en español, y la skill redacta en el idioma del perfil o del pedido.

## Estructura del repo

```
ghostwriter/
  skills/ghostwriter/
    SKILL.md                 # enrutador + reglas generales de redacción
    references/
      train.md               # cómo analizar muestras y escribir el perfil
      channel-email.md       # convenciones de correo a clientes
      channel-slack.md
      channel-jira.md
      profile-template.md    # plantilla del perfil
      sending.md             # extra opcional: envío con conectores
  examples/profile-example.md  # perfil ficticio de demostración
  .claude-plugin/              # manifiesto de plugin marketplace
  scripts/package-desktop.sh   # arma el zip para Desktop (opcionalmente con un perfil)
  README.md (inglés), LICENSE (MIT), .gitignore (excluye perfiles y muestras)
```

## Envío opcional (extra)

`references/sending.md`: si el entorno tiene Gmail, Slack o Atlassian conectados, después de redactar **ofrece** crear el borrador en Gmail o publicar el comentario en Jira o el mensaje en Slack, siempre con confirmación explícita. Si no hay conectores, no menciona nada.

## Restricciones

- Cumplir el formato de Agent Skills (frontmatter `name` y `description`; la descripción debe disparar bien con pedidos de redacción).
- Que `SKILL.md` sea liviano y el detalle se cargue desde `references/` cuando haga falta.
- Funcionar sin scripts obligatorios (en Desktop no hay acceso al disco del usuario).
- Si falta un perfil, guiar a hacer `train` o redactar en tono neutro avisando al usuario.

## Se deja al builder

- La redacción exacta de los prompts internos y de las heurísticas de análisis de estilo.
- El formato del manifiesto del plugin y el contenido del README.
- Cómo se clasifican las muestras por canal (heurística o preguntar al usuario).
- Las evals de prueba (recomendado: comparar redacciones con y sin perfil usando muestras ficticias).
