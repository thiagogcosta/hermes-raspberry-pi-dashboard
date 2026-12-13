# hermes-raspberry-pi-dashboard

App para macOS que abre, com um clique, o dashboard do [Hermes Agent](https://github.com/NousResearch/hermes-agent)
rodando num Raspberry Pi (via Docker, como no projeto `hermes-raspberry-pi`).

<p align="center"><img src="assets/icon.png" width="128" height="128" alt="Ícone do Hermes Dashboard"></p>

**Versão atual:** 1.0.1

## Como funciona

O dashboard do Hermes só escuta no loopback do Pi (`127.0.0.1:9119`) e pede um link de login de uso único.
Ao abrir o app, ele:

1. Abre um túnel SSH `Mac 127.0.0.1:9119 → Pi 127.0.0.1:9119` (se ainda não estiver aberto).
2. Roda no Pi, via SSH: `docker exec -it hermes hermes dashboard --skip-build`.
3. Ignora o 1º link da saída (`?profile=default`) e pega o 2º (`/webapp/launch#ticket=...`).
4. Confere se o túnel está de pé e abre esse link no navegador na hora (o ticket vale 30 segundos).

O Hermes leva uns 40 segundos para responder no Pi; o app mostra um aviso enquanto isso.

## Instalação (Homebrew)

O repositório é privado: o `brew tap` clona com as suas credenciais do GitHub (as mesmas do `git clone`), e a
instalação usa essa cópia local do tap, então o `brew install` não precisa de credenciais.

```bash
brew tap thiagogcosta/hermes-dashboard https://github.com/thiagogcosta/hermes-raspberry-pi-dashboard.git
brew trust thiagogcosta/hermes-dashboard
brew install --cask hermes-dashboard
```

O `brew trust` autoriza o Homebrew a carregar casks deste tap, que não é oficial.

Atualizar:

```bash
brew update && brew upgrade --cask hermes-dashboard
```

Desinstalar (com `--zap` também apaga a configuração salva):

```bash
brew uninstall --cask --zap hermes-dashboard
```

## Configuração

Na primeira vez, o app pergunta:

- **Usuário SSH** do Pi
- **IP ou hostname** do Pi
- **Porta** do dashboard (padrão `9119`)

As respostas ficam em `~/.config/hermes-dashboard.conf`. Para trocar depois, **segure Option ao abrir o app**
(ou use o botão "Trocar Pi" quando a conexão falhar).

O acesso SSH precisa ser por chave. Se ainda não for, o app oferece o botão **Configurar acesso**, que abre o
Terminal, cria uma chave (`~/.ssh/id_ed25519`) se não existir e roda `ssh-copy-id` — você digita a senha do Pi uma vez.

Se aparecer `No route to host` com o Pi ligado, o macOS está bloqueando o acesso do app à rede local: em
**Ajustes do Sistema → Privacidade e Segurança → Rede Local**, ative **Hermes Dashboard** (o app oferece um botão
que abre essa tela). Reinstalar ou atualizar o app pode pedir essa permissão de novo.

Registro da última execução (ticket ocultado): `~/Library/Logs/hermes-dashboard.log`.

## Desenvolvimento

```
src/launcher.applescript   app (diálogos, túnel SSH, abre o navegador)
src/get-link.sh            roda o comando no Pi e extrai o 2º link
assets/                    ícone (.icns, .png) e o script Swift que o desenha
scripts/build.sh           gera "Hermes Dashboard.app" em ./build
Casks/hermes-dashboard.rb  cask do Homebrew (constrói o app a partir da tag v<VERSION>)
VERSION                    versão atual (atualizada pelo make bump_*)
Makefile                   atalhos de build, instalação e versão
```

Comandos (`make help` lista todos):

```
make build        gera build/Hermes Dashboard.app
make install      gera e copia o app para /Applications
make uninstall    remove o app de /Applications
make open         abre o app instalado
make logs         mostra o registro da última execução
make icon         regera assets/icon.png e assets/Hermes.icns
make bump_patch   ex.: 1.0.0 -> 1.0.1 (commit + tag)
make bump_minor   ex.: 1.0.0 -> 1.1.0
make bump_major   ex.: 1.0.0 -> 2.0.0
```

### Lançar uma versão

`make bump_patch` (ou `bump_minor`/`bump_major`) atualiza `VERSION`, o `version` do cask e a versão no README,
faz o commit e cria a tag `v<versão>`. Depois é só enviar:

```bash
git push origin main --tags
```

---

## Contribuidores <sup>2</sup>

<p>
  <a href="https://github.com/thiagogcosta"><img src="docs/contributors/thiagogcosta.svg" width="32" height="32" alt="@thiagogcosta" align="middle"></a>
  <a href="https://github.com/thiagogcosta"><b>thiagogcosta</b></a> Thiago Costa
</p>

<p>
  <a href="https://github.com/claude"><img src="docs/contributors/claude.svg" width="32" height="32" alt="@claude" align="middle"></a>
  <a href="https://github.com/claude"><b>claude</b></a> Claude
</p>
