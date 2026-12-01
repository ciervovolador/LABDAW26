# Proxecto integrado CS DAW
## Laboratorio CTF con Docker

Laboratorio práctico que simula a infraestrutura tecnolóxica dunha pequena empresa mediante contedores Docker. Inclúe servizos web, base de datos, DNS, correo electrónico, proxy e monitorización, así como dous postos de traballo para realizar prácticas de seguridade.


![Arquitectura do laboratorio](network.png)


## 1. Obxectivo

O obxectivo é dispoñer dun escenario controlado no que practicar a administración de sistemas, a análise de redes e a identificación e explotación de vulnerabilidades.

O laboratorio inclúe dous postos de traballo:

- **Attacker:** equipo destinado ás tarefas de recoñecemento, análise e prácticas de seguridade.
- **User:** equipo que simula un posto corporativo, cun escritorio gráfico e un cliente de correo preconfigurado.

A infraestrutura desprégase con Docker Compose e está pensada para executarse nun equipo anfitrión.

> **Aviso de seguridade:** este laboratorio é exclusivamente educativo. Non expoñas os servizos a Internet nin utilices os contedores para actividades fóra do entorno de prácticas. Os portos publicados por Docker poden quedar accesibles desde outras máquinas da rede, segundo a configuración do equipo anfitrión e do firewall.

## 2. Requisitos

- Docker Engine 24 ou superior.
- Docker Compose V2.
- Recoméndanse entre 6 e 8 GB de memoria RAM libres.
- Espazo suficiente en disco para as imaxes, os contedores e os datos persistentes.
- Dispoñibilidade dos portos do equipo anfitrión indicados na sección de accesos.

## 3. Despregamento

Clona o repositorio:

```bash
git clone https://github.com/ciervovolador/LABDAW26.git
cd LABDAW26
```

Constrúe as imaxes e inicia os servizos:

```bash
docker compose up -d --build
```

Comproba o estado dos contedores:

```bash
docker compose ps
```

Consulta os rexistros:

```bash
docker compose logs -f
```

Para deter o laboratorio:

```bash
docker compose down
```

## 4. Arquitectura de rede

O laboratorio utiliza tres redes Docker independentes:

| Rede | Subrede | Uso |
|---|---|---|
| `red_privada` | `172.20.0.0/24` | Comunicación entre os servizos internos |
| `red_publica` | `203.0.113.0/24` | Rede pública simulada |
| `red_ataque` | `10.20.30.0/24` | Rede destinada ao escenario de ataque |

### Enderezos IP

| Servizo | Enderezo IP |
|---|---|
| DNS Server | `172.20.0.10` |
| Apache Server | `172.20.0.11` |
| MySQL Server | `172.20.0.12` |
| Mail Server | `172.20.0.13` |
| Proxy Server | `172.20.0.14` |
| Grafana Server | `172.20.0.15` |
| User | `172.20.0.5` |
| Router, rede privada | `172.20.0.254` |
| Router, rede pública simulada | `203.0.113.20` |
| Attacker, rede pública simulada | `203.0.113.30` |
| Attacker, rede de ataque | `10.20.30.5` |

O contedor `router` conecta a rede privada coa rede pública simulada e ten habilitado o reenvío IPv4. O contedor `attacker` está conectado á rede pública simulada e á rede de ataque.

### Resolución DNS

O servidor DNS interno utiliza os seguintes nomes no escenario:

- `www.inseguracorp.com`: aplicación web corporativa.
- `correo.gal`: dominio de correo electrónico.
- `mail.correo.gal`: servidor de correo.

A resolución destes nomes está pensada para o entorno de redes do laboratorio.

## 5. Servizos e accesos

Os seguintes son os portos publicados no equipo anfitrión segundo a configuración actual de `docker-compose.yml`.

| Servizo | Acceso desde o equipo anfitrión |
|---|---|
| Apache, HTTP | `http://localhost:8080` |
| Apache, HTTPS | `https://localhost:8443` |
| MySQL | `localhost:3306` |
| Proxy | `localhost:3128` |
| Grafana | `http://localhost:3000` |
| Escritorio User, noVNC | `http://localhost:6080` |
| Escritorio Attacker, noVNC | `http://localhost:6081` |

### Acceso SSH aos contedores

| Contedor | Porto SSH no equipo anfitrión |
|---|---:|
| `apache_server` | `2222` |
| `mysql_server` | `2223` |
| `dns_server` | `2224` |
| `router` | `2225` |
| `proxy_server` | `2226` |
| `attacker` | `2227` |

O servidor de correo non ten portos publicados directamente no equipo anfitrión. O DNS tampouco publica o porto 53 no anfitrión: a súa utilización está prevista dentro das redes Docker.

## 6. Uso dos postos de traballo

### Attacker

Accede ao escritorio gráfico desde:

```text
http://localhost:6081
```

Este posto está conectado á rede pública simulada e á rede de ataque. Pódese utilizar para realizar tarefas de recoñecemento, análise de servizos e prácticas controladas sobre a infraestrutura.

### User

Accede ao escritorio gráfico desde:

```text
http://localhost:6080
```

O posto User simula un equipo corporativo e inclúe un cliente de correo preconfigurado para traballar co servidor de correo do laboratorio.

## 7. Administración

Consultar o estado dos servizos:

```bash
docker compose ps
```

Consultar os rexistros dun servizo concreto:

```bash
docker compose logs -f apache_server
docker compose logs -f mysql_server
docker compose logs -f dns_server
docker compose logs -f mail_server
```

Abrir unha shell nun contedor:

```bash
docker compose exec attacker bash
docker compose exec user bash
```

Reiniciar un servizo:

```bash
docker compose restart apache_server
```

Deter e eliminar os contedores e as redes creadas por Compose:

```bash
docker compose down
```

**Persistencia dos datos:** o servidor de correo utiliza directorios do equipo anfitrión montados nos contedores. Eliminar os contedores non elimina automaticamente eses ficheiros. O comando `docker compose down -v` tampouco elimina os datos dos directorios montados mediante bind mounts. Antes de borrar datos, comproba que directorios estás a utilizar.

## 8. Estrutura do proxecto

O repositorio contén os ficheiros de configuración, construción e datos necesarios para os servizos do laboratorio. Entre os directorios principais están:

- `apache_server/`
- `attacker/`
- `dns_server/`
- `grafana_server/`
- `mail_server/`
- `mysql_server/`
- `proxy_server/`
- `router/`
- `user/`
- `maildata/`

O ficheiro `docker-compose.yml` define os servizos, as redes, os enderezos IP, os portos publicados e os volumes.

## 9. Autoría

**Proxecto integrado CS DAW**

Autor: Diego José García Rodríguez

Repositorio: [ciervovolador/LABDAW26](https://github.com/ciervovolador/LABDAW26)
