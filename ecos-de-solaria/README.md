# Ecos de Solária

Base de um jogo 3D de aventura em **Godot 4.7.2**, com visual procedural realista/cinematográfico, mapa ampliado e foco no renderer Mobile/GL Compatibility.

## Recursos da versão atual

- Tela inicial com história, objetivo e botão **COMEÇAR A AVENTURA**.
- Narração em português brasileiro lendo o prólogo.
- Música instrumental de fundo com flauta, integrada ao APK e reproduzida em loop offline.
- Mapa médio dividido em três áreas ligadas: Vila de Solária, Ruínas Antigas e Subterrâneo.
- Vila de Solária como início, com placas de sinais; Ruínas Antigas com criaturas das sombras; Subterrâneo com o Cristal do Sol no final.
- Mapa ampliado com duas cavernas subterrâneas, cada uma com 24 criaturas de níveis baixos para evolução progressiva.
- A perseguição dos inimigos é isolada por camada: criaturas subterrâneas não atravessam o teto nem causam dano invisível na superfície.
- Entrada da caverna com um buraco enorme e escuro na superfície, pedras rachadas e poeira visual; o interior usa preto, branco e cinza, com olhos dos inimigos brilhando como brasas fracas.
- Inimigos fracos variados nas cavernas: ratos de cinza rápidos, morcegos sombrios voadores e goblins desbotados.
- Os três goblins falam perto do jogador com tom triste e desolado: “Sem cor... sem brilho... o chefe levou tudo!”, “O Cristal foi pra baixo... mais fundo...” e “Ele quebrou a luz... agora tudo é cinza...”.
- NPC Dona Kaka pode ser ativada pela interação e acompanha o jogador até o final da aventura.
- Ambiente noturno com iluminação de lua e chuva procedural integrada ao mapa.
- Direção visual sem estética de anime: céu procedural, neblina atmosférica, iluminação com sombras, chão molhado, poças, casas com telhados, janelas iluminadas, árvores com galhos e copas movimentadas pelo vento.
- Boss final no fim do subterrâneo; cada criatura derrotada concede 5 níveis.
- Minimap GPS no canto da tela mostrando a posição atual, vila, ruínas e cavernas.
- Personagem masculino original com proporções humanas, camisa verde, calça, botas, cinto, chapéu de viajante, espada detalhada e bolsa traseira que balança durante a corrida.
- Câmera 3D over-the-shoulder muito próxima, levemente deslocada para o lado e inclinada para baixo, usando `SpringArm3D`.
- Analógico virtual circular no lado esquerdo do Android; ataque, interação, pulo e poderes ficam no lado direito.
- Arraste a região direita da tela para olhar para os lados e cima/baixo; botão direito do mouse também funciona no computador.
- A câmera limita o ângulo inferior e usa margem maior no SpringArm3D para impedir que o jogador veja por baixo do solo.
- Movimento, gravidade, colisões, pulo e ataque de espada com animação e som.
- Animações procedurais de respiração/idle, transferência de peso, balanço de braços e quadril, caminhada e corrida com amplitudes diferentes, passos alternados dos pés e estocada para a frente durante o ataque.
- Inimigos com corpo, animação de corrida e perseguição ao jogador.
- As criaturas das sombras perseguem em silêncio; apenas a narração da história do prólogo é reproduzida.
- Vila de Solária sem inimigos, com NPC feminina em frente a uma casa, pose de mão na cintura, interação e fala com voz feminina de zoação.
- Cinco baús espalhados pelo mapa: ataque-os com a espada para receber 100 de ouro e aumentar a evolução.
- Três poderes iniciais da espada: **DASH** cortador, **RÁPIDO** por 6 minutos e **NÉVOA**, que deixa as criaturas perdidas por 4 segundos e reproduz uma voz masculina sussurrada.
- O poder **RÁPIDO** aumenta a velocidade por 6 minutos; **NÉVOA** cria uma neblina ambiental forte por 6 segundos, permitindo enxergar apenas objetos próximos.
- Cada golpe da espada causa 10 de dano; criaturas têm 20 de vida e causam 30 de dano; o jogador começa com 700 de vida.
- Personagem humanoide estilizado menor, com colisão ajustada para os pés permanecerem sobre o solo.
- Após 40 segundos sem movimento, o personagem reproduz uma fala de provocação com voz masculina.
- O portal subterrâneo fica bloqueado até a abertura de três baús; a evolução é mostrada no HUD junto com o ouro.
- Controles touch: analógico virtual, **PULAR**, **ESPADA**, **INTERAGIR**, **DASH**, **RÁPIDO**, **NÉVOA** e **DESCER / SUBIR**.
- Projeto offline, sem login, multiplayer ou pagamentos.

## Executar no computador

Abra a pasta no Godot 4.7.2 e execute `main.tscn`. Teclado: WASD ou setas para mover, espaço para pular, botão esquerdo para atacar, teclas 1/2/3 para os poderes e botão direito + arraste para olhar.

## Exportar Android

O preset **Android** já está em `export_presets.cfg`. A automação em `.github/workflows/ecos-solaria-android-release.yml` cria uma assinatura temporária, exporta um APK **Release** instalável e publica o artefato na aba **Releases** quando uma tag `ecos-solaria-v*` é criada.

```bash
godot --headless --path . --export-debug Android builds/EcosDeSolaria.apk
```

O comando local acima continua sendo um APK de teste com assinatura debug. A Release do GitHub usa exportação Release com keystore temporário; para publicação na Google Play e atualizações futuras do mesmo pacote, configure um keystore privado permanente nos Secrets do GitHub.

## Orientação automática no celular

O jogo solicita tela cheia em paisagem e não fica espremido na vertical. Para fazer o celular voltar automaticamente ao retrato quando o APK for fechado, siga o passo a passo em [AUTOMACAO_ANDROID_ORIENTACAO.md](AUTOMACAO_ANDROID_ORIENTACAO.md), usando MacroDroid ou Tasker.
