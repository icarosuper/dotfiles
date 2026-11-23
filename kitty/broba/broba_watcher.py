# Watcher do kitty: faz a Broba quicar no fundo de todas as janelas.
# Carregado pelo kitty.conf com `watcher broba/broba_watcher.py`.
# Os quadros vêm de `background_image broba/quadros/*.png` (ficam na VRAM, a troca é instantânea).
# A animação só roda enquanto alguma janela do kitty está em foco, para não gastar bateria.
import glob, os

from kitty.fast_data_types import add_timer, current_focused_os_window_id

FPS = 12
AQUI = os.path.dirname(os.path.abspath(__file__))
TOTAL = len(glob.glob(os.path.join(AQUI, "quadros", "*.png")))
_estado = {"quadro": 0, "iniciado": False}


def _tique(boss, _timer_id=None):
    if os.environ.get("BROBA_PAUSA") or not TOTAL or not current_focused_os_window_id():
        return
    janelas = tuple(boss.os_window_map)
    if not janelas:
        return
    _estado["quadro"] = (_estado["quadro"] + 1) % TOTAL
    try:
        boss.set_background_image(None, janelas, False, None, b"", global_index=_estado["quadro"])
    except Exception:
        pass


def on_load(boss, data):
    if _estado["iniciado"] or TOTAL < 2:
        return
    _estado["iniciado"] = True
    add_timer(lambda tid: _tique(boss, tid), 1 / FPS, True)
