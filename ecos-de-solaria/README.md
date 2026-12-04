# Ecos de Solária

Base de um jogo 3D de aventura em **Godot 4.7.2**, com visual procedural realista/cinematográfico, mapa ampliado e foco no renderer Mobile/GL Compatibility.

## Recursos da versão atual

- Deserto grande e aberto, com areia, dunas, cactos e céu ensolarado em estilo realista procedural.
- Jumento companheiro inicial, com porte adulto robusto, corpo alto, cabeça, orelhas, cauda e quatro patas animadas; ele acompanha o jogador pelo deserto.
- Equipamentos completos de montaria: manta, sela de couro, pomo, estribos, cabeçada e rédeas conectadas.
- Área de interação com botão **MONTAR**; ao montar, o botão muda para **DESMONTAR**, o cowboy sobe na sela e sua colisão é desligada para evitar travamentos.
- Enquanto montado, o analógico controla o jumento: movimento normal em trote leve e **CORRER** em galope; ao desmontar, o cowboy desce para o lado e volta ao controle a pé.
- Botão **CORRER**: corrida rápida por 12 segundos e recarga obrigatória de 30 segundos.
- Botão **TELA CHEIA** para alternar o modo fullscreen no Android e no computador.
- Personagem humanoide original com camisa verde, calça, botas, chapéu, espada e bolsa traseira que balança durante o movimento.
- Animações procedurais de caminhada e corrida com passos alternados, joelhos, cotovelos, braços e quadril articulados.
- Câmera 3D over-the-shoulder com `SpringArm3D`, limite de inclinação e clamp de altura para nunca atravessar o chão.
- Analógico virtual no lado esquerdo; pulo e espada no lado direito; arraste a região direita para olhar ao redor.
- Baús espalhados pelo deserto para abrir com a espada e receber ouro.
- Sem tela de história, narração, NPC narrativo, inimigos hostis, dano automático ou poder de névoa neste modo de exploração.
- Projeto offline, sem login, multiplayer ou pagamentos.

## Executar no computador

Abra a pasta no Godot 4.7.2 e execute `main.tscn`. Teclado: WASD ou setas para mover, espaço para pular, botão esquerdo para atacar e botão direito + arraste para olhar. No Android, use o analógico e os botões **CORRER**, **TELA CHEIA**, **PULAR** e **ESPADA**.

## Exportar Android

O preset **Android** já está em `export_presets.cfg`. A automação em `.github/workflows/ecos-solaria-android-release.yml` cria uma assinatura temporária, exporta um APK **Release** instalável e publica o artefato na aba **Releases** quando uma tag `ecos-solaria-v*` é criada.

```bash
godot --headless --path . --export-debug Android builds/EcosDeSolaria.apk
```

O comando local acima continua sendo um APK de teste com assinatura debug. A Release do GitHub usa exportação Release com keystore temporário; para publicação na Google Play e atualizações futuras do mesmo pacote, configure um keystore privado permanente nos Secrets do GitHub.

## Orientação automática no celular

O jogo solicita tela cheia em paisagem e não fica espremido na vertical. Para fazer o celular voltar automaticamente ao retrato quando o APK for fechado, siga o passo a passo em [AUTOMACAO_ANDROID_ORIENTACAO.md](AUTOMACAO_ANDROID_ORIENTACAO.md), usando MacroDroid ou Tasker.
