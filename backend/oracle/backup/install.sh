#!/usr/bin/env bash
# Yedəyi serverdə quraşdırır (bir dəfə; təkrar işlətmək təhlükəsizdir — mövcud env/açarı saxlayır).
#   scp -r backend/oracle/backup lisany:/tmp/lisany-backup
#   ssh lisany 'sudo bash /tmp/lisany-backup/install.sh'
# Sonra /etc/lisany/backup.env-ə PAR URL, /etc/lisany/backup-recipients.txt-ə public açar yaz
# (README.md → «Quraşdırma»). Heç bir sirr çap olunmur.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
[[ $EUID -eq 0 ]] || { echo "sudo ilə işlət"; exit 1; }

command -v age >/dev/null || { echo "age quraşdırılır"; apt-get install -y age >/dev/null; }

install -d -m 700 /etc/lisany /var/backups/lisany
install -m 755 "$HERE/lisany-backup.sh" /usr/local/sbin/lisany-backup
[[ -e /etc/lisany/backup.env ]] || install -m 600 "$HERE/backup.env.example" /etc/lisany/backup.env
[[ -e /etc/lisany/backup-recipients.txt ]] || install -m 644 /dev/null /etc/lisany/backup-recipients.txt
chmod 600 /etc/lisany/backup.env

install -m 644 "$HERE/lisany-backup.service" /etc/systemd/system/lisany-backup.service
install -m 644 "$HERE/lisany-backup.timer" /etc/systemd/system/lisany-backup.timer
systemctl daemon-reload
systemctl enable --now lisany-backup.timer >/dev/null

echo "quraşdırıldı. Qalan:"
grep -q '^BACKUP_PAR_URL=.' /etc/lisany/backup.env \
  && echo "  ✓ BACKUP_PAR_URL yazılıb" || echo "  ✗ /etc/lisany/backup.env → BACKUP_PAR_URL"
grep -q '^age1' /etc/lisany/backup-recipients.txt \
  && echo "  ✓ public açar var" || echo "  ✗ /etc/lisany/backup-recipients.txt → age1… public açarı"
echo "  sınaq: sudo systemctl start lisany-backup && journalctl -u lisany-backup -n 30"
systemctl list-timers lisany-backup.timer --no-pager | head -3
