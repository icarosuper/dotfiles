#!/usr/bin/env python3
"""Converte um sprite em pixel art, no tamanho exato das células do terminal.

Uso: illya-pixel.py IMAGEM LINHAS COLUNAS LARGURA_CELULA ALTURA_CELULA SAIDA.png
LINHAS e COLUNAS são o tamanho máximo. Também grava SAIDA.png.txt com "colunas linhas" usadas.
"""
import os
import sys

from PIL import Image, ImageFilter

PIXEL = 4.5  # lado de cada quadradinho, em pixels da tela
PIXEL_MIN = 3.5  # sprites que encolhem usam quadradinhos menores, pra não perder o rosto
LINHAS_CHEIO = 26  # altura em que o quadradinho tem o tamanho PIXEL
ALFA_MIN = 110

origem, saida = sys.argv[1], sys.argv[6]
max_linhas, max_cols, cel_l, cel_a = map(int, sys.argv[2:6])

im = Image.open(origem).convert("RGBA")
im = im.crop(im.getchannel("A").getbbox())

linhas = max(1, min(max_linhas, int(max_cols * cel_l * im.height / im.width / cel_a)))
altura = linhas * cel_a
pixel = max(PIXEL_MIN, min(PIXEL, PIXEL * linhas / LINHAS_CHEIO))

h = max(1, round(altura / pixel))
w = max(1, round(im.width / im.height * h))
im = im.resize((w, h), Image.LANCZOS).filter(ImageFilter.UnsharpMask(1, 80, 0))
im.putalpha(im.getchannel("A").point(lambda a: 255 * (a > ALFA_MIN)))  # borda sem meio-termo
larg, alt = round(w * pixel), min(altura, round(h * pixel))
im = im.resize((larg, alt), Image.NEAREST)

# tela múltipla da célula, pro kitty não redimensionar
cols = min(max_cols, -(-larg // cel_l))
tela = Image.new("RGBA", (cols * cel_l, altura))
tela.paste(im, ((tela.width - larg) // 2, altura - alt))

os.makedirs(os.path.dirname(saida), exist_ok=True)
tmp = f"{saida}.{os.getpid()}.tmp"
tela.save(tmp, "PNG")
os.replace(tmp, saida)
with open(tmp, "w", encoding="utf-8") as f:  # por último: indica que a imagem está pronta
    f.write(f"{cols} {linhas}\n")
os.replace(tmp, saida + ".txt")
