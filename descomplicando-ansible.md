# Descomplicando Ansible - by Linuxtips

vou aproveitar o projetin e usar ansible, ja que vou precisar mexer com varios containers.

---
file *hosts* -> inventario.
da pra usar hostname e ip. Grupos sao separados por [headers].
ex.:
```ini 
# sem grupo
192.168.1.2
192.168.1.3

# grupo centos
[centos]
172.16.255.16
172.16.255.42
asdf.foo.br

# grupo debian
[debian]
10.0.0.2
abc.bolinha.com

# grupo db
[db]
db[1:12].example.com
```
---

*comandos ad hoc*
sao comando executados diretos pelo cli, diferente dos playbooks, que sao arquivos em bloco

ex.:
```sh
$ ansible all -i hosts -m ping
```
- -i hosts -> inventory ('hosts' eh o arquivo)
- all -> targets/maquinas alvo
- -m  -> modules
- -u  -> remote user
- -> aparentemente a ordem das flags nao sao um problema


primeiro comandin (na vdd eh o segundo)
```sh
$ ansible r2 -i hosts.ini -u etho -m shell -a "ip -6 -br a"
```

oq esse codigo faz:

- r2 -> alvo
- -i hosts.ini -> arquivo de inventario
- -u -> remote user
- -m shell -> modulo shell
- -a "..." -> argumentos para o modulo
- e a saida foi exatamente essa:

```sh
r2 | CHANGED | rc=0 >>
lo               UNKNOWN        ::1/128 
eth0@if7         UP             fd00:f0da:5e:f000::2/64
eth1@if9         UP             fd00:f0da:5e:f002::1/64
eth2@if16        UP             fd00:f0da:5e:f001::2/64
```
---

breve olhada e playbooks

```yaml
- hosts: r1
  become: yes
  remote_user: etho
  tasks:
    - name: Instalando Httpd
      dnf:
        name: httpd
        state: latest
    - name: Startando Httpd
      systemd_service:
        name: httpd
        enabled: true
        state: started
```

frr vai ficar no pause, vou me aventurar com suse, debian e mais ansible XD
