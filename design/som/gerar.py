# Gera o som da respiração (um ciclo de 10 s, emenda sem estalo). Rodar na raiz do projeto.
import numpy as np, wave
R=22050; C=10.0; P=4.0; n=int(R*C); t=np.arange(n)/R
def s(x): return 0.5-0.5*np.cos(np.pi*np.clip(x,0,1))
f=np.where(t<P, s(t/P), 1-s((t-P)/(C-P)))
def mar(seed):
    g=np.random.default_rng(seed); X=np.fft.rfft(g.standard_normal(n)); hz=np.fft.rfftfreq(n,1/R)
    def banda(fc):
        h=1/np.sqrt(np.maximum(hz,80))/(1+(hz/fc)**4)*(hz**2/(hz**2+130**2))
        y=np.fft.irfft(X*h,n); return y/np.std(y)
    return banda(380)*(0.3+0.7*f)+banda(1100)*0.28*f**2
x=np.stack([mar(1),mar(2)],1); x*=0.13/np.max(np.abs(x))
def salvar(nome,y):
    w=wave.open(nome,'wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(R)
    w.writeframes((y*32767).astype('<i2').tobytes()); w.close()
salvar('App/Sons/respiracao.wav',x)
