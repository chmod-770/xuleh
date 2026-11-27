#!/usr/bin/env bash

set -euo pipefail

vol_path="./volumes/ansible"
if ! [ -d "${vol_path}" ]; then
	mkdir -p "${vol_path}"
fi

CONT_ID=$( podman run -d -ti \
	-v "${vol_path}:/home/etho:z" \
	--name ansible ansible:centos10)

if [ $? -eq 0 ]; then
	podman exec -ti "${CONT_ID}" /usr/bin/chown etho:etho /home/etho
fi

echo "${CONT_ID}"
