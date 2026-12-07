"""Gera os sons curtos do app (sintetizados aqui, sem amostra de terceiros).

Uso: python3 -I tool/gerar_sons.py   (grava em assets/sons/)
"""
import math
import os
import struct
import wave

TAXA = 44100
RAMPA = 0.005  # s de entrada e de saída, para não estalar
DESTINO = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'assets', 'sons')


def notas(*pares):
    """pares = (frequência em Hz, duração em s). Devolve as amostras em sequência."""
    amostras = []
    for freq, dur in pares:
        n = int(TAXA * dur)
        r = int(TAXA * RAMPA)
        for i in range(n):
            env = min(1.0, i / r, (n - 1 - i) / r)
            amostras.append(0.5 * env * math.sin(2 * math.pi * freq * i / TAXA))
    return amostras


def gravar(nome, amostras):
    with wave.open(os.path.join(DESTINO, nome), 'wb') as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(TAXA)
        w.writeframes(b''.join(struct.pack('<h', int(a * 32767)) for a in amostras))


if __name__ == '__main__':
    os.makedirs(DESTINO, exist_ok=True)
    gravar('inicio.wav', notas((523, 0.12), (784, 0.12)))
    gravar('palpite.wav', notas((660, 0.05)))
    gravar('fim_intervalo.wav', notas((784, 0.18), (988, 0.18), (1175, 0.18)))
