# Ecos de Solária

Base de um jogo 3D de aventura em **Godot 4.7.2**, com estética de fantasia low-poly inspirada em aventuras clássicas. O protótipo é offline e foi desenhado para o renderer Mobile/GL Compatibility.

## O que já funciona

- Mapa procedural com vila, ruínas, caminhos, árvores, luz direcional, sombras e brilho suave.
- Personagem em terceira pessoa com câmera próxima nas costas, `SpringArm3D`, movimento acelerado, gravidade, colisão e pulo.
- Animação visual de ataque de espada com som sintetizado localmente.
- NPCs com diálogo na tela e dois personagens posicionados no mapa.
- Cristal interativo: aproxime-se e toque em **TOCAR ALAÚDE** para ativá-lo.
- Controles para Android: direcional na tela, pulo, espada e alaúde.
- Sem login, multiplayer, pagamentos ou conexão obrigatória.

## Executar no computador

Abra a pasta no Godot 4.7.2 e execute `main.tscn`. Também é possível usar:

```bash
godot --path . --editor
```

## Exportar Android

O preset **Android** já está em `export_presets.cfg`. A automação em `.github/workflows/ecos-solaria-android-release.yml` exporta o APK e publica o artefato na aba **Releases** quando uma tag `ecos-solaria-v*` é criada.

```bash
godot --headless --path . --export-release Android builds/EcosDeSolaria.apk
```

O pacote usa assinatura de depuração para testes. Para publicação na Google Play, troque por um keystore de distribuição guardado nos Secrets do GitHub.
