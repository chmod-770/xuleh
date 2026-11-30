# Xuleh
## eu ainda nao sei bem oq eh, mas qualquer coisa vou avisando
aparentemente, eh tipo containerlab, so que bem ruim

primeiro tornamos os scripts executaveis
```sh
$ chmod +x *.sh
```

 e entao buildamos as images
```sh
$ ./chech_images.sh
```

em seguida subimos os containers e networks.
sao um rede de mgmt (fd00:f000::/64) e as seguintes corespondem a rX <-> rY
```sh
$ ./frr-start.sh
```

so entao subimos um container que executara o ansible
obs: so tem uma imagem, e tds os containers tem ansible, porem so um executará de fato
```sh
$ ./ansible-start.sh
```

*setup-frr.sh* setta a chave do host *ansible* na home dos outros containes
e habilita o sshd de cada container. só assim poderemos rodar o ansible tranquilamente
```sh
$ ./setup-frr.sh 4 etho
```
ate aqui,ja temos os containers, porem nao temos mais o frr pre instalado.
copie o arquivo frr-playbook.yaml para o host *ansible*, vrie tambem um file *hosts*
e add os ip's ou hostnames dos outros containers. em seguida de um ping com `ansible all -i hosts -m ping` e se td tiver certo, execute `ansible-playbook -i hosts playbook.yaml`.
esse comando instalara o repo, pacote e tools do frr, tambem habilitara os daemons ospfv3 e bgp, e por ultimo subirá o servico com systemd.

---
ate aq, temos um host ansible, e um bucado de host frr, porem ainda ele nao fazem muita coisa
