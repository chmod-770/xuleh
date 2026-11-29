# Xuleh
## eu ainda nao sei bem oq eh, mas qualquer coisa vou avisando
aparentemente, eh tipo containerlab, so que bem ruim

primeiro tornamos os scripts executaveis
```sh
$ chmod +x *.sh
```

 depois criamos as imagens localmente
```sh
$ ./chech_images.sh
```

entao subimos os containers frr
```sh
$ ./frr-start.sh
```

em seguida subimos um container com ansible
```sh
$ ./ansible-start.sh
```

precisamos entrar no cont ansible e criar as chaves ssh.
vamos deixar as chaves sem senha, ate pq nao faria muito sentido XD
```sh
$ podman exec -ti ansible bash
bash # su - ansible
[ansible@ansible ~]$ ssh-keygen
...
[ click 'enter' 3 vezes ]
...
+----[SHA256]-----+
[ansible@ansible ~]$
```

*setup-frr.sh* setta a chave do ansible no home dos users
e habilita o sshd de cada container com frr
```sh
$ ANS_PUB_KEY=$(podman exec -ti ansible bash -c 'cat /home/ansible/.ssh/id_ed25519.pub')
$ # 4 eh o numero q ta no frr-start -> 4 instancias
$ # 'etho' eh o usuario do conatiner frr
$ # '$ANS_PUB_KEY' eh a chave pub do cont ansible
$ ./setup-frr.sh 4 etho "${ANS_PUB_KEY}"
```

Ate aqui, temos um setup basico de edge routers e um ansible n~ao configurado.
proximo passo eh fazer com que o ansible setup (nao sei o verbo pra isso) os frr,
desde os daemons ate o ospf
