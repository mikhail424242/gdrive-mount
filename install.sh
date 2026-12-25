#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
TARGET_BIN="$HOME/.local/bin"
MOUNTPOINT="$HOME/gdrive"

mkdir -p "$TARGET_BIN" "$MOUNTPOINT"

install -m 755 "$SCRIPT_DIR/bin/gdrive-mount" "$TARGET_BIN/gdrive-mount"
install -m 755 "$SCRIPT_DIR/bin/gdrive-umount" "$TARGET_BIN/gdrive-umount"
install -m 755 "$SCRIPT_DIR/bin/gdrive-status" "$TARGET_BIN/gdrive-status"

echo "Скрипты установлены в $TARGET_BIN:"
echo "  - gdrive-mount"
echo "  - gdrive-umount"
echo "  - gdrive-status"
echo "Точка монтирования подготовлена: $MOUNTPOINT"

if [[ ":$PATH:" != *":$TARGET_BIN:"* ]]; then
    if ! grep -Fq '.local/bin' "$HOME/.bashrc" 2>/dev/null; then
        echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.bashrc"
        echo "Добавлен ~/.local/bin в ~/.bashrc (выполните: source ~/.bashrc или откройте новый терминал)."
    else
        echo "Напоминание: откройте новый терминал или выполните 'source ~/.bashrc', чтобы команды были в PATH."
    fi
fi

echo
echo "=== Проверка зависимостей ==="
MISSING_APT=()
command -v fusermount3 >/dev/null 2>&1 || MISSING_APT+=(fuse3)
command -v jq >/dev/null 2>&1 || MISSING_APT+=(jq)
command -v python3 >/dev/null 2>&1 || MISSING_APT+=(python3)

if [[ ! -e /dev/fuse ]]; then
    echo "[!] Не найден /dev/fuse — для rclone mount требуется поддержка FUSE на хосте."
else
    echo "[OK] /dev/fuse доступен"
fi

if [[ "${#MISSING_APT[@]}" -gt 0 ]]; then
    echo "[!] Не хватает пакетов: ${MISSING_APT[*]}"
    echo "    Установите командой: sudo apt update && sudo apt install -y ${MISSING_APT[*]}"
else
    echo "[OK] fuse3, jq, python3 установлены"
fi

if command -v rclone >/dev/null 2>&1; then
    echo "[OK] rclone установлен: $(rclone version | head -n 1)"
else
    echo "[!] rclone не установлен. Установите актуальную официальную версию:"
    echo "    curl -fsSL -o /tmp/rclone-current-linux-amd64.deb https://downloads.rclone.org/rclone-current-linux-amd64.deb"
    echo "    sudo dpkg -i /tmp/rclone-current-linux-amd64.deb && rclone version"
fi

echo
echo "Дальше настройте remote 'gdrive' и мастер-пароль через 'rclone config' (см. README.md)."
