# Third-Party Notices

Este documento identifica os componentes de terceiros incorporados nos artefatos distribuídos do DsCode, seus titulares de copyright e respectivas licenças.

---

## 1. Projeto upstream: DeepCode

O DsCode deriva do projeto **DeepCode**, desenvolvido por lessweb.

- **Repositório original:** https://github.com/lessweb/deepcode-cli
- **Copyright:** Copyright (c) 2025 lessweb
- **Licença:** MIT License

### Texto da licença MIT do DeepCode (upstream)

```
MIT License

Copyright (c) 2025 lessweb

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

---

## 2. Modificações do DsCode

As modificações realizadas sobre o DeepCode são mantidas por:

- **Copyright:** Copyright (c) 2026 André Luis Nogueira Campos
- **Distribuição:** sob MIT License, conforme [LICENSE](LICENSE)
- **Código-fonte:** privado; não integra a distribuição pública

---

## 3. Dependências de runtime incorporadas

Os artefatos distribuídos do DsCode incluem as seguintes dependências de terceiros, bundled pelo processo de build (esbuild):

| Pacote | Versão | Licença | Notas |
|---|---|---|---|
| `@anthropic-ai/sdk` | ^0.104.1 | MIT | Anthropic API client |
| `@modelcontextprotocol/client` | ^2.6.0 | Apache-2.0 | Official MCP TypeScript client SDK |
| `chalk` | ^5.6.2 | MIT | Terminal string styling |
| `ejs` | ^6.0.1 | Apache-2.0 | Template engine |
| `gradient-string` | ^3.0.0 | MIT | Gradient text |
| `gray-matter` | ^4.0.3 | MIT | YAML frontmatter parser |
| `ignore` | ^7.0.5 | MIT | .gitignore parser |
| `ink` | ^7.0.4 | MIT | React for CLIs |
| `ink-gradient` | ^4.0.1 | MIT | Ink gradient component |
| `openai` | ^6.35.0 | Apache-2.0 | OpenAI API client |
| `pdf-lib` | ^1.17.1 | MIT | PDF manipulation |
| `pdf-parse` | ^2.4.5 | MIT | PDF text extraction |
| `react` | ^19.2.5 | MIT | UI library |
| `tesseract.js` | ^7.0.0 | Apache-2.0 | OCR engine |
| `undici` | ^8.4.1 | MIT | HTTP client |
| `zod` | ^4.4.3 | MIT | Schema validation |

> **Nota:** Esta lista corresponde às dependências diretas declaradas em `package.json`.
> Execute `npm ls --all --production` no repositório para a árvore completa de dependências com metadados de licença.

### Avisos de licença Apache-2.0

Os componentes distribuídos sob Apache-2.0 (`@modelcontextprotocol/client`, `ejs`, `openai`, `tesseract.js`) requerem a preservação do aviso de copyright e da cópia da licença Apache 2.0. O texto integral da Apache License, Version 2.0 está disponível em: https://www.apache.org/licenses/LICENSE-2.0

---

## 4. Runtime: Node.js

Os binários SEA do DsCode incorporam o runtime **Node.js**:

- **Projeto:** https://nodejs.org/
- **Copyright:** Copyright Node.js contributors
- **Licença:** MIT License com avisos adicionais
- **Avisos completos:** https://github.com/nodejs/node/blob/main/LICENSE

---

## 5. Separação de componentes

| Componente | Origem | Licença |
|---|---|---|
| Código base (DeepCode fork) | lessweb/deepcode-cli | MIT (upstream) |
| Modificações DsCode | André Luis Nogueira Campos | MIT (distribuição pública) |
| Dependências de runtime | Terceiros (ver tabela acima) | MIT / Apache-2.0 |
| Código-fonte privado do núcleo | André Luis Nogueira Campos | Proprietário (não distribuído) |

---

## 6. Verificação de conformidade

Para auditar as licenças de todas as dependências:

```sh
npm ls --all --production
# ou com metadata de licença:
npx license-checker --production --summary
```
