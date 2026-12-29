# illyafetch — fastfetch da Illya

Greeting do fish com um sprite aleatório da Illya (Fate/stay night) em pixel art, uma fala dela
combinando com a expressão do sprite, e só as informações que importam.

```
 [sprite]   icaro@aris
            まだ起きてるの、お兄ちゃん？  01:28 · 11月23日(月)

            「士郎が弱っちいくせに飛び出してくるからじゃない」
                foi você que se jogou na frente, fraco do jeito
                que é.

            󰅐 アップタイム  2時間46分
            󱦟 インストール  114日
            󰚰 アップデート  今日
            󰏗 待ち          1件
            󰋊 ストレージ    733 GiB / 928 GiB · 残り 195 GiB
                            ■■■■■■■■■■■■■■■■■····· 79%
```

## Arquivos

| Arquivo | Vai para | O que é |
|---|---|---|
| `fastfetch/config.jsonc` | `~/.config/fastfetch/` | layout, cores e módulos |
| `fastfetch/illya-quotes.txt` | `~/.config/fastfetch/` | 44 falas: `humor\|japonês\|tradução` |
| `fastfetch/illya-moods.txt` | `~/.config/fastfetch/` | humor de cada sprite (`fofa` / `sinistra` / `melancolica`) |
| `fastfetch/illya-updates.sh` | `~/.config/fastfetch/` | conta updates pendentes (repo + AUR) em segundo plano |
| `fastfetch/illya-pixel.py` | `~/.config/fastfetch/` | converte um sprite em pixel art |
| `fish/functions/illyafetch.fish` | `~/.config/fish/functions/` | sorteia sprite/frase, desenha a imagem e chama o fastfetch |
| `fastfetch/ideias/` | — | protótipos de ideias não implementadas (ver abaixo) |

O `fish_greeting` fica no `~/.config/fish/config.fish` (que não é versionado aqui),
porque o `cachyos-config.fish` define o próprio greeting e é carregado ali.
O `install.sh` adiciona isto se não existir:

```fish
function fish_greeting
    illyafetch
end
```

## Dependências

- `fastfetch`, `kitty` (a imagem só funciona no kitty), `imagemagick` (`magick`), `python-pillow` (pixel art)
- `pacman-contrib` (`checkupdates`) e `yay` (AUR) pra contagem de updates
- Nerd Font (ícones) e `noto-fonts-cjk` (japonês)
- **Os sprites não estão no repo** (são do jogo, ~23 MB): ficam em
  `~/Docs/Media/Illyasviel von Einzbern/`, e só os `*(中).png` (enquadramento médio, 82 arquivos) são usados.
  O caminho está fixo em `illyafetch.fish`.

## Como funciona

- **Sprites:** na primeira execução, cópias reduzidas vão para `~/.cache/illyafetch/`
  (caixa máx. 300×420 px, `-resize "300x420>"`: só reduz e sempre mantém a proporção).
  Também gera `sizes.tsv` com o tamanho de cada um. Os originais não são tocados.
- **Pixel art:** o `illya-pixel.py` redesenha o sprite com quadradinhos de 4,5 px, todas as cores e até
  26 linhas (20 em janelas com menos de 30). O texto ocupa até 50 colunas, então o sprite encolhe em
  janelas estreitas, com quadradinhos de até 3,5 px pra não perder o rosto. Cada sprite é convertido na
  primeira vez em cada tamanho e fica em `~/.cache/illyafetch/pixel/`. Os sprites `道場` ficam de fora.
  `illyafetch --imagem` mostra o sprite original.
- **Sorteio:** primeiro o sprite (todos com a mesma chance), depois uma frase do **mesmo humor**
  do sprite (`illya-moods.txt`). Assim nenhum sprite fica raro; o efeito colateral é que as
  frases fofas saem um pouco mais (35 sprites fofos × 14 frases, contra 24×16 e 23×14).
  Sprite sem humor cadastrado recebe frase de qualquer humor.
- **Largura:** a função calcula quantas colunas o sprite ocupa (tamanho da célula via
  `kitten icat --print-window-size`) e quanto sobra pro texto. Só sorteia falas em japonês
  que cabem, e quebra a tradução em até 2 linhas.
- **Imagem:** desenhada com *Unicode placeholders* do kitty (a imagem fica "presa" ao texto)
  e passada ao fastfetch como logo `file-raw`. Fora do kitty cai no `--logo` normal.
- **Updates:** `illya-updates.sh` roda em segundo plano no máximo 1×/hora e grava em
  `~/.cache/illyafetch/updates`. Se estiver offline, mantém o último valor.
- **Saudação:** muda com a hora (おはよう 5–12h, こんにちは 12–18h, こんばんは 18–0h,
  まだ起きてるの？ de madrugada), com hora e data em formato japonês ao lado.

