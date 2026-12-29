# dotfiles

CachyOS. Setup atual: **niri + DMS** (pacote `dux-shell`, antigo DankMaterialShell), kitty, fish (prompt pure).

| Pasta | O que é | Status |
|---|---|---|
| `pacotes/` | programas para instalar num sistema novo: `repo.txt` (CachyOS/Arch) e `aur.txt` | atual |
| `niri/` | `config.kdl`, `scripts/` e `dms/*.kdl` (estes gerenciados pelo DMS: atalhos, monitores, cores) | atual |
| `dms/` | `settings.json` do DMS, os plugins usados, com a versão exata (`plugins.lock.json`), e os do tema da Kei (`plugins/`) | atual |
| `autostart/`, `systemd/` | ZapZap e Proton VPN abrindo com a sessão (o Proton espera a bandeja do DMS) | atual |
| `kitty/` | `kitty.conf`, cores/abas geradas pelo DMS (`dank-*.conf`) | atual |
| `fish/` | functions, completions e abreviações (`conf.d/abbrs.fish`). Atalhos: `aliasHere`/`aliasRm`/`aliasMv`/`aliasClean`, `abbrAdd`/`abbrRm` | atual |
| `fastfetch/` | illyafetch: greeting com sprite + fala da Illya ([README](fastfetch/README.md)) | atual |
| `kei/` | tema da Kei (Blue Archive) no desktop inteiro: o que é cada parte ([README](kei/README.md)) | atual |
| `hypr/` | Hyprland (configs + scripts) | legado |
| `waybar/` | barra do Hyprland | legado |

## Instalação

```sh
./install.sh pacotes   # programas de pacotes/ (sistema novo)
./install.sh niri   # setup atual
./install.sh hypr   # setup antigo (Hyprland + waybar)
```

Cria symlinks de `~/.config/...` para o repo (o que já existir vira `*.bak.<timestamp>`).

### Depois de instalar

1. **Tela de login** (`dux-greeter-bin`). Sem ela o sistema cai no login em texto:

   ```sh
   dms-greeter enable
   dms-greeter sync            # rodar de novo depois de mudar o visual do DMS
   sudo systemctl enable greetd
   ```

2. **Chaveiro abrindo no login**, para os apps não pedirem senha. Em `/etc/pam.d/greetd`:

   ```
   auth       optional     pam_gnome_keyring.so
   session    optional     pam_gnome_keyring.so auto_start
   ```

   e em `/etc/pam.d/passwd`: `password optional pam_gnome_keyring.so`. O chaveiro é criado no
   primeiro login pela tela nova. Não usar senha em branco nele nem login automático.
3. **Monitores**: os nomes das saídas (`DP-3`, `HDMI-A-2`…) mudam entre instalações. Conferir com
   `niri msg outputs` e ajustar `niri/dms/outputs.kdl`.
4. **Serviços**: `systemctl --user enable --now syncthing ssh-agent.socket` e
   `sudo systemctl enable --now docker.socket`.

## O que muda em relação ao padrão do niri

| Atalho | Faz |
|---|---|
| `Mod+Return`, `Mod+T` | kitty na pasta do terminal em foco |
| `Mod+B` / `Mod+E` | LibreWolf / cosmic-files |
| `Mod+Space`, `Mod+A` | menu de apps do DMS |
| `Mod+V` / `Mod+X` / `Mod+L` / `Mod+M` | clipboard / energia / bloquear / gerenciador de tarefas |
| `Mod+↑↓` | troca de workspace |
| `Mod+Shift+setas`, `Mod+Shift+1..9` | move a coluna |
| `Mod+Ctrl+setas` (←/→) | foca outro monitor |
| `Mod+Shift+T` | janela flutuante |
| `Mod+P` | print de área |
| `Mod+Tab` | visão geral |

Janelas: foco segue o mouse, coluna única centralizada, LibreWolf com 70% da largura, animações
mais rápidas, sem barra de título e sem canto ativo. Espaçamento e cantos vêm das configurações do DMS.

## Não versionado

- `~/.config/fish/config.fish` (só a parte do `fish_greeting` é adicionada pelo `install.sh`)
- Atalhos pessoais do fish (repos privados, ssh, caminhos de pastas, credenciais): ficam só na máquina. Regras em [CLAUDE.md](CLAUDE.md)
- Sprites da Illya (`~/Docs/Media/Illyasviel von Einzbern/`)
- Imagens, animações e vozes da Kei (`~/.local/share/kei/` e `assets/` dos plugins)
- Do DMS: login automático, wallpapers e opções dos plugins (`plugin_settings.json`), que dependem da máquina
- Scripts em `~/.local/bin`, menos os de `kei/bin/`
