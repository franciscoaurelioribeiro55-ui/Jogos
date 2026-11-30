# Jogos — One Piece RPG 3D

Protótipo 3D mobile inspirado no RPG Pygame original anexado. A migração usa Godot 4 e cria o mundo com geometria procedural, tela inicial de facção e nascimento separado: mar, 3 ilhas iniciais, 10 ilhas avançadas para NPCs de nível 200, 300 e 700, docas, minimapa, personagem com chapéu de palha, inimigos, combate, câmera em perspectiva, HUD e controles de toque.

## Executar

1. Abra a pasta no Godot 4.7+.
2. Execute `main.tscn`.
3. No desktop, use WASD/setas e Espaço/clique para atacar. No Android, use o joystick redondo e os botões de ação.

## Exportar APK

O projeto inclui a configuração base para Android arm64-v8a. O APK de testes é assinado com a chave debug do Godot; para distribuição pública, substitua-a por uma keystore própria.

Não são usados assets comerciais ou downloads externos.

## Sistemas da versão 1.4.0

A versão inclui tudo da 1.2.0 e acrescenta:

- ilhas e portos ampliados, com desembarque fixo em área caminhável;
- joystick virtual circular com controle por mouse e toque;
- botões arredondados para ataque, ventilador, pulo, voo, barco, frutas e save;
- ataque contínuo “Ventilador” com vários tapas por segundo;
- pulo e voo limitado a 4 segundos;
- vendedor de frutas com poderes de fogo, gelo, magma e lava;
- compra de frutas usando dinheiro obtido ao derrotar NPCs;
- barcos navegáveis e bloqueio de caminhada na água;
- salvamento automático e manual, com carregar save;
- grama verde com flores, casas afastadas dos NPCs e minimapa.
- todas as ilhas com terreno verde, sem o piso vermelho;
- barco bloqueado contra as áreas de terra para não atravessar ilhas;
- frutas com preços a partir de 1.200 moedas;
- efeitos visuais coloridos para ataques e habilidades das frutas;
- personagem maior e mais alto, com balanço visível ao andar e pulo destacado.