### Glossário dos rótulos

アップタイム = uptime · インストール = dias desde a instalação · アップデート = último `pacman -Syu`
(今日 = hoje, N日前 = há N dias) · 待ち = updates esperando (最新 = em dia, 確認中 = verificando)
· ストレージ = disco (残り = restante)

## Histórico de decisões

- **Primeira versão descartada:** comecei com um fetch cheio de info (CPU, GPU, WM...) e logo do
  CachyOS. A ideia era minimalista + anime: só armazenamento, uptime e idade.
- **Imagem em vez de ASCII:** arte ASCII de anime num tamanho de fetch vira borrão; o kitty mostra imagem de verdade.
- **Imagens esticadas:** `width`/`height` fixos no fastfetch deformavam sprites de proporções
  diferentes → troquei por pré-redimensionar no ImageMagick mantendo a proporção (desvio máx. 0,21%).
- **Rótulos em kanji de Fate** (現界時間, 召喚から, 最終強化, 強化待機, 魔力残量) ficaram difíceis
  de ler → trocados por katakana de palavras em inglês. `アップデート待ち` virou só `待ち` por largura.
- **Frases:** começaram como 4 de memória (repetiam muito, e 2 não eram confiáveis). Hoje são 44
  tiradas de sites de fãs (fontes no topo de `illya-quotes.txt`); falas longas viram trechos de 1 linha.
  Uma fala vulgar de Heaven's Feel e falas de Prisma Illya/FGO ficaram de fora.
- **Frase saindo da linha:** o limite fixo de largura tinha sido calculado numa janela mais larga
  que a real → virou cálculo dinâmico + quebra da tradução.
- **Imagem sumia depois do superfile:** o `spf` apaga *todas* as imagens do kitty ao sair
  (não só a do preview dele). Imagens normais somem; com *Unicode placeholders* sobrevivem.
- **Pixel art:** a primeira tentativa foi em texto (octantes, 2×4 pontos por caractere), mas o limite de
  2 cores por caractere borrava o rosto → virou imagem. Entre 3, 4, 4,5 e 5 px, 4,5 foi o meio-termo
  entre parecer pixel art e dar pra ler a expressão.

## Ideias não implementadas

| Ideia | Status | Motivo |
|---|---|---|
| **Ficha de Servant** (`illyafetch --servant`): PC como ficha de status de Fate, com 筋力 força = CPU livre, 耐久 resistência = uptime, 敏捷 agilidade = RAM livre, 魔力 mana = disco livre, 幸運 sorte = updates, 宝具 = GPU (notas E–EX com dados reais) | prototipada, não adotada (por enquanto) | Fiz a prévia e ficou de fora nesta rodada. Protótipo em `ideias/servant.jsonc` + `ideias/servant-stat.sh` (`fastfetch -c ~/.config/fastfetch/ideias/servant.jsonc`, precisa copiar a pasta). Em aberto: comando separado ou sorteado no greeting. |
| **Tema do kitty + prompt pure com as cores da Illya** (roxo do casaco, vermelho dos olhos no cursor e no `❯`, dourado dos botões, azul-gelo, branco do cabelo) | prototipado, não adotado | Ficou de fora nesta rodada. O `dank-theme.conf` atual é gerado pelo DankMaterialShell a partir do wallpaper; aplicar o tema da Illya (incluindo `ideias/kitty-illya-theme.conf` depois dele) faz o kitty parar de seguir o wallpaper. A prévia do prompt está em `ideias/pure-prompt-illya.fish` (cores via `pure_color_*`). |
| Roupa da estação (só sprites de casaco コート de nov a fev) | não escolhida | — |
| Reação ao estado do PC (sprite bravo com disco > 90%, selos de comando com muitos updates atrasados) | não escolhida | — |
| Status da VPN (Proton, interface `proton0`) | não escolhida | — |
| Música tocando agora (`playerctl`) | não escolhida | — |
| Clima (cache, tipo wttr.in) | não escolhida | — |
| Fallback fora do kitty com `chafa` (blocos coloridos no tmux/outros terminais) | não escolhida | Hoje, fora do kitty, a imagem simplesmente não aparece. |
| Rótulos em kanji de Fate | implementada e revertida | Difícil de ler (ver histórico). |

## Limitações conhecidas

- Imagem só no kitty. Dentro de tmux não aparece.
- A tabela de diacríticos dos placeholders cobre 30 linhas; se o sprite ocupar mais
  (fonte muito pequena), cai no modo de imagem antigo (que o superfile apaga).
- As falas vêm de sites de fãs, não do roteiro oficial: pode haver pequenas diferenças de grafia.
  Traduções para o português são livres.
- A classificação de humor dos sprites foi feita a olho; mude a palavra na linha do sprite em
  `illya-moods.txt` pra corrigir.
