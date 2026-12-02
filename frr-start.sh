#!/usr/bin/env bash

# para o script se de erro de pipe, var...
set -euo pipefail

USAGE_MSG="Usage\n\t$0 [containers num]"

function usage(){
	echo -e "$USAGE_MSG"
	exit 2
}

# f000 -> node0 -> mgmt
# f00X -> rX subnet peer rX+1 (r1<->r2<->rN<->r1)
#
subnet_templ="fd00:f0da:5e:f00X::/64"
subnet_templ_mgmt="fd00:f0da:5e:f000::/64"
volume_basepath="./volumes"
mgmt_name="node0"

length=5

if [ $# -gt 1 ]; then
	usage
elif [ $# -eq 1 ]; then
	length=$1
fi

./network.sh "${subnet_templ}" ${length} "node"

c=1
while [ $c -lt $length ]; do
  rX="r$c"

  ip_mgmt="${subnet_templ_mgmt%/64}$c"
  subnet_nodeX="${subnet_templ/X/$c}"
  ip_nodeX="${subnet_nodeX%/64}1"
  

  cmd_run_args=(
    run -d -ti --name "${rX}" --hostname "${rX}"
    --cap-add=cap_net_admin,cap_net_raw,cap_sys_admin
    --network "${mgmt_name}" --ip6 "${ip_mgmt}"
    "xuleh"
  )
  echo "podman ${cmd_run_args[@]}"
  podman "${cmd_run_args[@]}"

  cmd_net_args=( network connect "node${c}" "${rX}" --ip6 "${ip_nodeX}" )
  podman "${cmd_net_args[@]}"
  echo -e "podman ${cmd_net_args[@]}\n"
  ((++c))
done

echo ""

c=1
while [ $c -lt $length ]; do
  nr=$((c+1))
  
  [ $nr -eq $length ] && nr=1

  node="node$c"
  subnet_nodeX="${subnet_templ/X/$c}"
  ip_nodeX="${subnet_nodeX%/64}2"

  cmd_args=( network connect "${node}" "r$nr" --ip6 "$ip_nodeX" )
  echo "podman ${cmd_args[@]}"
  podman "${cmd_args[@]}"

  ((++c))
done

echo ""
