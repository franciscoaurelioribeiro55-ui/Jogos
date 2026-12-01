# Ecos de Solária

Base de um jogo 3D de aventura em **Godot 4.7.2**, com fantasia low-poly, mapa procedural ampliado e foco no renderer Mobile/GL Compatibility.

## Recursos da versão atual

- Tela inicial com história, objetivo e botão **COMEÇAR A AVENTURA**.
- Narração em português brasileiro lendo o prólogo.
- Mapa médio dividido em três áreas ligadas: Vila de Solária, Ruínas Antigas e Subterrâneo.
- Vila de Solária como início, com placas de sinais; Ruínas Antigas com criaturas das sombras; Subterrâneo com o Cristal do Sol no final.
- Personagem masculino corpulento com camisa verde, pernas, braços, espada detalhada e bolsa traseira que balança durante a corrida.
- Câmera próxima nas costas usando `SpringArm3D`.
- Arraste na tela do Android para olhar para os lados e cima/baixo; botão direito do mouse também funciona no computador.
- Movimento, gravidade, colisões, pulo e ataque de espada com animação e som.
- Inimigos com corpo, animação de corrida e perseguição ao jogador.
- As criaturas das sombras perseguem em silêncio; apenas a narração da história do prólogo é reproduzida.
- NPCs amigáveis com diálogos, efeitos de voz e botão **TOCAR ALAÚDE**.
- Controles touch: direcional, pulo, espada, alaúde e **DESCER / SUBIR**.
- Projeto offline, sem login, multiplayer ou pagamentos.

## Executar no computador

Abra a pasta no Godot 4.7.2 e execute `main.tscn`. Teclado: WASD ou setas para mover, espaço para pular, botão esquerdo para atacar e botão direito + arraste para olhar.

## Exportar Android

O preset **Android** já está em `export_presets.cfg`. A automação em `.github/workflows/ecos-solaria-android-release.yml` exporta o APK debug instalável e publica o artefato na aba **Releases** quando uma tag `ecos-solaria-v*` é criada.

```bash
godot --headless --path . --export-debug Android builds/EcosDeSolaria.apk
```

O APK de protótipo usa assinatura debug. Para publicação na Google Play, configure um keystore privado de distribuição nos Secrets do GitHub.
