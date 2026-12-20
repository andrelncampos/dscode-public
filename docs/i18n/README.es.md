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

**El asistente de IA que planifica, implementa, verifica y audita código automáticamente — con cero vendor lock-in.**

<br/>
</div>

**DsCode** es un asistente de programación que se ejecuta en la terminal. Conversas con modelos de **DeepSeek, OpenAI, Anthropic, Google Gemini, Z.AI GLM, Muse Spark y endpoints locales** — y él analiza, sugiere, revisa y escribe código en tu proyecto.

La diferencia: DsCode es el **único** asistente con un pipeline completo de Desarrollo Orientado a Especificaciones (SDD). No solo escribe código — **planifica** qué construir, **verifica** la calidad, **implementa** las tareas y **audita** el resultado. Todo con corrección automática en cada etapa.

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

Descarga el binario desde la **[página de releases](https://github.com/andrelncampos/dscode-public/releases)**. Requiere **[Node.js 24+](https://nodejs.org)**.

| Sistema       | Archivo                          |
| ------------- | -------------------------------- |
| Windows (x64) | `dscode-vX.Y.Z-windows-x64.zip`  |
| Linux (x64)   | `dscode-vX.Y.Z-linux-x64.tar.gz` |

Extrae y ejecuta `./dscode`. DsCode verifica actualizaciones automáticamente al iniciar.

### Línea de comandos

| Uso | Qué hace |
| --- | --- |
| `dscode` | Abre la TUI interactiva en el directorio actual. |
| `dscode -p "<texto>"` o `dscode --prompt "<texto>"` | Abre la TUI con el prompt ya rellenado. |
| `dscode --quickstart` | Abre directamente el tour interactivo por el pipeline SDD. |
| `dscode --audit` | Modo auditoría segura: no ejecuta comandos de shell ni escribe archivos fuera de `.dscode`. |
| `dscode --version` o `-v` | Muestra versión, Node y plataforma. |
| `dscode --self-check` | Verifica los assets instalados y los proveedores de validación. |
| `dscode --update` | Comprueba actualizaciones e instala la más reciente. |
| `dscode --help` o `-h` | Muestra la ayuda con las flags y los atajos de la TUI. |

---

## Primer uso

### 1. Configura tu modelo

Ejecuta `dscode` dentro de tu proyecto. En el primer uso, escribe `/model` y elige la opción de agregar modelo en la pestaña **Modelos**; el registro sigue las opciones numeradas (nube, OpenRouter o local), prueba el modelo y guarda la credencial **cifrada** en `.dscode/settings.json` — nunca en texto plano. Para ayuda en cualquier momento, pulsa `?` (atajos, comandos y Manual) y usa `/quickstart` para el tour guiado.

Modelos, endpoints y credenciales de LLM viven siempre en el archivo del proyecto; no hay una capa global para ellos. La única excepción es la configuración del servicio externo de búsqueda (`docs`), que puede heredarse de `~/.dscode/settings.json` cuando el proyecto no declara el bloque. Ver [configuration.md](../configuration.md).

### 2. Abre tu proyecto e inicia

```bash
cd /ruta/de/tu/proyecto
dscode
```

### 3. Haz el tour interactivo

Escribe `/quickstart` para un tour guiado. La IA demuestra el pipeline SDD completo creando un proyecto de ejemplo — aprendes viéndolo ejecutarse, no leyendo documentación.

O ejecuta `dscode --quickstart` para ir directo al tour.

Para ir más allá del tour, abre el [Usage guide](../manual/guia_en.md): trae caminos por objetivo, consejos de uso diario, cuándo avanzar, estabilizar o auditar, y preguntas frecuentes. El [manual completo](../manual/README_en.md) está disponible dentro de la TUI en `/manual` o `?` → **Manual**.

---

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

Escribe `/` en el prompt para ver el menú completo. Estos son los que más usarás:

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
| `/context`                         | Ver tokens, costo y caché de la sesión                                                             |

> Escribe `/` en el prompt para abrir el menú completo de comandos — incluyendo gestión de modelos, notas, MCP y skills — y usa `/manual` para el manual de uso.

---

## Skills y agentes autónomos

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
| `description` | no | texto | Resumen mostrado en el selector y usado para cargar la skill por palabras clave. |
| `inclusion` | no | `auto` (predeterminado) o `manual` | `manual` mantiene la skill fuera de la carga automática; entra solo cuando la seleccionas con `/skills`. |
| `mode` | no | `prompt` (predeterminado) o `agent` | `agent` ejecuta la skill como subagente aislado. |
| `tools` | sí en `mode: agent` | lista | Herramientas disponibles para el subagente; una lista ausente o inválida devuelve la skill a `prompt`. Una herramienta declarada que no existe en el runtime produce un error de la skill. |
| `model` | no | id o clave de instancia | Modelo declarado del subagente; la matriz activa resuelve la instancia ejecutora y una divergencia se registra como diagnóstico. |
| `thinking` | no | `enabled` o `disabled` | Preferencia de thinking del subagente; la divergencia se diagnostica sin rechazar la ejecución. |
| `maxTurns` | no | entero positivo | Límite de turnos del subagente (predeterminado 50). |
| `timeout` | no | entero positivo (ms) | Tiempo máximo del subagente (predeterminado 300000). |
| `steering` | no | lista de reglas de política MCP | Cada regla tiene la forma `- MCP: <acción> mcp__<patrón>`, con acción `allow`, `ask` o `deny`, aplicada mientras la skill está cargada. |

La carpeta de la skill puede contener también un `mcp.json` local con la misma forma `{ "servers": { ... } }`; esos servidores existen solo mientras la skill está en uso (ver [mcp.md](../mcp.md)).

---

## Seguridad

| Práctica                                    | Por qué                                                       |
| ------------------------------------------- | ------------------------------------------------------------- |
| **Revisa comandos antes de permitir**       | La IA puede sugerir `rm`, `sudo` o acceso a red               |
| **Haz commit antes de tareas grandes**      | `git reset --hard` deshace todo si algo sale mal              |
| **Revisa los diffs**                        | DsCode muestra cada cambio — la IA puede equivocarse          |
| **Nunca hagas commit de `settings.json`**   | Contiene tu clave de API (`.gitignore` ya lo excluye)         |
| **Usa una rama separada para experimentos** | `git checkout -b experimento-ia` antes de cambios arriesgados |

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
