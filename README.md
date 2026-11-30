# Jogos — One Piece RPG 3D

Protótipo 3D mobile inspirado no RPG Pygame original anexado. A migração usa Godot 4 e cria o mundo com geometria procedural, tela inicial de facção e nascimento separado: mar, 3 ilhas iniciais, 10 ilhas avançadas para NPCs de nível 200, 300 e 700, docas, minimapa, personagem com chapéu de palha, inimigos, combate, câmera em perspectiva, HUD e controles de toque.

## Executar

1. Abra a pasta no Godot 4.7+.
2. Execute `main.tscn`.
3. No desktop, use WASD/setas e Espaço/clique para atacar. No Android, use o joystick e o botão ATACAR.

## Exportar APK

O projeto inclui a configuração base para Android. O APK release arm64-v8a está disponível na release do GitHub. Para gerar uma assinatura de produção, substitua a chave debug por uma keystore própria.

Não são usados assets comerciais ou downloads externos.

## Sistemas da versão 1.2.0

A versão inclui retratos das facções, grama verde com flores, casas separadas das áreas de NPCs, barco navegável, bloqueio de caminhada na água, botões de embarcar/salvar/carregar e save local automático.
