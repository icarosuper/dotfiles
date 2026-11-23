#!/usr/bin/env python3
"""Gera os quadros da Broba usados como fundo animado do kitty.

Lê as cores do tema (dank-theme.conf) para a Broba combinar com o terminal.
Rode de novo se o tema mudar:  broba --kitty
"""
import math, os, re, sys
from PIL import Image, ImageDraw

AQUI = os.path.dirname(os.path.abspath(__file__))
SAIDA = os.path.join(AQUI, "quadros")
TEMA = os.path.expanduser("~/.config/kitty/dank-theme.conf")

W, H = 480, 270          # resolução baixa → pixel art nítido ao escalar
N = 96                   # quadros por volta (a 12 fps = 8 s)
PULOS = 4                # pulos por volta
INTENSIDADE = 0.30       # quão visível a Broba fica atrás do texto (0..1)


def cores_do_tema():
    cores = {"background": "#141218", "color6": "#D0BCFF", "color4": "#bca5f2", "color13": "#ded0ff", "color3": "#ffda72", "color1": "#ff728f"}
    try:
        for linha in open(TEMA, encoding="utf-8"):
            m = re.match(r"\s*(\w+)\s+(#[0-9a-fA-F]{6})", linha)
            if m and m.group(1) in cores:
                cores[m.group(1)] = m.group(2)
    except OSError:
        pass
    return {k: tuple(int(v[i:i + 2], 16) for i in (1, 3, 5)) for k, v in cores.items()}


def mistura(fg, bg, a):
    return tuple(round(bg[i] + (fg[i] - bg[i]) * a) for i in range(3))


def gerar():
    c = cores_do_tema()
    bg = c["background"]
    corpo = mistura(c["color6"], bg, INTENSIDADE)
    sombra_corpo = mistura(c["color4"], bg, INTENSIDADE * 0.7)
    brilho = mistura(c["color13"], bg, INTENSIDADE * 1.4)
    olho = mistura((255, 255, 255), bg, INTENSIDADE * 1.5)
    pupila = mistura(bg, bg, 0)
    bochecha = mistura(c["color1"], bg, INTENSIDADE * 0.8)
    faisca = [mistura(c[k], bg, INTENSIDADE * 1.2) for k in ("color3", "color6", "color1", "color13")]
    chao_y = H - 22
    sombra_chao = mistura((0, 0, 0), bg, 0.35)

    os.makedirs(SAIDA, exist_ok=True)
    for f in os.listdir(SAIDA):
        if f.endswith(".png"):
            os.remove(os.path.join(SAIDA, f))

    for q in range(N):
        t = q / N
        img = Image.new("RGB", (W, H), bg)
        d = ImageDraw.Draw(img)

        # vai e volta na horizontal (triangular), pulando em parábolas
        tri = 1 - abs(2 * t - 1)
        x = 50 + tri * (W - 100)
        fase = (t * PULOS) % 1.0
        altura = 4 * fase * (1 - fase)                  # 0 no chão, 1 no topo
        y = chao_y - altura * 150
        perto_chao = max(0.0, 1 - min(fase, 1 - fase) * 10)   # 1 bem no contato
        subindo = fase < 0.5
        larg = 46 * (1 + 0.35 * perto_chao - (0.12 * (1 - perto_chao) if altura > 0.3 else 0))
        alt = 40 * (1 - 0.35 * perto_chao + (0.15 * (1 - perto_chao) if altura > 0.3 else 0))
        direcao = 1 if t < 0.5 else -1

        # sombra no chão encolhe com a altura
        sl = 40 * (1 - 0.6 * altura)
        d.ellipse([x - sl / 2, chao_y - 3, x + sl / 2, chao_y + 3], fill=sombra_chao)

        # faíscas saindo de cada aterrissagem (determinístico, fecha o loop)
        for k in range(PULOS):
            idade = ((t * PULOS - k) % PULOS) / PULOS * N / 12  # segundos desde o pouso k
            if idade > 1.1:
                continue
            tk = k / PULOS
            xk = 50 + (1 - abs(2 * tk - 1)) * (W - 100)
            for j in range(10):
                ang = math.pi * (0.1 + 0.8 * ((j * 37 + k * 11) % 10) / 9)
                vel = 60 + (j * 53 % 40)
                px = xk + math.cos(ang) * vel * idade * (1 if j % 2 else -1)
                py = chao_y - math.sin(ang) * vel * idade + 90 * idade * idade
                tam = 2 if idade < 0.6 else 1
                d.rectangle([px, py, px + tam, py + tam], fill=faisca[(j + k) % 4])

        # corpo da Broba
        top, base = y - alt, y
        esq, dir_ = x - larg / 2, x + larg / 2
        d.ellipse([esq, top, dir_, base + 4], fill=sombra_corpo)
        d.ellipse([esq + 1, top, dir_ - 1, base], fill=corpo)
        d.ellipse([esq + larg * 0.18, top + alt * 0.12, esq + larg * 0.38, top + alt * 0.3], fill=brilho)

        # olhos (piscam a cada ~2,6 s) olhando pra direção do movimento
        oy = top + alt * 0.42
        ox = 5 * direcao
        piscando = q % 32 in (0, 1)
        for lado in (-1, 1):
            cx = x + lado * larg * 0.2 + ox * 0.4
            if piscando:
                d.line([cx - 4, oy, cx + 4, oy], fill=pupila, width=2)
            else:
                d.ellipse([cx - 5, oy - 6, cx + 5, oy + 6], fill=olho)
                d.ellipse([cx - 2 + ox * 0.4, oy - 2 - (2 if subindo else -1), cx + 3 + ox * 0.4, oy + 3 - (2 if subindo else -1)], fill=pupila)
            d.ellipse([cx - 9 + lado * 4, oy + 7, cx - 3 + lado * 4, oy + 10], fill=bochecha)

        # boca: "o" no impacto, sorriso no ar
        my = top + alt * 0.72
        if perto_chao > 0.5:
            d.ellipse([x - 3 + ox * 0.4, my - 3, x + 3 + ox * 0.4, my + 3], fill=pupila)
        else:
            d.arc([x - 6 + ox * 0.4, my - 5, x + 6 + ox * 0.4, my + 3], 20, 160, fill=pupila, width=2)

        img.save(os.path.join(SAIDA, f"broba-{q:03d}.png"), optimize=True)
    return N


if __name__ == "__main__":
    n = gerar()
    print(f"{n} quadros em {SAIDA}")
