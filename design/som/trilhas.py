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

def piano_note(m, dur=4.0, vel=1.0):
    n = int(dur * SR)
    t = np.arange(n) / SR
    f = hz(m)
    wob = 1 + 0.0016 * np.sin(2 * np.pi * 0.45 * t)            # leve oscilação de fita
    ph = 2 * np.pi * np.cumsum(f * wob) / SR
    corpo = np.sin(ph) * np.exp(-t / 1.6)
    harm = 0.25 * np.sin(2 * ph) * np.exp(-t / 0.7) + 0.06 * np.sin(4 * ph) * np.exp(-t / 0.25)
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

def nevoa():
    # Só colchão de acordes, amplo e etéreo, que "respira" junto com o círculo. Sem notas soltas.
    b = np.zeros(N)
    prog = [[48, 52, 55, 59, 62], [45, 52, 55, 59, 60], [41, 48, 52, 57, 60], [43, 50, 52, 57, 59]]
    acordes(b, prog, 15, None)
    brilho = np.zeros(N)
    for k, notas in enumerate(prog):
        for m in notas[1:4]:
            circ_add(brilho, pad_note(m + 24, 18, a=5, r=5, brilho=0.1), k * 15 - 2.5)
    mix = respira(b + 0.35 * brilho)
    return final(reverb(mix, 4.5, 0.6), corte=3800)

def piano():
    # Piano em primeiro plano, com pulso leve de coração (60 por minuto), escova suave e vinil. Tom de F.
    b = np.zeros(N)
    prog = [[53, 57, 60, 64], [50, 57, 60, 62], [46, 53, 57, 62], [48, 55, 60, 64]]
    pad = np.zeros(N)
    acordes(pad, prog, 15, None)
    pad *= 0.18
    motivos = [[72, 69, 67, 69, 64, 67, 65, 62], [74, 72, 69, 72, 62, 65, 69, 65], [70, 69, 65, 69, 62, 65, 67, 65], [72, 71, 67, 64, 67, 72, 69, 67]]
    for k, mot in enumerate(motivos):
        for j, m in enumerate(mot):
            circ_add(b, piano_note(m, 4.5, vel=rng.uniform(0.75, 1.05)), k * 15 + j * 1.875 + rng.uniform(-0.03, 0.05))
            if j % 2 == 0:
                circ_add(b, piano_note(m - 12, 4.5, vel=0.45), k * 15 + j * 1.875 + 0.02)
        circ_add(b, piano_note(prog[k][0], 7.0, 0.9), k * 15)
    # pulso de coração: batida grave curta a cada 1 s, mais fraca na segunda
    pulso = np.zeros(N)
    for seg in range(DUR):
        n = int(0.22 * SR); t = np.arange(n) / SR
        thump = np.sin(2 * np.pi * (95 - 40 * t) * t) * np.exp(-t / 0.07)
        circ_add(pulso, thump * (0.9 if seg % 2 == 0 else 0.5), seg)
    escova = np.zeros(N)
    for seg in range(DUR * 2):
        n = int(0.12 * SR)
        ruido = hp(lp(rng.standard_normal(n), 5000), 1800) * np.hanning(n) * (0.5 if seg % 2 == 0 else 0.3)
        circ_add(escova, ruido, seg * 0.5 + 0.25)
    mix = reverb(b, 2.0, 0.3) + pad + 0.25 * pulso + 0.07 * escova + vinil(0.006, 1.4)
    return final(mix, corte=4800)

def chuvinha():
    # Chuva no centro: tempestade fina contínua, rajadas lentas, pingos em folhas e trovão distante. Acordes quase sumidos.
    b = np.zeros(N)
    prog = [[45, 52, 57], [45, 52, 57, 60], [41, 48, 53, 57], [43, 50, 55, 59]]
    acordes(b, prog, 15, None, extra_grave=True)
    b *= 0.12
    for k in range(4):
        circ_add(b, sino([81, 76, 79, 84][k] - 12, 6.0) * 0.5, 9 + k * 15.2)
    t = np.arange(N) / SR
    rajada = 0.8 + 0.2 * np.sin(2 * np.pi * 0.07 * t) + 0.12 * np.sin(2 * np.pi * 0.19 * t + 1.3)
    fina = hp(lp(rng.standard_normal(N), 6000), 1500) * 0.026
    grossa = hp(lp(rng.standard_normal(N), 2400), 300) * 0.075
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
    mix = reverb(b, 3.0, 0.4) * 0.5 + chuva_ + 0.05 * pingos + trovao * 0.5
    return final(mix, alvo_db=-30, corte=5500)

if __name__ == '__main__':
    saida = sys.argv[1] if len(sys.argv) > 1 else '.'
    for nome, f in (('nevoa', nevoa), ('piano', piano), ('chuva', chuvinha)):
        x = f()
        wavfile.write(f'{saida}/{nome}.wav', SR, (x * 32767).astype(np.int16))
        print(nome, len(x) / SR, 's', 'rms', round(20 * np.log10(np.sqrt(np.mean(x ** 2))), 1), 'pico', round(20 * np.log10(np.max(np.abs(x))), 1))
