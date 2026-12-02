# Jogos — One Piece RPG 3D

Protótipo 3D mobile inspirado no RPG Pygame original anexado. A migração usa Godot 4 e cria o mundo com geometria procedural, tela inicial de facção e nascimento separado: mar, 3 ilhas iniciais, 10 ilhas avançadas para NPCs de nível 200, 300 e 700, docas, minimapa, personagem com chapéu de palha, inimigos, combate, câmera em perspectiva, HUD e controles de toque.

## Executar

1. Abra a pasta no Godot 4.7+.
2. Execute `main.tscn`.
3. No desktop, use WASD/setas e Espaço/clique para atacar. No Android, use o joystick redondo e os botões de ação.

## Exportar APK

O projeto inclui a configuração base para Android arm64-v8a. O APK de testes é assinado com a chave debug do Godot; para distribuição pública, substitua-a por uma keystore própria.

Não são usados assets comerciais ou downloads externos.

## Sistemas da versão 2.1.0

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
- personagem aumentado e mais alto, com balanço visível ao andar e pulo destacado.
- personagem humano com cabeça, olhos, nariz, boca, braços e pernas;
- camisa amarela sem mangas e calção vermelho até os joelhos;
- animação de corrida com braços e pernas alternados;
- braço e punho visíveis durante o ataque;
- mira central para orientar os ataques;
- câmera orbitável por arrasto no lado direito da tela, mostrando frente e costas;
- loja de armas com Espada Inicial (฿200), 3 Espadas do Zoro (฿1.700), Espada do Mihawk (฿10.000.000) e Estilingue do Usopp (฿100);
- contador de skills por arma: 1, 3, 9 e 1 respectivamente.
- oceano ampliado e ilhas mais distantes entre si;
- travessia a nado liberada para alcançar outras ilhas;
- personagem menor e mais corpulento, com altura de solo corrigida;
- base dos solos com aparência concreta e sem afundamento do personagem;
- Ventilador removido da interface inicial;
- frutas com conjuntos próprios de poderes: 6 skills para Gelo e listas específicas para Fogo, Magma e Lava.
- grama interativa que amassa sob os pés e retorna ao sair;
- botão de pulo corrigido e joystick circular sem conflito de toque;
- seis botões de skills aparecem quando uma fruta é comida;
- compra de fruta com escolha entre guardar no inventário ou comer;
- inventário persistente para frutas guardadas;
- alternância entre câmera em terceira e primeira pessoa;
- inimigos humanoides com cabeça, rosto, braços, pernas, pés e animação de corrida;
- deslize de gelo sobre o mar com duração de 2 minutos;
- maldição do mar: poderes comuns perdem força enquanto o usuário está na água.
- cada skill cria um efeito visual próprio de fogo, gelo, magma ou lava;
- Era do Gelo espalha uma área congelante e paralisa NPCs por 9 segundos;
- água sem fruta de gelo causa dano periódico e faz o personagem afundar até morrer;
- árvores, folhas, grama e chapéu reagem ao vento;
- casas funcionam como áreas bloqueadas para evitar atravessá-las;
- primeira pessoa posicionada nos olhos, sem mostrar o rosto;
- controle trocado por quatro botões direcionais laterais: frente, trás, esquerda e direita.
- direção do personagem corrigida para olhar para frente e atacar no mesmo sentido do movimento;
- Fogo com Bola de Fogo explosiva, Sopro Ígneo em cone, Impulso Solar, Pilar de Lava, Escudo Ardente e Meteoro;
- Gelo com Lança Glacial, Era do Gelo, Patinação, Muralha de Cristal, Chuva de Granizo e Espada Congelada;
- as descrições das skills aparecem ao ativá-las, junto com a animação correspondente.
- corrida elástica inspirada em um herói de anime, com tronco inclinado e braços lançados para trás;
- física visual reforçada nos golpes: braço, punho, tronco e câmera reagem ao impacto;
- efeitos sonoros e gritos de batalha com o nome das skills de Fogo, Gelo e Magma;
- loja de barcos com compra obrigatória antes de embarcar: pequeno por ฿100, maior por ฿2.000 e grande por ฿4.000;
- botão **COMPRAR BARCO / EMBARCAR** integrado à doca e tamanho do barco salvo no progresso;
- frutas mantidas com seis poderes cada e preços a partir de ฿1.500: Fogo ฿1.500, Gelo ฿1.800, Magma ฿3.000 e Lava ฿4.500;
- minimapa GPS atualizado em tempo real conforme o personagem se desloca;
- orientação Android em tela cheia e paisagem, com workflow próprio para a Release `one-piece-rpg-v*`.
