#!/usr/bin/env bash
# PreToolUse hook: bloqueia `npm` e `npx` (este projeto usa pnpm).
# Recebe JSON via stdin com tool_input.command.
# Sai com código 2 + mensagem em stderr para bloquear e instruir o Claude.

set -euo pipefail

input="$(cat)"
command="$(printf '%s' "$input" | jq -r '.tool_input.command // ""')"

# Regex: npm/npx no início, ou após espaço, ; , && , || , | , (
if printf '%s' "$command" | grep -qE '(^|[[:space:];&|()])npm([[:space:]]|$)'; then
  cat >&2 <<'MSG'
🚫 Comando `npm` bloqueado neste projeto.

Este projeto utiliza **pnpm**. Reescreva o comando substituindo `npm` por `pnpm`:

| npm                    | pnpm                            |
|------------------------|---------------------------------|
| npm install            | pnpm install                    |
| npm i <pkg>            | pnpm add <pkg>                  |
| npm i -D <pkg>         | pnpm add -D <pkg>               |
| npm i -g <pkg>         | pnpm add -g <pkg>               |
| npm uninstall <pkg>    | pnpm remove <pkg>               |
| npm run <script>       | pnpm <script>                   |
| npm test               | pnpm test                       |
| npm ci                 | pnpm install --frozen-lockfile  |

Refaça a chamada Bash com o equivalente em pnpm.
MSG
  exit 2
fi

if printf '%s' "$command" | grep -qE '(^|[[:space:];&|()])npx([[:space:]]|$)'; then
  cat >&2 <<'MSG'
🚫 Comando `npx` bloqueado neste projeto.

Este projeto utiliza **pnpm**. Use `pnpm dlx` no lugar de `npx`:

| npx                       | pnpm                           |
|---------------------------|--------------------------------|
| npx <pkg>                 | pnpm dlx <pkg>                 |
| npx <pkg> <args>          | pnpm dlx <pkg> <args>          |
| npx -y <pkg>              | pnpm dlx <pkg>                 |
| npx --package=foo cmd     | pnpm --package=foo dlx cmd     |

Refaça a chamada Bash trocando `npx` por `pnpm dlx`.
MSG
  exit 2
fi

exit 0
