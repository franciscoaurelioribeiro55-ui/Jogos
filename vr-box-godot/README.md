# VR Box Living Room — Godot

Aplicativo nativo Godot 4.7.2 para Android, recriado a partir do protótipo WebXR. Foi pensado para uso em tela normal com giroscópio e em um VR Box com visual lado a lado/imersivo quando suportado pelo aparelho.

## Recursos

- Sala de estar noturna com iluminação quente e azul indireta.
- Sofá central e câmera na altura de uma pessoa sentada.
- Tela de cinema curva aproximada com launcher Smart TV.
- Gaze cursor: mire por 2 segundos em um botão para ativá-lo.
- Gamepad Bluetooth: botão A seleciona o alvo do olhar; botão B alterna o modo VR Box.
- Controles do painel: aproximar/afastar tela, modo VR e brilho.
- Launcher com Google, YouTube e Pydroid 3.
- Pydroid 3 tenta abrir pelo Intent Android; se o sistema bloquear, abra o app manualmente.
- Câmera na altura dos olhos de uma pessoa sentada, mirando o centro da tela; iluminação ambiente reforçada para o cenário noturno não ficar escuro.
- Controle por arraste do dedo na tela para girar 360° sem teclado.
- Botões grandes na tela: **ATIVAR GIROSCÓPIO**, **ENTRAR NO MODO VR (TELA DIVIDIDA)** e **RECENTRALIZAR VISÃO**.
- Câmera usando o giroscópio/acelerômetro disponível no Android; no computador, botão direito + arraste continua funcionando.
- O gaze cursor permanece ativo após arraste ou movimento do giroscópio e seleciona o alvo central depois de 2 segundos.
- Aplicativo horizontal e em tela cheia no Android.

## Limite importante do VR Box

Óculos VR Box são apenas suportes ópticos. O estéreo real depende do suporte do navegador/driver XR do aparelho. Esta versão Godot fornece o ambiente nativo, controle por movimento e modo VR Box dedicado; em aparelhos sem XR nativo, o modo normal com giroscópio continua funcionando.

## Abrir no Godot

Abra este diretório no Godot 4.7.2 e execute `main.tscn`. Para exportar localmente:

```bash
godot --headless --path . --export-release Android builds/VRBoxLivingRoom.apk
```

A Release do GitHub Actions usa um keystore temporário para gerar um APK instalável. Para Google Play e atualizações futuras, configure um keystore permanente.
