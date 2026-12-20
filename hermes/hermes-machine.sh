#!/bin/sh
name=$1
export HERMES_HOME=/opt/data

p=$PPID
while [ -n "$p" ] && [ "$p" != 1 ] && [ "$(cat /proc/$p/comm 2>/dev/null)" != sshd-session ]; do
  p=$(awk '/^PPid:/{print $2}' /proc/$p/status 2>/dev/null)
done
[ -n "$p" ] && [ "$p" != 1 ] || exit 1
sshpid=$p

port=
for f in /proc/$sshpid/fd/*; do
  s=$(readlink "$f") || continue
  case $s in socket:\[*\]) ;; *) continue ;; esac
  ino=${s#socket:[}; ino=${ino%]}
  hex=$(awk -v ino="$ino" 'NR>1 && $4=="0A" && $10==ino {split($2,a,":"); print a[2]}' /proc/net/tcp)
  [ -n "$hex" ] && port=$((0x$hex)) && break
done
[ -n "$port" ] || exit 1

H=/opt/hermes/.venv/bin/hermes
"$H" machines remove "$name" >/dev/null 2>&1
"$H" machines add "$name" "ssh://vscode@127.0.0.1:$port" --no-test >/dev/null 2>&1

while kill -0 "$sshpid" 2>/dev/null; do sleep 1; done

"$H" machines remove "$name" >/dev/null 2>&1
