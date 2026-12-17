#!/usr/bin/env python3
"""Gera o logo do fastfetch: a porta do logo do Doors desenhada com caracteres, como os
logos dos outros Linux (pedido do Fernando, 17/12/2026).

Uso: python3 branding/gerar-logo-fastfetch.py
Saída: config/includes/usr/share/doors/fastfetch/doors.txt

$1 a $4 são as cores, definidas no config.jsonc (logo > color):
$1 batente e soleira (marrom), $2 porta de tábuas (azul), $3 maçaneta e olho mágico
(dourado), $4 dobradiças (cinza).
"""
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
TABUAS = [3, 7, 12, 16]          # posições das divisões das tábuas na porta (20 colunas)


def porta(largura, tabuas):
    d = [' '] * largura
    for p in tabuas:
        d[p] = '|'
    return d


linhas = []
linha = lambda *partes: linhas.append(''.join(partes))

# arco
linha(' ' * 9, '$1.:##########:.')
linha(' ' * 7, '$1.:###', '$2/|    |\\', '$1###:.')
d = porta(16, [1, 5, 10, 14]); d[0] = '/'; d[15] = '\\'; s = ''.join(d)
linha(' ' * 5, '$1:##', '$2' + s[:7] + '$3*$2' + s[8:], '$1##:')


def reta(tipo=None):
    s = ''.join(porta(20, TABUAS)); batente = '$1##'
    if tipo == 'dobradica':
        s = s[:14] + '$4======'; batente = '$4o$1#'
    elif tipo == 'macaneta':
        s = ' $3(@)$2' + s[4:]
    linha(' ' * 4, '$1##', '$2' + s, batente)


for tipo in [None, 'dobradica', None, None, 'macaneta', None, None, None, 'dobradica', None]:
    reta(tipo)
# soleira
linha('  ', '$1.==##', '$2' + ''.join(porta(20, TABUAS)).replace(' ', '_'), '$1##==.')
linha('  ', "$1'" + '=' * 28 + "'")

saida = RAIZ / 'config/includes/usr/share/doors/fastfetch/doors.txt'
saida.write_text('\n'.join(linhas) + '\n', encoding='utf-8')
print(saida)
