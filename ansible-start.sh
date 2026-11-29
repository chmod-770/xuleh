#!/usr/bin/env bash

set -euo pipefail

vol_path="./volumes/ansible"
if ! [ -d "${vol_path}" ]; then
  mkdir -p "${vol_path}"
fi

cmd_args=( run -d -ti
  -v "${vol_path}:/home/ansible:z"
  --name "ansible"
  --hostname "ansible" 
  --network node0
  --ip6 "fd00:f0da:5e:f000::cafe"
  "ansible:centos10"
)

echo "podman ${cmd_args[@]}"
CONT_ID=$(podman "${cmd_args[@]}")

if [ $? -eq 0 ]; then
  podman exec -ti "${CONT_ID}" /usr/bin/chown ansible:ansible /home/ansible
else
  echo "deu red"
fi

echo "${CONT_ID}"
