# Privacy Policy

`gdrive-mount` is a set of open-source shell helper scripts that run strictly locally on the user's machine on top of `rclone`.

## Data Collection and Transmission

- The project does **not** operate any backend servers.
- The project does **not** collect telemetry, usage metrics, or analytics.
- The project does **not** transmit personal data, credentials, or Google Drive content to the author or any third party.

## Google Drive Access

All Google Drive API requests go directly between the user's device and Google using the user's own OAuth Client ID and Client Secret configured in Google Cloud Console. The author has no access to your Google account, OAuth tokens, or files.

## Local Storage

- Credentials and OAuth tokens are stored solely on the user's local machine in `~/.config/rclone/rclone.conf` (encrypting this file with an `rclone` master password is strongly recommended).
- VFS cache data, mount logs, and per-mount temporary RC environment files are stored locally under `~/.cache/rclone/`.
- The local RC HTTP interface binds exclusively to `127.0.0.1` on an ephemeral port with a random one-time password generated per mount (and saved with `umask 077`). The temporary RC file is removed on unmount or failed mount.

## Third-Party Software

Google Drive API access is handled directly by [`rclone`](https://rclone.org/) in accordance with Google's API Services User Data Policy and Privacy Policy.

---

## Краткое резюме (RU)

`gdrive-mount` — набор локальных open-source shell-скриптов поверх `rclone`. Проект не использует серверы, не собирает телеметрию или аналитику и не передаёт ваши данные или содержимое Google Drive автору или третьим лицам. Все запросы к Google Drive API идут напрямую между вашим компьютером и Google с использованием вашего собственного OAuth Client ID и Client Secret. Учётные данные и токены хранятся только локально в `~/.config/rclone/rclone.conf` (рекомендуется шифрование мастер-паролем). Локальный RC HTTP-интерфейс слушает исключительно `127.0.0.1` на случайном свободном порту с одноразовым паролем на каждое монтирование.
