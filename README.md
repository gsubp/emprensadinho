# Emprensadinho

Jogo de roda do número secreto, para jogar com os amigos passando o celular.

- O número fica entre 1 e 50, e cada palpite errado fecha a faixa.
- Quem toca no número paga a prenda.
- **Sortear:** o app esconde o número.
- **Escolher:** alguém esconde o número. Se a faixa fechar nele sem ninguém tocar, quem escondeu paga.
- A cada 3 rodadas por jogador, o app pede um intervalo (5 minutos, ajustável nas configurações).

## Baixar e instalar

1. No celular Android, abra **https://github.com/gsubp/emprensadinho/releases/latest** e baixe o arquivo
   `emprensadinho-vX.Y.Z.apk`.
2. Abra o arquivo baixado. Na primeira vez, o Android pede para **permitir instalar apps desconhecidos** para o app
   que abriu o arquivo (o navegador ou o WhatsApp, se alguém mandou por lá). Permita e volte para instalar.
3. **Para atualizar**, baixe o APK novo e instale por cima, sem desinstalar o anterior.

## Rodar

Precisa do Flutter 3.41.4 e de um celular ou emulador Android.

```bash
flutter pub get
flutter run
flutter test
```
