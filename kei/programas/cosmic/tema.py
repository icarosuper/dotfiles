#!/usr/bin/env python3
# Escreve o tema da Kei para os apps do COSMIC. Uso: tema.py [pasta de config do cosmic]
import sys,os
root=sys.argv[1] if len(sys.argv)>1 else os.path.expanduser('~/.config/cosmic')
def c(h,a=1.0):
    r,g,b=[int(h[i:i+2],16)/255 for i in(0,2,4)];return f"(red: {r:.6f}, green: {g:.6f}, blue: {b:.6f}, alpha: {a})"
def comp(base,hover,press,on,sel=None,seltext='ff7ab8',div='4a2a3c',border='ff7ab8'):
    return "("+", ".join(f"{k}: {v}" for k,v in dict(base=c(base),hover=c(hover),pressed=c(press),selected=c(sel or hover),selected_text=c(seltext),focus=c('ff7ab8'),divider=c(div),on=c(on),disabled=c(base,.5),on_disabled=c(on,.5),border=c(border),disabled_border=c(border,.5)).items())+")"
def cont(base,cb,ch,cp):
    return f"(base: {c(base)}, component: {comp(cb,ch,cp,'f4e6ec','5a2a45')}, divider: {c('4a2a3c')}, on: {c('f4e6ec')}, small_widget: {c('4a2a3c')})"
pink=comp('ff7ab8','ff95c7','d95f99','170c13',seltext='170c13'); gold=comp('f2c46d','f7d48f','cfa352','170c13'); red=comp('ff5c6c','ff7c89','d94a59','170c13'); green=comp('8fe3a8','a8ecbc','72bf89','170c13')
btn=comp('3a2030','4d2b40','5a2a45','f4e6ec','5a2a45')
K=dict(name='"Kei"',icon_theme='"Kei-Folders"',is_dark='true',accent=pink,accent_button=pink,success=green,success_button=green,warning=gold,warning_button=gold,destructive=red,destructive_button=red,
 background=cont('170c13','261520','3a2030','4a2a3c'),primary=cont('1f1119','2e1926','3f2334','4d2b40'),secondary=cont('261520','3a2030','4a2a3c','5a2a45'),
 button=btn,accent_text=f"Some({c('ff7ab8')})")
d=f"{root}/com.system76.CosmicTheme.Dark/v2";os.makedirs(d,exist_ok=True)
for k,x in K.items():open(f"{d}/{k}",'w').write(x)
d=f"{root}/com.system76.CosmicTheme.Mode/v1";os.makedirs(d,exist_ok=True);open(d+'/is_dark','w').write('true')
