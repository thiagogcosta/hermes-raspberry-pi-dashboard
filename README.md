# hermes-raspberry-pi-dashboard

App para macOS que abre, com um clique, o dashboard do [Hermes Agent](https://github.com/NousResearch/hermes-agent)
rodando num Raspberry Pi (via Docker, como no projeto `hermes-raspberry-pi`).

![ícone](assets/icon.png)

## Como funciona

O dashboard do Hermes só escuta no loopback do Pi (`127.0.0.1:9119`) e pede um link de login de uso único.
Ao abrir o app, ele:

1. Abre um túnel SSH `Mac 127.0.0.1:9119 → Pi 127.0.0.1:9119` (se ainda não estiver aberto).
2. Roda no Pi, via SSH: `docker exec -it hermes hermes dashboard --skip-build`.
3. Ignora o 1º link da saída (`?profile=default`) e pega o 2º (`/webapp/launch#ticket=...`).
4. Confere se o túnel está de pé e abre esse link no navegador na hora (o ticket vale 30 segundos).

O Hermes leva uns 40 segundos para responder no Pi; o app mostra um aviso enquanto isso.

## Instalação (Homebrew)

O repositório é privado, então o `git` precisa ter acesso a ele (as mesmas credenciais que você usa para `git clone`).

```bash
brew tap thiagogcosta/hermes-dashboard https://github.com/thiagogcosta/hermes-raspberry-pi-dashboard.git
brew install --cask hermes-dashboard
```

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

Registro da última execução (ticket ocultado): `~/Library/Logs/hermes-dashboard.log`.

## Desenvolvimento

```
src/launcher.applescript   app (diálogos, túnel SSH, abre o navegador)
src/get-link.sh            roda o comando no Pi e extrai o 2º link
assets/                    ícone (.icns, .png) e o script Swift que o desenha
scripts/build.sh           gera "Hermes Dashboard.app" em ./build
Casks/hermes-dashboard.rb  cask do Homebrew (constrói o app a partir da tag v<VERSION>)
VERSION                    versão atual
```

Build local:

```bash
scripts/build.sh && open build
```

Regerar o ícone: `swift assets/icon.swift assets/icon.png` e depois converta para `.icns` com `iconutil`.

### Lançar uma versão

1. Atualize `VERSION` e o `version` em `Casks/hermes-dashboard.rb` (os dois iguais).
2. Faça o commit, crie a tag e envie:

```bash
git tag v$(cat VERSION) && git push origin main --tags
```
