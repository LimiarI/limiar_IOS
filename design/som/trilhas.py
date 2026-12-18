"""Três trilhas calmas para a respiração, sintetizadas aqui (sem amostras de terceiros).
Cada uma é um laço de 60 s que emenda sem corte (soma circular + reverb circular).
Uso: python3 trilhas.py <pasta de saída>   -> nevoa.wav, piano.wav, chuva.wav
"""
import sys, numpy as np
from scipy import signal
from scipy.io import wavfile

SR = 22050
DUR = 60
N = SR * DUR
rng = np.random.default_rng(7)

def hz(m): return 440.0 * 2 ** ((m - 69) / 12)

def _circ(sos, x):
    n = len(x)
    y = signal.sosfilt(sos, np.tile(x, 3))
    return y[n:2 * n]

def lp(x, fc, order=2):
    sos = signal.butter(order, fc, 'low', fs=SR, output='sos')
    return _circ(sos, x) if len(x) == N else signal.sosfilt(sos, x)

def hp(x, fc, order=2):
    sos = signal.butter(order, fc, 'high', fs=SR, output='sos')
    return _circ(sos, x) if len(x) == N else signal.sosfilt(sos, x)

def circ_add(buf, sig, start):
    i = int(start * SR) % N
    n = len(sig)
    first = min(n, N - i)
    buf[i:i + first] += sig[:first]
    if first < n:
        buf[:n - first] += sig[first:]

def ramp_env(n, a, r):
    e = np.ones(n)
    na, nr = int(a * SR), int(r * SR)
    e[:na] = np.sin(np.linspace(0, np.pi / 2, na)) ** 2
    e[n - nr:] = np.cos(np.linspace(0, np.pi / 2, nr)) ** 2
    return e

def pad_note(m, dur, a=3.5, r=4.0, brilho=0.35):
    n = int((dur + r) * SR)
    t = np.arange(n) / SR
    f = hz(m)
    s = np.zeros(n)
    for cents in (-7, 0, 7):
        ff = f * 2 ** (cents / 1200)
        ph = rng.uniform(0, 2 * np.pi)
        s += np.sin(2 * np.pi * ff * t + ph) + 0.35 * brilho * np.sin(2 * np.pi * 2 * ff * t + ph) + 0.1 * brilho * np.sin(2 * np.pi * 3 * ff * t + ph)
    lfo = 0.85 + 0.15 * np.sin(2 * np.pi * rng.uniform(0.06, 0.14) * t + rng.uniform(0, 6))
    return s * lfo * ramp_env(n, a, r) / 3.0

def piano_note(m, dur=4.0, vel=1.0, brilho=0.25):
    n = int(dur * SR)
    t = np.arange(n) / SR
    f = hz(m)
    wob = 1 + 0.0016 * np.sin(2 * np.pi * 0.45 * t)            # leve oscilação de fita
    ph = 2 * np.pi * np.cumsum(f * wob) / SR
    corpo = np.sin(ph) * np.exp(-t / 1.6)
    harm = brilho * np.sin(2 * ph) * np.exp(-t / 0.7) + 0.5 * brilho * np.sin(3 * ph) * np.exp(-t / 0.35) + 0.06 * np.sin(4 * ph) * np.exp(-t / 0.25)
    ataque = np.minimum(1, t / 0.02)
    return (corpo + harm) * ataque * 0.5 * vel

def sino(m, dur=6.0):
    n = int(dur * SR)
    t = np.arange(n) / SR
    f = hz(m)
    s = np.sin(2 * np.pi * f * t) * np.exp(-t / 2.2) + 0.2 * np.sin(2 * np.pi * 2.76 * f * t) * np.exp(-t / 0.8)
    return s * np.minimum(1, t / 0.03) * 0.3

def reverb(x, tempo=2.8, mistura=0.35):
    n_ir = int(tempo * SR)
    t = np.arange(n_ir) / SR
    ir = rng.standard_normal(n_ir) * np.exp(-t * 6.9 / tempo)
    ir = lp(ir, 2800)
    ir[: int(0.02 * SR)] *= np.linspace(0, 1, int(0.02 * SR))
    ir /= np.sqrt(np.sum(ir ** 2))
    irp = np.zeros(N); irp[:n_ir] = ir
    umido = np.real(np.fft.ifft(np.fft.fft(x) * np.fft.fft(irp)))
    return (1 - mistura) * x + mistura * umido

def vinil(nivel=0.004, estalos=0.7):
    ruido = lp(rng.standard_normal(N), 3000) * nivel
    for _ in range(int(DUR * estalos)):
        i = rng.integers(0, N - 200)
        ruido[i:i + 60] += rng.standard_normal(60) * nivel * rng.uniform(2, 5) * np.hanning(60)
    return lp(ruido, 3500)

def chuva(nivel=0.05):
    r = rng.standard_normal(N)
    r = hp(lp(r, 5200), 900)
    mod = 1 + 0.25 * lp(rng.standard_normal(N), 0.8) * 8
    return r * np.clip(mod, 0.4, 1.6) * nivel

def acordes(buf, prog, passo, notas_por, extra_grave=True):
    for k, notas in enumerate(prog):
        for m in notas:
            circ_add(buf, pad_note(m + 12, passo + 3, brilho=0.55), k * passo - 1.5)
        if extra_grave:
            circ_add(buf, pad_note(notas[0], passo + 3, brilho=0.2) * 0.45, k * passo - 1.5)

def final(x, alvo_db=-30, teto_db=-7, corte=4200):
    x = x - np.mean(x)
    x = lp(x, corte)                      # nada agudo
    x = hp(x, 40)
    rms = np.sqrt(np.mean(x ** 2))
    x *= 10 ** (alvo_db / 20) / rms
    x = np.tanh(x * 1.2) / 1.2
    pico = np.max(np.abs(x))
    if pico > 10 ** (teto_db / 20):
        x *= 10 ** (teto_db / 20) / pico
    return x

