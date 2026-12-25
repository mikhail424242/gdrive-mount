# gdrive-mount

Safe `rclone` Google Drive mount, upload-aware unmount, and status helpers for Linux.

`gdrive-mount` wraps `rclone mount` with an isolated VFS disk cache (up to 10 GB per mount), multi-mount support, a loopback-only RC interface protected by a per-mount random password, upload progress reporting, and safe unmounting that waits for pending uploads before clearing the local cache. All scripts run strictly locally on your machine with no telemetry or external servers.

See [PRIVACY.md](PRIVACY.md) for the privacy policy and [LICENSE](LICENSE) for the MIT License.

---

# Быстрая установка rclone для Google Drive на Ubuntu/Linux

Набор скриптов для ручного монтирования Google Drive в `~/gdrive` с локальным VFS-кэшем до 10 ГБ, отслеживанием прогресса выгрузки и безопасным размонтированием с автоочисткой кэша.

> Секреты (`rclone.conf`, OAuth-токены и пароли) в репозиторий **не входят** — на новой машине нужно один раз пройти `rclone config` (можно использовать свой существующий OAuth Client ID/Secret из Google Cloud Console).

---

## Содержимое репозитория
- `install.sh` — устанавливает скрипты в `~/.local/bin/`, создаёт `~/gdrive` и проверяет зависимости.
- `bin/gdrive-mount` — монтирует `gdrive:` → `~/gdrive` или любую указанную пару `remote:` + каталог (запрашивает мастер-пароль `rclone.conf`, изолированный кэш до 10 ГБ, отдельный свободный локальный порт RC с одноразовым паролем).
- `bin/gdrive-status` — показывает статус монтирования, размер кэша и прогресс текущих выгрузок (`--all` — по всем активным точкам).
- `bin/gdrive-umount` — ждёт завершения всех фоновых выгрузок, размонтирует указанную точку (`~/gdrive` по умолчанию) и автоматически очищает её локальный кэш (поддерживает `--force` для срочного отключения без очистки кэша).

---

## Быстрая установка на новой машине

### 1. Склонируйте репозиторий и запустите установщик
```bash
git clone https://github.com/mikhail424242/gdrive-mount.git
cd gdrive-mount
./install.sh
```
Если `~/.local/bin` только что добавился в `~/.bashrc`, выполните `source ~/.bashrc` или откройте новый терминал.

### 2. Установите зависимости и свежий `rclone`
```bash
sudo apt update && sudo apt install -y fuse3 jq python3 curl
curl -fsSL -o /tmp/rclone-current-linux-amd64.deb https://downloads.rclone.org/rclone-current-linux-amd64.deb
sudo dpkg -i /tmp/rclone-current-linux-amd64.deb && rclone version
```

### 3. Настройте `rclone config` (OAuth + мастер-пароль)
> Если OAuth Client ID ещё не создан: откройте [Google Cloud Console](https://console.cloud.google.com/) → создайте проект → **APIs & Services → Library → Google Drive API → Enable** → **Google Auth Platform / Audience → External → Publish App** *(верификация не требуется, но без публикации токен истекает каждые 7 дней)* → **Clients / Credentials → Create Client → Desktop app**.
>
> При заполнении данных External-приложения в Google Cloud Console можно указать URL этого репозитория (`https://github.com/mikhail424242/gdrive-mount`) и ссылку на политику конфиденциальности (`https://github.com/mikhail424242/gdrive-mount/blob/main/PRIVACY.md`).

Запустите в терминале:
```bash
rclone config
```

**Часть A — создать remote `gdrive`:**
1. `n` *(New remote)*
2. `name>` → **`gdrive`**
3. `Storage>` → **`drive`** *(Google Drive)*
4. `client_id>` → ваш **Client ID**
5. `client_secret>` → ваш **Client Secret**
6. `scope>` → **`1`** *(Full access all files — `drive`)*
7. `service_account_file>` → **Enter** *(пусто)*
8. `Edit advanced config?` → **`n`**
9. `Use web browser to automatically authenticate rclone with remote?` → **`y`**
   - В браузере выберите Google-аккаунт; при предупреждении *«Google hasn't verified this app»* нажмите **Advanced → Go to … (unsafe)**.
10. `Configure this as a Shared Drive (Team Drive)?` → **`n`**
11. `Keep this "gdrive" remote?` → **`y`**

**Часть B — поставить мастер-пароль на `~/.config/rclone/rclone.conf`:**
1. `s` *(Set configuration password)*
2. `a` *(Add Configuration password)*
3. Введите и подтвердите мастер-пароль
4. `q` → `q` *(выйти)*

*(Альтернатива: если вы переносите уже зашифрованный `~/.config/rclone/rclone.conf` со старой машины, достаточно положить его по тому же пути с правами `chmod 600 ~/.config/rclone/rclone.conf` — тогда шаг 3 можно пропустить.)*

---

## Проверка и шпаргалка

```bash
# Подключить Google Drive (попросит мастер-пароль)
gdrive-mount

# Посмотреть статус, размер кэша и прогресс выгрузки
gdrive-status

# Безопасно отключить (дождётся окончания всех выгрузок и очистит кэш)
gdrive-umount

# Отключить срочно без ожидания (недогруженные файлы останутся в кэше до следующего gdrive-mount)
gdrive-umount --force
```

### Несколько точек монтирования одновременно
Каждая точка получает свой изолированный кэш, лог и локальный RC-порт, поэтому можно параллельно подключать несколько каталогов или remote:
```bash
# Подключить вторую точку (например, подпапку или другой remote)
gdrive-mount gdrive:Work ~/gdrive-work
gdrive-mount gdrive2: ~/gdrive2

# Посмотреть статус конкретной точки или всех сразу
gdrive-status ~/gdrive2
gdrive-status --all

# Размонтировать конкретную точку (не затрагивая остальные)
gdrive-umount ~/gdrive2
gdrive-umount --force ~/gdrive-work
```

### Пути и параметры
- Точка монтирования по умолчанию: `~/gdrive`
- Локальный VFS-кэш: `~/.cache/rclone/vfs-<имя>-<хэш>` (мягкий лимит `10G`, автоочистка старше `24h`, полная очистка при обычном `gdrive-umount`)
- Логи монтирования: `~/.cache/rclone/mount-<имя>-<хэш>.log`

---

## Документация и лицензия
- [PRIVACY.md](PRIVACY.md) — политика конфиденциальности
- [LICENSE](LICENSE) — лицензия MIT
