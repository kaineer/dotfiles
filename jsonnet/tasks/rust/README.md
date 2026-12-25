# tasks/rust/

Свои Rust-утилиты из репозитория `cli-rs`. Идут **после** `dev/` и `cli/` (нужны rustup и checkout `cli-rs`).

| Файл | Что делает |
|---|---|
| `cli.jsonnet` | `cargo install --path` для имён из `config/rust-scripts.jsonnet`; чистка конфликтующих symlink’ов в `~/bin` |

Список бинарников менять в `config/rust-scripts.jsonnet`, не здесь.
Клон/pull репозитория — в [`../dev/cli-rs.jsonnet`](../dev/cli-rs.jsonnet).
