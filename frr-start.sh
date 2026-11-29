#!/usr/bin/env bash

# para o script se de erro de pipe, var...
set -euo pipefail

# f000 -> node0 -> mgmt
# f00X -> rX subnet peer rX+1 (r1<->r2...)
#
subnet_templ="fd00:f0da:5e:f00X::/64"
subnet_templ_mgmt="fd00:f0da:5e:f000::/64"
volume_basepath="./volumes"
mgmt_name="node0"
length=5

./network.sh "${subnet_templ}" ${length} "node"

c=1
while [ $c -lt $length ]; do
  rX="r$c"

  ip_mgmt="${subnet_templ_mgmt%/64}$c"
  subnet_nodeX="${subnet_templ/X/$c}"
  ip_nodeX="${subnet_nodeX%/64}1"
  
  vol_dir="${volume_basepath}/${rX}/"
  mkdir -p $vol_dir 

  cmd_run_args=(
    run -d -ti --name "${rX}" -h "${rX}"
    --network "${mgmt_name}" --ip6 "${ip_mgmt}"
    -v "${vol_dir}:/etc/frr:z" "frr:centos10"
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
