#!/usr/bin/env bash

USAGE_MSG="Usage:
	$0 counter username ansible-ssh-pub
"

if [ $# -ne 3 ]; then
	echo "$USAGE_MSG"
	exit 2
fi

length=$1
user=$2
pub_key=$3

c=1
while [ $c -le $length ]; do
  args_echo="mkdir -p /home/$user/.ssh && echo $pub_key > /home/${user}/.ssh/authorized_keys"
  args_set_ssh_pub=(exec -ti "r$c" bash -c "${args_echo}" )
  podman "${args_set_ssh_pub[@]}"

  args_sshd="systemctl enable --now sshd"
  args_enable_sshd=( exec -ti "r$c" bash -c "${args_sshd}" )
  podman "${args_enable_sshd[@]}"
  
  ((++c))
done
