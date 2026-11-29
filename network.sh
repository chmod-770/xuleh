#!/usr/bin/env bash

set -euo pipefail

USAGE_MSG="Usage:
	$0 [subnet] [subnet count 1-15] NETWORK_NAME
ex.:
	# subnet: fd00::/64 & nome: mgmt
	$: $0 fd00::/64 mgmt

	# cria 15 subredes com um nome cada
	$: $0 fd00:bebe:cafe:fX00::/64 15 mgmt-X

	# essa ultima opt, criara 16 subredes /64
	# iniciando em f000:: ate ff00::
	# cada net tera o nome mgmt-0 ate mgmt-f
"

function usage(){
  out=1
  stt_code=0
  if [ $1 -ne 0 ]; then
    out=2
    stt_code=$1
  fi
  echo "$USAGE_MSG" >&"$out"
  exit "${stt_code}"
}

subnet=""
sub_counter=1
net_name=""

case $# in 
  2) subnet=$1; net_name=$2;;
  3) subnet=$1; sub_counter=$2 net_name=$3 ;;
  *) usage 2;;
esac

if [ $sub_counter -lt 1 ]; then
  usage 2
fi


c=0
until [ $c -eq $sub_counter ]; do
  n=$net_name
  if [ $sub_counter -ne 1 ]; then
    n="${net_name}${c}"
  fi

  hc=$( printf '%x' "$c")
  s="${subnet/X/$hc}"

  cmd_args=(network create --ignore --internal --ipv6 --gateway "${s%/64}fffe" --subnet "$s" "$n")
  echo "podman ${cmd_args[@]}"
  podman "${cmd_args[@]}"

  ((++c))

done

echo ""
