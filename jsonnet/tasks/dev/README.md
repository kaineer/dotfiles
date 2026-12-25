# tasks/dev/

Инструменты разработки. Идут **до** `cli/` (yazi и другие cargo-установки ждут rustup).

## System (become)

| Файл | Что ставит |
|---|---|
| `gpui.jsonnet` | пакеты для сборки с GPUI (`build-essential`, Wayland/X11/Vulkan, fontconfig, …) |

## User (home)

| Файл | Что делает |
|---|---|
| `rustup.jsonnet` | rustup через install.sh |
| `cli-rs.jsonnet` | клон/pull `~/git/config/cli-rs` |
