# tasks/

Ansible-задачи. Точка входа — `main.jsonnet` → `{ system, user }`.

Порядок сборки в `main.jsonnet`: **dev → cli → rust → media → desktop**.

| Каталог | Что покрывает |
|---|---|
| [`dev/`](dev/) | rustup, клон `cli-rs`, пакеты для GPUI |
| [`cli/`](cli/) | Shell, CLI-утилиты, herdr/neopane, nvim, пакеты system |
| [`rust/`](rust/) | `cargo install` своих утилит из `cli-rs` |
| [`media/`](media/) | Терминальные медиа (mocp) и cleanup старого mpd/rmpc |
| [`desktop/`](desktop/) | GUI только на `gui_workstations` |

Новую область: подкаталог + `main.jsonnet` + импорт в `tasks/main.jsonnet`.
