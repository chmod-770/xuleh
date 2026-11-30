#!/usr/bin/env bash

set -euo pipefail

user='etho'

vol_path="./volumes/ansible"

if ! [ -d "${vol_path}" ]; then
  mkdir -p "${vol_path}"
fi

cmd_args=( run -d -ti
  -v "${vol_path}:/home/${user}:z"
  --name "ansible"
  --hostname "gerimum" 
  --network node0
  --ip6 "fd00:f0da:5e:f000::cafe"
  "xuleh"
)

echo "podman ${cmd_args[@]}"
CONT_ID=$(podman "${cmd_args[@]}")

if [ $? -eq 0 ]; then
  #podman exec -ti "${CONT_ID}" /usr/bin/chown "${user}:${user}" "/home/${user}"
  bash_args="mkdir -m 700 -p /home/${user}/.ssh && ssh-keygen -C 'ansible@gerimum' -N '' -f /home/${user}/.ssh/id_ed25519 && chown -R ${user}:${user} /home/${user}/"

  cmd_args=( exec -ti "${CONT_ID}" bash -c "${bash_args}" )
  podman "${cmd_args[@]}"
else
  echo "deu red"
fi

echo "${CONT_ID}"
