#!/usr/bin/env bash

set -euo pipefail

if [ $# -gt 1 ]; then
  echo -e "Usage:
	$0 [/path/to/directory/]
"
fi


# testa se tem podman
if [ ! -x /usr/bin/podman ]; then
	echo "500 Tamo sem podman, paizao"
	exit 1
fi


# pega o rootdir onde tem os subdir com containerfile
# ex: /foo/bar
# 	     /xablau/Containerfile
# 	     /jabiraca/Containerfile
# rootdir eh o /foo/bar

cont_path="${1:-contFiles}"



# pega os sub dir como nome da imagem
images=( $(ls -r "${cont_path}") )

for img in "${images[@]}"; do
  tag_file="${cont_path}/${img}/tag"
  tag=""

  [ -f "${tag_file}" ] && tag=$(<"${tag_file}" ) || tag="latest"

  if ! podman image exists "${img}:${tag}"; then
     podman build -t "${img}:${tag}" "${cont_path}/${img%:*}" || exit
     echo -e "-> ${img}:${tag}\n\tCreated - OK"
  else
     echo -e "-> ${img}:${tag}\n\tExists  - OK"
  fi
done



echo "200 ok"
