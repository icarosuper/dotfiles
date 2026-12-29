# Regras do repo de dotfiles

Este repo é **público** (github.com/icarosuper/dotfiles). Tudo que entra aqui fica visível,
e o histórico do git guarda até o que for removido depois.

## Nunca versionar

Ao sincronizar a config da máquina com o repo (ex.: copiar `~/.config/fish/functions`),
**não** traga de volta estes tipos de atalho. Os que já existem estão listados no `.gitignore`.

| Tipo | Por quê | Exemplos (já removidos) |
|---|---|---|
| Atalhos de **repos/trabalho privados** (cd, contas do `gh`, configs do Claude por projeto…) | privacidade: expõem nomes de projetos e contas de trabalho | — (**não citar os nomes**, nem aqui) |
| Atalhos de **ssh** | o ssh precisa ser configurado à parte em cada máquina nova; expõem hosts | `midori`, `yuzu`, `rasp` |
| Coisas do **Switch** | não fazem sentido num repo público | `boot-switch` |
| **Caminhos de pastas** da máquina (`cd …`, apps em caminhos fixos) | só valem nesta máquina; expõem a estrutura de pastas pessoal | `aad`, `jp`, `proj`, `trab`, `vidro`, `snakeBite` |
| **Credenciais** (senhas, tokens, chaves, IPs com usuário:senha) | segurança | `camera` (tinha a senha RTSP da câmera) |

Regras práticas:

- **Repos e trabalhos privados: nunca criar atalho no repo e nunca mencionar o nome** deles em
  nenhum arquivo versionado (inclusive `.gitignore`, READMEs e este arquivo) nem em mensagens de commit.
  Pra ignorar um atalho desses, use `.git/info/exclude` (funciona como `.gitignore`, mas é local
  e não vai pro GitHub); os atuais já estão lá.
- Atalho **novo** das outras categorias: adicionar ao `.gitignore` em vez de commitar.
- Antes de commitar, procurar segredos no diff (`git diff --cached | grep -iE 'pass|token|secret|key|://[^/ ]+:[^@ ]+@'`).
- `fish/conf.d/abbrs.fish` é linkado pelo `install.sh`, então toda abreviação criada com `abbrAdd`
  cai direto no repo. Revisar o diff dele antes de commitar e tirar o que for das categorias acima.
- Não versionar `~/.config/fish/config.fish` (tem coisas da máquina); o `install.sh` só adiciona o `fish_greeting`.
- O `install.sh` linka as functions **arquivo a arquivo** de propósito: os atalhos pessoais acima
  continuam existindo só na máquina. Não trocar por um link da pasta inteira.

## Outros

- `hypr/` e `waybar/` são legado (setup atual: niri + DMS).
- `dms/settings.json` é cópia de `~/.config/dms/settings.json`. Ao sincronizar: `jq 'del(.greeterAutoLogin)'` e conferir se não há localização (clima).
- Programa novo que deva existir num sistema do zero: adicionar em `pacotes/repo.txt` ou `pacotes/aur.txt`.
- Não versionar alias que abra agente de IA sem pedir permissão.
- Sprites da Illya e imagens/vozes da Kei não entram no repo (ver `fastfetch/README.md` e `kei/README.md`).
- O tema da Kei também tem partes só da máquina: a tela de ssh e os scripts que citam servidores ou discos.
