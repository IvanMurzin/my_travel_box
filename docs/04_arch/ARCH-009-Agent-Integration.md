# ARCH-009 — Agent Integration (Cursor Rules + AGENTS.md + Skills)

## 1) Почему твой "skill" не скопировался автоматически

### Cursor

Чтобы правила применялись **автоматически по путям**, у `.cursor/rules/*.mdc` должны быть корректные frontmatter поля, включая `globs` (и/или `alwaysApply`). ([Cursor][5])

Рекомендация:

* `global.mdc` — `alwaysApply: true`
* отдельные `.mdc` по слоям/папкам — с `globs:`:

  * `lib/domain/**`
  * `lib/data/**`
  * `lib/presentation/**`
  * `lib/core/**`
  * `lib/core_ui/**`

### Codex / AGENTS.md

Codex читает `AGENTS.md` каскадно от repo root к текущей директории. ([OpenAI для разработчиков][6])
Рекомендация:

* `AGENTS.md` в корне (глобальные правила)
* при необходимости — дополнительные `AGENTS.md` внутри `backend/` и `lib/core_ui/` (узкие правила)
