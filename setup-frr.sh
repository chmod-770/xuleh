#!/usr/bin/env bash

USAGE_MSG="Usage:
	$0 counter username 
"

if [ $# -ne 2 ]; then
	echo "$USAGE_MSG"
	exit 2
fi
# length é o numero de hosts frr
length=$1

# user padrao dos hosts
user=$2

echo 'buscando a chave publica do ansible:'
# pegando a pubkey do ansible
pub_key=$( podman exec -ti ansible bash -c "cat /home/${user}/.ssh/id_ed25519.pub" )
if [ -z "$pub_key" ]; then
  echo 'nao consegui a chave..';
  exit
fi

# gerando o comando basico
args_echo="mkdir -p /home/$user/.ssh && echo $pub_key >> /home/${user}/.ssh/authorized_keys"

c=1
while [ $c -le $length ]; do

  echo "settando ssh_key no r${c}"
  args_set_ssh_pub=(exec -ti "r$c" bash -c "${args_echo}" )
  podman "${args_set_ssh_pub[@]}"

  echo -e "habilitando sshd no r$c \n"
  args_enable_sshd=( exec -ti "r$c" bash -c 'systemctl enable --now sshd' )
  podman "${args_enable_sshd[@]}"
  
  ((++c))
done
