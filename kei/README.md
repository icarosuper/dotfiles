# Tema da Kei

Tema do desktop inteiro baseado na Kei (Blue Archive): cores, barra do DMS, notificações, volume,
menu de energia, cursor, animações de janela, terminal e desligamento. Sempre escuro.

**As imagens, animações e vozes não estão no repo** (são do jogo, da Nexon). Sem elas os plugins
carregam, mas ficam sem os desenhos.

| Onde | O que é |
|---|---|
| `dms/plugins/keiChibi` | a Kei na barra, com humor: normal, instalando, CPU alta, comando falhou, música, comemorando, cochilando |
| `dms/plugins/keiWorkspaces` | workspaces como células de carga, com animação ao trocar |
| `dms/plugins/keiStatus`, `keiClock` | CPU/RAM e relógio |
| `dms/plugins/keiNotifications` | notificações com o rosto dela e central |
| `dms/plugins/keiOsd` | volume e brilho dentro do canhão |
| `dms/plugins/keiLauncher`, `keiPowerMenu` | menu de apps e de energia (teclas P, S, L, R, X e D) |
| `niri/kei-animations.kdl`, `niri/kei-cursor.kdl` | janelas abrindo/fechando e cursor |
| `fish/functions/keifetch.fish`, `fastfetch/kei*` | greeting do terminal (usa o `illya-pixel.py`) |
| `fish/conf.d/kei.fish` | reclama quando um comando falha. Controle: `kei on\|off\|mute\|unmute` |
| `kei/kei-theme.json`, `kei/btop/` | cores do DMS e do btop |
| `kei/bin/` | `kei-notify` (notificação com expressão), `kei-poweroff` (animação e desliga; `--test` só mostra) e `cosmic-files` (ver abaixo) |
| `kei/programas/` | cores do micro, superfile, lazygit, bat, cava, mpv, YouTube Music e COSMIC Files |

## Animações

Cada humor é uma folha PNG em `dms/plugins/keiChibi/assets/`, com quadros de 192 px de altura.
O tamanho de cada folha está em `sheet`, no `Main.qml`: `[quadros, largura, colunas, linhas]`.
Os quadros vêm do [ba-motion-swap](https://kotonbu.github.io/ba-motion-swap/), com a pose do fim
misturada com a do início para o loop não cortar.

O humor pode ser forçado escrevendo `idle`, `walk`, `panic`, `party`, `dance`, `sleep` ou `hang` em
`~/.cache/keifetch/state`.

## Programas

O `install.sh` põe os arquivos no lugar. Falta escolher o tema à mão em três:

- **micro:** `"colorscheme": "kei"` em `~/.config/micro/settings.json`
- **superfile:** `theme = "kei"` em `~/.config/superfile/config.toml`
- **YouTube Music** (`pear-desktop`): importar `~/.local/share/kei/ytmusic/kei.css` no menu de temas, em Opções

Atalhos: no mpv, `↑`/`↓` mudam o volume (`Shift` com elas pula 1 minuto) e ele fecha no fim do vídeo; no qimgv,
`Q` fecha.

No mpv mudam só os controles e as mensagens. As legendas ficam no padrão, para continuarem fáceis de ler.

**COSMIC Files:** `programas/cosmic/tema.py` escreve as cores e `icones.sh` monta as pastas rosa a partir
do pacote `papirus-icon-theme` (GPL-3.0), sem instalar o pacote. A barra lateral sempre abre aberta e não há
opção para isso, então `build.sh` compila a versão instalada com uma linha a mais, que a deixa fechada.
O `cosmic-files` de `kei/bin/` usa essa versão e, se ela não existir ou faltar biblioteca, abre a do sistema.
Rodar o `build.sh` de novo quando o pacote atualizar.
