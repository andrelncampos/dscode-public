<div align="center">

**🌐 Idioma:** [Português](../../README.md) | [English](README.en.md) | Español | [简体中文](README.zh-Hans.md) | [हिन्दी](README.hi.md)

</div>

<br/>

<div align="center">
<br/>
<br/>
<p align="center">
  <img src='https://avatars.githubusercontent.com/u/118287711?s=200&v=4' width='100' alt="DsCode"/>
</p>
<h1>DsCode</h1>

[![][github-license-shield]][github-license-link]
[![][github-stars-shield]][github-stars-link]

**Asistente de programación para la terminal, con múltiples modelos y desarrollo orientado a especificaciones.**

<br/>
</div>

**DsCode** es un asistente de programación que se ejecuta en la terminal. Conversas con modelos de **DeepSeek, OpenAI, Anthropic, Google Gemini, Z.AI GLM, Muse Spark y endpoints locales** — y él analiza, sugiere, revisa y escribe código en tu proyecto.

Además del chat, DsCode ofrece un flujo de **Desarrollo Orientado a Especificaciones (SDD)**: describes el objetivo, DsCode planifica, implementa y valida — y tú decides cuándo pedir una auditoría formal.

---

> **Manual de usuario:** empieza por la [Guía de uso (en inglés)](../manual/guia_en.md) o por el [manual completo (en inglés)](../manual/README_en.md); dentro de la TUI, escribe `/manual` o pulsa `?` y elige **Manual**.

## Qué hace único a DsCode

```mermaid
flowchart LR
    P["/spec-plan<br/>Planifica"] --> N["/spec-new<br/>Crea specs"]
    N --> I["/spec-implement<br/>Implementa"]
    I --> D["Entrega<br/>implemented"]
    D -. "opcional, selectivo" .-> S["/spec-stabilize<br/>Revisa y corrige"]
    D -. "opcional, a pedido" .-> T["/spec-test<br/>Audita y certifica"]
    T -- "Conformidad comprobada" --> A["audited"]
    T -. "Hallazgos: insumo del próximo /spec-plan" .-> P
```

| Capacidad               | Qué hace                                                                                         | Por qué ningún otro lo tiene                                                 |
| ----------------------- | ------------------------------------------------------------------------------------------------ | ---------------------------------------------------------------------------- |
| **Pipeline SDD**        | Ciclo de entrega: planificar → crear → implementar, con auditoría diagnóstica explícita opcional | Autonomía NONSTOP con gates deterministas — el LLM redacta, el código decide |
| **Multi-proveedor**     | DeepSeek, OpenAI, Anthropic, Google Gemini, Z.AI GLM, Muse Spark, endpoints locales               | Cambia de proveedor sin tocar una línea de configuración                     |
| **Skills como agentes** | Subagentes aislados con su propio modelo, tools y thinking                                       | Cada skill se ejecuta en sandbox — no contamina el contexto principal        |
| **MCP nativo**          | Conecta bases de datos, navegadores y APIs externas                                              | Integrado en las 3 capas: skills, specs y TUI                                |
| **Steering**            | Reglas persistentes que la IA sigue en todas las sesiones                                        | Control granular: añade, lista, edita y elimina reglas por posición          |

---

## Cómo funciona el SDD de DsCode

El SDD de DsCode existe para **entregar software**, no para acumular formalidades. Planifica lo necesario, implementa, valida de forma proporcional y termina con un resultado claro — incluso cuando quedan pendientes.

**NONSTOP es el comportamiento normal.** Una prueba fallida, un criterio textual no encontrado o un documento que diverge de la implementación no detienen el trabajo por sí solos: generan diagnóstico, una corrección acotada cuando es accionable, y el flujo continúa. Detenerse queda reservado a impedimentos reales: seguridad, permisos, integridad, cancelación explícita del usuario o imposibilidad de ejecutar con seguridad.

