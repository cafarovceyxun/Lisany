#!/usr/bin/env zsh
# Admin paneli (https://lisany.cafarovceyxun.com) hesabını yaradır və ya parolunu dəyişir.
#   zsh backend/oracle/create_admin.sh <email>
#   zsh backend/oracle/create_admin.sh --check     # parolsuz yoxlama (+ adminlərin açar sayı)
#   zsh backend/oracle/create_admin.sh --lock <email>  # parolu bağla: giriş yalnız açarla (README → «Admin girişi: giriş açarı»)
# Parolu SƏN yazırsan: ekranda görünmür, heç yerə yazılmır, serverə yalnız ssh stdin-i ilə gedir.
set -euo pipefail

# Server ~/.ssh/config-dəki `Host lisany` adı ilə (backend/README.md → «SSH»); repoda IP/açar yolu yoxdur.
HOST=${LISANY_SSH:-lisany}
DIR=${0:A:h}
ARG=${1:-}

[[ -n $ARG ]] || { echo "İstifadə: zsh backend/oracle/create_admin.sh <email> | --check | --lock <email>"; exit 1; }
LOCK=
if [[ $ARG == --lock ]]; then LOCK=1; ARG=${2:-}; fi
if [[ $ARG != --check && ! $ARG =~ '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$' ]]; then
  echo "E-poçt düzgün deyil: $ARG"; exit 1
fi

# Hər işə salınma öz faylını alır — iki pəncərədə eyni anda işləsə biri digərinin faylını silməsin.
REMOTE=/tmp/lisany_create_admin_$$_$RANDOM.py
scp -q $DIR/create_admin.py $HOST:$REMOTE
cleanup() { ssh $HOST "rm -f $REMOTE" 2>/dev/null || true; }
trap cleanup EXIT

if [[ $ARG == --check ]]; then
  ssh $HOST "sudo python3 -I $REMOTE --check" </dev/null
  exit
fi
if [[ -n $LOCK ]]; then
  ssh $HOST "sudo python3 -I $REMOTE --lock '$ARG'" </dev/null
  echo "Parol menecerindəki köhnə admin parolunu da sil — artıq heç nəyə yaramır."
  exit
fi

echo "Parol yazılanda ekranda heç nə görünmür — bu normaldır. Yapışdırmaq (Cmd+V) da olar, sonra Enter."
read -rs "PW?$ARG üçün parol (ən azı 12 simvol): "; echo
PW=${PW%$'\r'}
echo "  (${#PW} simvol qəbul edildi)"
(( ${#PW} >= 12 )) || { unset PW; echo "Parol ən azı 12 simvol olmalıdır — yenidən işlət."; exit 1; }
read -rs "PW2?Eyni parolu təkrar yaz: "; echo
PW2=${PW2%$'\r'}
[[ $PW == "$PW2" ]] || { unset PW PW2; echo "Parollar eyni deyil — yenidən işlət."; exit 1; }
unset PW2

printf '%s' "$PW" | ssh $HOST "sudo python3 -I $REMOTE '$ARG'"
unset PW
echo "Giriş: https://lisany.cafarovceyxun.com — parolu parol menecerində saxla."
