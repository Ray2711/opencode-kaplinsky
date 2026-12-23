<!-- Место под логотип: положите .github/assets/logo-light.svg и logo-dark.svg, затем раскомментируйте:
<p align="center">
  <a href="https://github.com/kingograder/opencode-kaplinsky">
    <picture>
      <source srcset=".github/assets/logo-dark.svg" media="(prefers-color-scheme: dark)">
      <img src=".github/assets/logo-light.svg" alt="Kaplinsky" width="240">
    </picture>
  </a>
</p>
-->

<p align="center"><b>Kaplinsky</b> — внимательный и аккуратный агент OpenCode с досье для каждого пользователя.</p>

<p align="center">
  <a href="LICENSE"><img alt="License: MIT" src="https://img.shields.io/github/license/kingograder/opencode-kaplinsky?style=flat-square"></a>
  <a href="https://opencode.ai"><img alt="OpenCode V2" src="https://img.shields.io/badge/OpenCode-V2-6b9eff?style=flat-square"></a>
  <a href="https://github.com/kingograder/opencode-kaplinsky/commits/main"><img alt="Last commit" src="https://img.shields.io/github/last-commit/kingograder/opencode-kaplinsky?style=flat-square"></a>
</p>

<p align="center"><a href="README.md">English</a> | <b>Русский</b></p>

---

## Быстрый старт

```sh
curl -fsSL https://raw.githubusercontent.com/kingograder/opencode-kaplinsky/main/install.sh | bash
```

Затем выберите агента `kaplinsky` в OpenCode или сделайте его агентом по умолчанию:

```jsonc
{
  "default_agent": "kaplinsky"
}
```

<!-- Место под демо: положите .github/assets/demo.png, затем раскомментируйте:
<p align="center"><img src=".github/assets/demo.png" alt="Онбординг Kaplinsky" width="720"></p>
-->

## Что он делает

Kaplinsky работает как внимательный и аккуратный коллега: делает ровно то,
о чём попросили, спрашивает при неясности, проверяет факты в интернете, не
втягивает секреты в разговор, не оставляет мусора и выбирает минимальное
решение, подходящее задаче.

- **Досье** — `.kaplinsky.yaml` в проекте или `~/.kaplinsky.yaml` хранит
  полустатичные факты о машине, ответы пользователя и записанные ошибки;
  раскладку задаёт `agents/kaplinsky/dossier.schema.yaml`.
- **Онбординг** — при первом знакомстве агент проводит интерактивный опрос
  (`kaplinsky-briefing`) и собирает систему (`kaplinsky-collecting`).
- **Память об ошибках** — после поправки пользователя он пишет
  `mistakes: {key, rule}` и перечитывает их в конце работы.
- **Секреты остаются снаружи** — он никогда не читает `.env`, ключи и файлы
  с персональными данными; секреты попадают в контекст, только если
  пользователь вставил их сам.
- **Маленькая база** — предполагаются только bash (PowerShell на Windows)
  и git; uv рекомендуется для Python/YAML, остальные инструменты
  используются, если они есть в досье или их разрешил пользователь.
- **Чистая git-идентичность** — в созданных им репозиториях локальные
  `user.name` и `user.email` берутся из брифинга; без email-трейлеров.
- **Коммиты** — по одному коммиту на каждый изменённый файл: короткий
  заголовок и описание на три предложения.

## Требования

- [OpenCode](https://opencode.ai) V2
- `bash`
- `git` — для установки однострочником
- `curl` — для самого однострочника
- [uv](https://docs.astral.sh/uv/) — рекомендуется для Python и YAML;
  агент проверяет, установлен ли он, прежде чем на него полагаться

## Установка

Однострочник выше запускает `install.sh`: при подаче через pipe скрипт
клонирует репозиторий во временную директорию и удаляет её при выходе. Он
копирует агента и схему досье в `~/.config/opencode/agents/kaplinsky/`, а
скиллы — в `~/.config/opencode/skills/`. Существующие файлы перезаписываются.

Опции идут после `-s --`:

```sh
curl -fsSL https://raw.githubusercontent.com/kingograder/opencode-kaplinsky/main/install.sh | bash -s -- --config-dir DIR
```

- `--config-dir DIR` — установить в другую директорию конфигурации OpenCode
  (по умолчанию `${XDG_CONFIG_HOME:-$HOME/.config}/opencode`).

Или из клона:

```sh
git clone https://github.com/kingograder/opencode-kaplinsky.git
cd opencode-kaplinsky
./install.sh
```

## Досье

```yaml
schema: 1
system: # полустатичные факты о машине, собираются только shell-инструментами
  os: {family: macos, name: macOS, version: 15.8.3}
briefing: # ответы онбординга
  script_language: bash
  runtime: bun+uv
mistakes: # записанные ошибки и как делать правильно
  - key: echoed briefing answers
    rule: report only what the user may not know
```

Полная раскладка — в
[`agents/kaplinsky/dossier.schema.yaml`](agents/kaplinsky/dossier.schema.yaml).

## Настройка

- Правьте `agents/kaplinsky/AGENT.md`, чтобы изменить поведение агента, затем
  снова запустите `./install.sh`.
- Добавляйте скилл как `skills/<name>/SKILL.md` с `name` и `description` во
  frontmatter.
- Постоянно нужные правила держите в `AGENT.md`; ситуационные правила,
  каталоги и процедуры — в скиллах.

## Что внутри

<details>
<summary>Файлы репозитория</summary>

| Путь | Что это |
| --- | --- |
| `agents/kaplinsky/AGENT.md` | Промпт агента: роль, принципы общения и работы |
| `agents/kaplinsky/dossier.schema.yaml` | Каноническая раскладка досье (`.kaplinsky.yaml`) |
| `skills/kaplinsky-agent-design/` | Как писать скиллы, промпты и правила |
| `skills/kaplinsky-briefing/` | Онбординг-опрос и быстрые пробники: вопросы, скрипты и куда сохраняются ответы |
| `skills/kaplinsky-code-validation/` | Проверка линтером и форматом для каждого языка |
| `skills/kaplinsky-collecting/` | Сбор фактов о машине в секцию досье `system` |
| `skills/kaplinsky-wiki-clean-code/` | Приёмы рефакторинга и правила чистого кода |
| `skills/kaplinsky-wiki-design-systems/` | UI-киты для нативных GUI и WebUI |
| `skills/kaplinsky-wiki-frameworks/` | Инструментарии для CLI, TUI, GUI и Web |
| `install.sh` | Устанавливает агента в OpenCode |

</details>

## Лицензия

MIT