def respira(x, prof=0.28):
    """Sobe e desce devagar a cada 10 s, no mesmo ritmo do círculo (6 ciclos em 60 s)."""
    t = np.arange(N) / SR
    return x * (1 - prof + prof * (0.5 - 0.5 * np.cos(2 * np.pi * t / 10)))

def respira(x, prof=0.28):
    """Sobe e desce devagar a cada 10 s, no mesmo ritmo do círculo (6 ciclos em 60 s)."""
    t = np.arange(N) / SR
    return x * (1 - prof + prof * (0.5 - 0.5 * np.cos(2 * np.pi * t / 10)))

# Tom maior, claro e leve: C - F - C - G (cada acorde dura 15 s)
PROG = [[48, 52, 55, 62], [41, 48, 52, 57, 60], [48, 52, 55, 59, 64], [43, 50, 55, 59, 62]]
# Melodias em pentatônica, 10 notas por acorde (uma a cada 1,5 s)
MOT = [[76, 79, 81, 79, 76, 74, 72, 74, 76, 79],
       [77, 81, 84, 81, 77, 76, 72, 76, 77, 81],
       [79, 76, 79, 81, 84, 81, 79, 76, 74, 72],
       [79, 83, 86, 83, 81, 79, 74, 76, 79, 83]]

def melodia(buf, vel=1.0, omitir=0.12, brilho=0.3, passo=1.5, grave=True):
    for k, mot in enumerate(MOT):
        for j, m in enumerate(mot):
            if rng.random() < omitir:
                continue
            circ_add(buf, piano_note(m, 4.5, vel=vel * rng.uniform(0.7, 1.0), brilho=brilho), k * 15 + j * passo + rng.uniform(-0.03, 0.05))
        if grave:
            circ_add(buf, piano_note(PROG[k][0], 7.0, vel * 0.8), k * 15)
            circ_add(buf, piano_note(PROG[k][2] , 6.0, vel * 0.4), k * 15 + 0.75)

def nevoa():
    # Só colchão de acordes em tom maior, que "respira" no ritmo do círculo, com brilho alto e lento.
    b = np.zeros(N)
    acordes(b, PROG, 15, None)
    brilho = np.zeros(N)
    for k, notas in enumerate(PROG):
        for m in notas[1:4]:
            circ_add(brilho, pad_note(m + 24, 18, a=5, r=5, brilho=0.1), k * 15 - 2.5)
    mix = respira(b + 0.45 * brilho)
    return final(reverb(mix, 4.5, 0.6), corte=4000)

def piano():
    # Piano alegre em primeiro plano, tom maior, com pulso leve de coração e vinil.
    b = np.zeros(N)
    melodia(b, vel=1.0, omitir=0.1, brilho=0.35)
    pad = np.zeros(N)
    acordes(pad, PROG, 15, None)
    pad *= 0.12
    pulso = np.zeros(N)
    for seg in range(DUR):
        n = int(0.22 * SR); t = np.arange(n) / SR
        thump = np.sin(2 * np.pi * (95 - 40 * t) * t) * np.exp(-t / 0.07)
        circ_add(pulso, thump * (0.9 if seg % 2 == 0 else 0.5), seg)
    mix = reverb(b, 2.0, 0.3) + pad + 0.2 * pulso + vinil(0.005, 1.2)
    return final(mix, corte=5000)

def chuvinha():
    # Chuva sozinha no centro, com um piano baixinho e espaçado por cima.
    t = np.arange(N) / SR
    rajada = 0.8 + 0.2 * np.sin(2 * np.pi * 0.07 * t) + 0.12 * np.sin(2 * np.pi * 0.19 * t + 1.3)
    fina = hp(lp(rng.standard_normal(N), 5000), 1500) * 0.016
    grossa = hp(lp(rng.standard_normal(N), 2200), 250) * 0.085
    chuva_ = (fina + grossa) * rajada
    pingos = np.zeros(N)
    for _ in range(DUR * 9):
        n = int(0.09 * SR); tt = np.arange(n) / SR
        f = rng.uniform(1800, 3600)
        gota = np.sin(2 * np.pi * f * tt) * np.exp(-tt / 0.012) * rng.uniform(0.15, 0.5)
        circ_add(pingos, gota, rng.uniform(0, DUR))
    trovao = np.zeros(N)
    for ini in (21.0, 47.0):
        n = int(7 * SR); tt = np.arange(n) / SR
        r = lp(rng.standard_normal(n), 140) * np.sin(np.pi * np.minimum(1, tt / 7)) ** 2 * np.exp(-tt / 2.6)
        circ_add(trovao, r * 1.4, ini)
    pia = np.zeros(N)
    melodia(pia, vel=1.0, omitir=0.45, brilho=0.3, passo=3.0, grave=False)
    mix = chuva_ + 0.03 * pingos + trovao * 0.7 + 0.16 * reverb(pia, 2.4, 0.4)
    return final(mix, alvo_db=-30, corte=4600)

if __name__ == '__main__':
    saida = sys.argv[1] if len(sys.argv) > 1 else '.'
    for nome, f in (('nevoa', nevoa), ('piano', piano), ('chuva', chuvinha)):
        x = f()
        wavfile.write(f'{saida}/{nome}.wav', SR, (x * 32767).astype(np.int16))
        print(nome, len(x) / SR, 's', 'rms', round(20 * np.log10(np.sqrt(np.mean(x ** 2))), 1), 'pico', round(20 * np.log10(np.max(np.abs(x))), 1))
