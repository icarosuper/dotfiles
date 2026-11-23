# dotfiles

CachyOS. Setup atual: **niri + DankMaterialShell**, kitty, fish (prompt pure).

| Pasta | O que é | Status |
|---|---|---|
| `niri/` | `config.kdl` + `dms/*.kdl` (estes gerados/gerenciados pelo DankMaterialShell) | atual |
| `kitty/` | `kitty.conf`, cores/abas geradas pelo DMS (`dank-*.conf`), fundo animado da Broba (`broba/`, desativado no `kitty.conf`) | atual |
| `fish/` | functions, completions e abreviações (`conf.d/abbrs.fish`). Atalhos: `aliasHere`/`aliasRm`/`aliasMv`/`aliasClean`, `abbrAdd`/`abbrRm` | atual |
| `fastfetch/` | illyafetch: greeting com sprite + fala da Illya ([README](fastfetch/README.md)) | atual |
| `hypr/` | Hyprland (configs + scripts) | legado — exceto `hypr/scripts/smart-terminal-niri.sh`, usado pelos binds `Mod+Return`/`Mod+T` do niri |
| `waybar/` | barra do Hyprland | legado |

## Instalação

```sh
./install.sh niri   # setup atual
./install.sh hypr   # setup antigo (Hyprland + waybar)
```

Cria symlinks de `~/.config/...` para o repo (o que já existir vira `*.bak.<timestamp>`).

## Não versionado

- `~/.config/fish/config.fish` (só a parte do `fish_greeting` é adicionada pelo `install.sh`)
- Atalhos pessoais do fish (repos privados, ssh, caminhos de pastas, credenciais): ficam só na máquina. Regras em [CLAUDE.md](CLAUDE.md)
- Sprites da Illya (`~/Docs/Media/Illyasviel von Einzbern/`) e quadros da Broba (`kitty/broba/quadros/`, gerados pelo `gerar_quadros.py`)
- Configs do DankMaterialShell fora do niri/kitty, e scripts em `~/.local/bin` (ex.: `broba`)