**Validación proporcional.** Durante la implementación el agente ejecuta comprobaciones locales y las pruebas ligadas al cambio. Ninguna invocación de implementación — `/spec-pipe` o un `/spec-implement` directo — ejecuta el bundle de calidad, la suite dirigida ni los comandos declarados por tarea como cierre: el hecho registrado es `not-applicable`, nada se aplaza y nada se recupera al cierre (ADR-032/ADR-039). Esos comandos siguen disponibles como acción explícita del desarrollador (CI, hook de pre-push) y dentro de `/spec-test`. Para revisar y corregir lo ya entregado existe `/spec-stabilize`: es **opcional y selectivo** — úsalo en specs críticas o complejas, con sospecha de defecto o antes de auditar —, corrige y reevalúa, y nunca certifica. El [Usage guide](../manual/guia_en.md) trae la tabla de decisión.

**Aprobación del shell antes de empezar.** Las etapas del SDD se ejecutan sin poder preguntar nada. Si el shell aún no está aprobado en el proyecto, DsCode pregunta **antes** de iniciar: puedes permitirlo solo en esta ejecución, en la sesión o siempre en el proyecto. Si lo deniegas, el SDD no empieza.

**Tres resultados terminales** para `/spec-pipe`:

| Resultado                 | Significado                                                                                        |
| ------------------------- | -------------------------------------------------------------------------------------------------- |
| `COMPLETED`               | Todas las tareas implementadas y persistidas, sin pendientes                                       |
| `COMPLETED_WITH_WARNINGS` | Trabajo entregado, con pendientes, verificaciones omitidas o tareas pendientes claramente listadas |
| `BLOCKED`                 | Impedimento obligatorio — seguridad, integridad, permisos, cancelación o runtime inutilizable      |

Ninguno de los tres depende de `audited`: el resultado describe la **implementación**. `/spec-pipe` ejecuta `spec-new → spec-implement` y **entrega**; nunca ejecuta `/spec-test` automáticamente. Ejecuta `/spec-test <n>` para la auditoría independiente: es la única autoridad que concede `audited`, solo con conformidad comprobada; cuando encuentra problemas, preserva `implemented` y graba un informe que `/spec-plan` puede consumir.

**El pipe no pierde tiempo intentando certificarse.** `/spec-pipe` no ejecuta el bundle de calidad, la suite dirigida ni los comandos de validación declarados por tarea: nada se aplaza, nada se recupera al cierre, y el hecho registrado es `not-applicable`. Los criterios textuales, las obligaciones no comprobadas y la divergencia documental entran en el informe como pendientes nombradas: nunca vetan la entrega ni reabren una tarea concluida. `/spec-test` mantiene la auditoría rigurosa; no corrige código ni reabre tareas, y no ejecutarlo nunca se presenta como aprobación.

**Política única de implementación.** `/spec-pipe` y un `/spec-implement` directo entregan bajo la misma política: sin veto funcional, sin certificación automática, sin bundle de calidad como condición para avanzar. La invocación elige orquestación (el pipe ejecuta también `spec-new`), nunca rigor — mismo ejecutor, misma autoridad de sellado y mismo estado duradero. El rigor pertenece a `/spec-test`, autoridad exclusiva de `audited`, y se ejecuta solo cuando se solicita.

**Agnóstico de stack.** Prettier, ESLint, TypeScript y npm no son requisitos universales: los validadores siguen la stack realmente detectada. .NET, Java, Python, Go, Rust, Delphi y otros recorren el mismo camino.

Detalle normativo: [AGENTS.md](../../AGENTS.md).

---

## Comparación rápida

|                     | DsCode                        | GitHub Copilot | Cursor      | Claude Code       | Amazon Kiro      |
| ------------------- | ----------------------------- | -------------- | ----------- | ----------------- | ---------------- |
| **Terminal nativo** | ✅ TUI nativa                 | ❌ Solo IDE    | ❌ Solo IDE | ✅ CLI            | ⚠️ IDE + CLI     |
| **Multi-proveedor** | ✅ Multi-proveedor            | ❌ Solo GitHub | ⚠️ Limitado | ❌ Solo Anthropic | ❌ Solo Bedrock  |
| **Pipeline SDD**    | ✅ Completo + auto-corrección | ❌             | ❌          | ❌                | ✅ IDE-based     |
| **Skills/Agentes**  | ✅ Subagentes aislados        | ❌             | ⚠️ Rules    | ⚠️ Hooks          | ✅ Powers        |
| **Gratis**          | ✅ Sin costo                  | ⚠️ Limitado    | ⚠️ Limitado | ⚠️ Créditos       | ❌ Costo Bedrock |

> **Amazon Kiro** es el competidor más cercano — ambos tienen SDD, Steering y Skills. La diferencia: DsCode es **nativo de terminal, multi-proveedor y gratuito**; Kiro está **atado a Amazon Bedrock y cobra por el uso de modelos**.

---

## Instalación

Ejecuta un comando. No necesita administrador ni Node.js. Luego abre una nueva terminal, entra en la carpeta de tu proyecto y escribe `dscode`.

**Windows (PowerShell):**

```powershell
irm https://raw.githubusercontent.com/andrelncampos/dscode-public/master/install.ps1 | iex
```

**Linux:**

```bash
curl -fsSL https://raw.githubusercontent.com/andrelncampos/dscode-public/master/install.sh | sh
```

Descarga la versión más reciente, verifica el SHA-256 y deja el comando `dscode` disponible en cualquier terminal, también para Claude Code. Ejecutarlo de nuevo actualiza. Para deshacer: `dscode --uninstall`.

**Instalar a mano.** Descarga el paquete desde la **[página de releases](https://github.com/andrelncampos/dscode-public/releases)**:

| Sistema       | Archivo                          |
| ------------- | -------------------------------- |
| Windows (x64) | `dscode-vX.Y.Z-windows-x64.zip`  |
| Linux (x64)   | `dscode-vX.Y.Z-linux-x64.tar.gz` |

Extráelo en una carpeta definitiva, abre una terminal en ella y ejecuta `.\dscode --install` (Windows) o `./dscode --install` (Linux). DsCode verifica actualizaciones automáticamente al iniciar.

### Línea de comandos

| Uso | Qué hace |
| --- | --- |
| `dscode` | Abre la TUI interactiva en el directorio actual. |
| `dscode -p "<texto>"` o `dscode --prompt "<texto>"` | Abre la TUI con el prompt ya rellenado. |
| `dscode --continue` | Abre la última conversación de este proyecto. |
| `dscode --run "<pedido>"` o `--run -` | Ejecuta un pedido sin abrir la interfaz (CI, scripts); `-` lee el pedido de la entrada estándar. |
| `dscode --sdd <comando>` | Verificaciones y estado del SDD para otro agente, como Claude Code. No usa modelo ni clave. |
| `dscode --quickstart` | Abre directamente el tour interactivo por el pipeline SDD. |
| `dscode --audit` | Modo auditoría segura: no ejecuta comandos de shell ni escribe archivos fuera de `.dscode`. |
| `dscode --install` | Deja el comando `dscode` disponible en cualquier terminal, sin administrador. `--uninstall` lo deshace. |
| `dscode --version` o `-v` | Muestra versión, Node y plataforma. |
| `dscode --self-check` | Verifica los assets instalados y los proveedores de validación. |
| `dscode --settings-lock-status` | Diagnostica los locks de configuración (solo lectura). |
| `dscode --settings-lock-recover` | Recupera locks de configuración comprobadamente abandonados. |
| `dscode --update` | Comprueba actualizaciones e instala la más reciente. |
| `dscode --help` o `-h` | Muestra la ayuda con las flags y los atajos de la TUI. |

**Sin interfaz (`--run`).** Acepta un pedido en texto, `/spec-pipe` o una etapa del SDD. La respuesta final sale por la salida estándar y los avisos por la salida de error. Como nadie puede aprobar nada durante la ejecución, registra el modelo y concede los permisos antes, por ejemplo con `trust.tools.bash.approved = true` en `.dscode/settings.json`.

```bash
dscode --run "corrige la prueba que falla en src/suma.test.ts"
(echo "Revisa este diff:"; git diff) | dscode --audit --run -
```

Con `--json`, la salida estándar trae un único objeto JSON: `status` (`done`, `failed`, `not-configured` o `needs-answer`), `exitCode`, `answer`, `error`, `pending`, `sessionId`, `model`, `usage` y `durationMs`. `usage` es nulo en las etapas del SDD.

**Probar los modelos registrados.** `dscode --run "/model-test-all"` hace un pedido real a cada registro activo, en una carpeta temporal: leer un archivo, escribir otro y responder. El proveedor cobra estas llamadas. Para probar solo uno, indica su nombre: `"/model-test-all <registro>"`.

**En el día a día.** En `/model`, `T` activa o desactiva tool calls y `M` activa o desactiva imágenes del modelo enfocado; `X` elimina el registro (si es global, los otros proyectos que lo usan quedan sin modelo hasta elegir otro). Al guardar una clave, DsCode verifica con el proveedor si es aceptada, sin generar texto ni costo; el registro queda guardado de todos modos. Mientras el modelo responde, escribe el próximo pedido y presiona `Enter`: queda en cola y se envía cuando la respuesta termina bien. Editar el texto lo saca de la cola.

Códigos de salida: `0` completado; `1` falló o el pedido es inválido; `2` falta configurar el modelo; `3` necesitaba una respuesta o un permiso, incluida la aprobación del shell en una etapa del SDD.

---

## Primer uso

### 1. Configura tu modelo

Ejecuta `dscode` dentro de tu proyecto. En el primer uso, escribe `/model-add`; el formulario te guía (nube, OpenRouter o local), deja tu primer modelo en uso y guarda la credencial **cifrada** en `.dscode/settings.json`. El cifrado evita la exposición accidental en texto plano, pero usa una clave incluida en el producto: trata `settings.json` como un archivo secreto y no lo compartas. Para ayuda en cualquier momento, pulsa `?` (atajos, comandos y Manual) y usa `/quickstart` para el tour guiado.

Modelos, endpoints y credenciales de LLM viven siempre en el archivo del proyecto; no hay una capa global para ellos. La única excepción es la configuración del servicio externo de búsqueda (`docs`), que puede heredarse de `~/.dscode/settings.json` cuando el proyecto no declara el bloque. Ver [configuration.md](../configuration.md).

### 2. Abre tu proyecto e inicia

```bash
cd /ruta/de/tu/proyecto
dscode
```

### 3. Haz el tour interactivo

Escribe `/quickstart` para un tour guiado. La IA demuestra el flujo de entrega SDD creando un proyecto de ejemplo — aprendes viéndolo ejecutarse, no leyendo documentación.

O ejecuta `dscode --quickstart` para ir directo al tour.

Para ir más allá del tour, abre el [Usage guide](../manual/guia_en.md): trae caminos por objetivo, consejos de uso diario, cuándo avanzar, estabilizar o auditar, y preguntas frecuentes. El [manual completo](../manual/README_en.md) está disponible dentro de la TUI en `/manual` o `?` → **Manual**.

---

## Usar con Claude Code

Puedes alternar entre Claude Code y DsCode en el mismo proyecto: por ejemplo, continuar aquí con un modelo más barato cuando se acabe el crédito allí. El roadmap, las specs y los documentos de `management/` son los mismos.

Al abrir un proyecto que tiene `management/roadmap.md`, DsCode busca Claude Code en el equipo (`~/.claude`) o en el proyecto (`.claude/`). Si lo encuentra, crea:

- skills con los mismos nombres que los comandos de aquí: `/spec-plan`, `/spec-new`, `/spec-implement`, `/spec-pipe` y `/spec-list`;
- `.claude/rules/dscode.md`, con las reglas de cada documento de `management/`;
- en `.claude/settings.json`, el bloqueo de lectura de las claves y conversaciones guardadas en `.dscode/`.

Las skills llaman a `dscode --sdd`, que entrega las instrucciones de la etapa, verifica el resultado y solo entonces cambia el estado. Esto no usa IA ni clave, pero el comando `dscode` debe funcionar en la terminal; si no funciona, ejecuta `dscode --install` una vez y reabre Claude Code. Cada herramienta anota en `management/cross-session/handoff.md` dónde se detuvo.

`/spec-test` y `/spec-stabilize` existen solo en DsCode. Trabaja en una spec con una herramienta a la vez. Un archivo que edites en `.claude/` ya no lo actualiza DsCode. Para no crear nada, usa `"claudeCodeIntegration": false` en `.dscode/settings.json`.

## Lo que puedes hacer

| Tarea                    | Escribe en el prompt                                                   |
| ------------------------ | ---------------------------------------------------------------------- |
| **Entender un proyecto** | "Explica la arquitectura de este proyecto en 3 frases."                |
| **Revisar código**       | "Revisa los cambios del último commit antes de hacer push."            |
| **Implementar feature**  | "Añade validación de email al formulario en `src/form.ts`."            |
| **Refactorizar**         | "Simplifica la función `processData()` sin cambiar el comportamiento." |
| **Investigar bug**       | "Analiza este stack trace y encuentra la causa."                       |
| **Crear tests**          | "Crea tests unitarios para `validateUser()` en `src/validators.ts`."   |
| **Planificar features**  | `/spec-plan` — describe qué quieres y la IA crea specs completas.      |
| **Crear reglas**         | `/steering-add usa siempre español para responder`                     |

---

## Comandos esenciales

Escribe `/` en el prompt para ver los comandos principales. Estos son los que más usarás:

| Comando                            | Descripción                                                                                        |
| ---------------------------------- | -------------------------------------------------------------------------------------------------- |
| `/new`                             | Nueva conversación — reinicia el contexto                                                          |
| `/model`                           | Cambiar entre los modelos configurados de los proveedores                                          |
| `/quickstart`                      | Tour interactivo por el pipeline SDD; la guía completa está en `/manual` o `?` → Manual               |
| `/spec-plan`                       | Planificar nuevas funcionalidades con specs                                                        |
| `/spec-pipe <n>[,<n>...]`          | Entrega SDD: new → implement, una spec por vez en el orden del roadmap (sin certificación automática) |
| [`/spec-stabilize`](../spec-stabilize_en.md) | Opcional y selectivo: revisa y corrige la implementación entregada hasta estabilizarla; **nunca certifica** |
| [`/spec-test`](../spec-test_en.md) | Auditoría diagnóstica independiente de una spec; concede `audited` solo con conformidad comprobada |
| `/init`                            | Crear `AGENTS.md` con instrucciones para la IA                                                     |
| `/steering-add`                    | Añadir regla que la IA sigue en todas las sesiones                                                 |
| `/budget`                          | Ver costo del proyecto por modelo y zona horaria                                                   |
| `/context`                         | Ver contexto efectivo por sesión/ruta, límites, compactación, tokens, costo y caché                |

> El menú de `/` muestra solo los principales. Escribe parte del nombre para encontrar cualquier otro (ej.: `/notes`), pulsa `?` con el campo vacío para verlos todos por grupo o usa `/manual` para el manual de uso.

---

## Skills y agentes autónomos

`/skills` y `/skill` sin argumentos abren la misma **Central de Skills** en la TUI: liste y busque por nombre, descripción o palabras clave, vea instrucciones completas con desplazamiento, cree/edite sin YAML, importe desde una ruta (incluidos espacios y comillas) o contenido pegado, duplique, seleccione para el próximo mensaje, active/desactive en la conversación, elimine con confirmación segura y recargue el catálogo. La vista del documento original repara skills inválidas, los conflictos de edición externa se informan sin sobrescribirse y la importación analiza antes de confirmar, avisando de recursos complementarios (`scripts`, `mcp.json`) que no se copian ni ejecutan. Las plantillas permanentes y stacks siguen protegidos; duplicar no transfiere herramientas, credenciales, confianza, MCP ni steering. El texto, las imágenes y las skills seleccionadas del prompt se preservan al abrir y volver de la Central; los subcomandos textuales de `/skill` siguen disponibles.

Las skills son guías en Markdown que enseñan a la IA a trabajar de una forma específica. DsCode carga skills de 3 fuentes:

| Ubicación                            | Uso                                                                                                                           |
| ------------------------------------ | ----------------------------------------------------------------------------------------------------------------------------- |
| `templates/skills/` (built-in)       | 6 skills integradas — 3 cargadas siempre (`karpathy-guidelines`, `project-structure`, `sdd-workflow`); las demás bajo demanda |
| `./.dscode/skills/<nombre>/SKILL.md` | Skills del proyecto (mayor precedencia)                                                                                       |
| `./.agents/skills/<nombre>/SKILL.md` | Skills del proyecto (compatibilidad)                                                                                          |

Las skills pueden ejecutarse como **agentes autónomos** (`mode: agent`) — cada uno con su propio modelo, herramientas y thinking, ejecutándose en sandbox sin contaminar el contexto principal.

```yaml
# Ejemplo: .agents/skills/reviewer/SKILL.md
name: reviewer
description: Revisa código en busca de bugs y mejoras
mode: agent
model: deepseek-flash
tools: [read, grep, glob, bash]
```

Campos reconocidos en el frontmatter de `SKILL.md`:

| Campo | Obligatorio | Valores | Efecto |
| --- | --- | --- | --- |
| `name` | no | texto | Nombre mostrado; si falta, vale el nombre de la carpeta. |
| `description` | no | texto | Finalidad mostrada en el selector; no activa la skill por sí sola. |
| `keywords` | no | lista de palabras/expresiones | Gatillos explícitos de activación automática (palabra/expresión completa, sin caja ni acentos). |
| `inclusion` | no | `auto` (predeterminado) o `manual` | `manual` mantiene la skill fuera de la carga automática; entra solo cuando la seleccionas con `/skills`. |
| `mode` | no | `prompt` (predeterminado) o `agent` | `agent` ejecuta la skill como subagente aislado. |
| `tools` | sí en `mode: agent` | lista no vacía | Herramientas disponibles para el subagente. Una configuración inválida se diagnostica y la skill queda indisponible (nunca se convierte silenciosamente en `prompt`); una herramienta inexistente produce un error de la skill. |
| `model` | no | id o clave de instancia | Modelo declarado del subagente; la matriz activa resuelve la instancia ejecutora y una divergencia se registra como diagnóstico. |
| `thinking` | no | `enabled` o `disabled` | Preferencia de thinking del subagente; la divergencia se diagnostica sin rechazar la ejecución. |
| `maxTurns` | no | entero positivo | Límite de turnos del subagente (predeterminado 50). |
| `timeout` | no | entero positivo (ms) | Tiempo máximo del subagente (predeterminado 300000). |
| `steering` | no | lista de reglas de política MCP | Cada regla tiene la forma `- MCP: <acción> mcp__<patrón>`, con acción `allow`, `ask` o `deny`, aplicada mientras la skill está cargada. |

La carpeta de la skill puede contener también un `mcp.json` local con la misma forma `{ "servers": { ... } }`; esos servidores existen solo mientras la skill está activa, nunca sobrescriben la configuración explícita del proyecto y se eliminan cuando la última skill se desactiva (ver [mcp.md](../mcp.md)).

**Ciclo de vida y gestión.** Las skills `auto` se activan por nombre canónico o `keywords` declaradas (palabra/expresión completa, Unicode/acentos/caja normalizados); las manuales con `/skills`, `#nombre` o `/skill enable <nombre>`. `isLoaded` significa instrucciones efectivamente activas en el contexto de la sesión, nunca solo descubrimiento. `/skill disable <nombre>` deja de enviar instrucciones en las próximas solicitudes sin borrar el historial, aislado por sesión (las sesiones técnicas SDD no heredan skills ni MCP de la conversación). Gestión: `/skill list`, `/skill show <nombre>`, `/skill create <nombre> [descripción]`, `/skill edit <nombre>`, `/skill import <ruta>`, `/skill enable|disable <nombre>`, `/skill delete <nombre> --confirm` y `/skill refresh`; crear/importar escribe solo en `./.dscode/skills/` y borrar exige confirmación explícita. Las skills `agent` reciben el cuerpo completo del `SKILL.md` separado de los metadatos, solo herramientas declaradas y solo sus propios servidores MCP; la matriz sigue siendo la autoridad efectiva de modelo/thinking. Stacks: `/stack-list`, `/stack-db <sqlserver|postgres|mysql>` y `/stack-init <nombre>` (crea una skill local del proyecto, nunca escribe en directorios de instalación).

---

## Seguridad

| Práctica                                    | Por qué                                                       |
| ------------------------------------------- | ------------------------------------------------------------- |
| **Revisa comandos antes de permitir**       | La IA puede sugerir `rm`, `sudo` o acceso a red               |
| **Haz commit antes de tareas grandes**      | `git reset --hard` deshace todo si algo sale mal              |
| **Revisa los diffs**                        | DsCode muestra cada cambio — la IA puede equivocarse          |
| **Nunca hagas commit ni compartas `settings.json`**   | Contiene tu clave de API (el `.dscode/.gitignore` que crea DsCode ya lo excluye)         |
| **Usa una rama separada para experimentos** | `git checkout -b experimento-ia` antes de cambios arriesgados |

> **La lectura no está protegida.** La IA puede leer cualquier archivo local que el proceso pueda abrir, y lo leído se envía al modelo configurado — incluidos archivos como `.env`. Para exigir confirmación o bloquear lecturas, usa el alcance `read-in-cwd` en `permissions` (denegarlo también bloquea todos los comandos de shell); ver [permission_en.md](../permission_en.md). La escritura sigue confinada al proyecto.

Los alcances de permiso y las opciones del prompt de confirmación están en [permission.md](../permission.md); la notificación por script al final del turno está en [notify.md](../notify.md).

---

## Licencia y origen

**DsCode se distribuye bajo la licencia MIT.** Los binarios y demás artefactos públicos pueden usarse, copiarse, redistribuirse, modificarse, sublicenciarse y venderse sin royalties — para uso personal, académico, profesional o comercial.

DsCode es software de código fuente cerrado con distribuciones ejecutables disponibles bajo la licencia MIT. El código fuente de las modificaciones específicas de DsCode no forma parte de la distribución pública. Por este motivo, DsCode no se presenta como software de código abierto.

**Permisos MIT (binarios distribuidos):**

- ✅ Uso personal, académico, profesional y comercial
- ✅ Redistribución y creación de espejos
- ✅ Sublicenciamiento y reventa
- ✅ Inclusión en productos y artefactos científicos
- ✅ Benchmarking y publicación de resultados
- ✅ Modificación del artefacto distribuido, cuando sea técnicamente posible

Este proyecto deriva de [DeepCode (lessweb/deepcode-cli)](https://github.com/lessweb/deepcode-cli), originalmente bajo licencia MIT. El aviso de copyright original se preserva en [LICENSE](../../LICENSE) y [NOTICE](../../NOTICE). Consulte [THIRD_PARTY_NOTICES.md](../../THIRD_PARTY_NOTICES.md) para la lista completa de componentes y licencias.

---

## Canales oficiales

| Canal        | Link                                                                                                       |
| ------------ | ---------------------------------------------------------------------------------------------------------- |
| **GitHub**   | [github.com/andrelncampos/dscode-public](https://github.com/andrelncampos/dscode-public)                                 |
| **Releases** | [github.com/andrelncampos/dscode-public/releases](https://github.com/andrelncampos/dscode-public/releases) |
| **Issues**   | [github.com/andrelncampos/dscode-public/issues](https://github.com/andrelncampos/dscode-public/issues)                   |

⚠️ Instala DsCode **solo** desde los canales oficiales. No confíes en versiones de sitios de terceros.

---

<!-- LINK GROUP -->

[github-license-link]: https://github.com/andrelncampos/dscode-public/blob/master/LICENSE
[github-license-shield]: https://img.shields.io/github/license/andrelncampos/dscode-public?color=4d6BFE&labelColor=black&style=flat-square
[github-stars-link]: https://github.com/andrelncampos/dscode-public/stargazers
[github-stars-shield]: https://img.shields.io/github/stars/andrelncampos/dscode-public?color=yellow&labelColor=black&style=flat-square
