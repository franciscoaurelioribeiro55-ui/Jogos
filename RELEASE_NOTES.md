# One Piece RPG 3D v2.0.0

Atualização de jogabilidade, vegetação, câmera, mobilidade e áudio para Android.

## v2.0.0 — Grama viva e mobilidade avançada

- textura `grass_patch.png` distribuída densamente por toda a superfície verde de todas as ilhas;
- patches de grama inclinados pelo vento e abaixados temporariamente quando o jogador passa por cima;
- mais lâminas de grama interativas e árvores maiores, com copas mais volumosas;
- botão de DASH com distância longa, recarga curta, rastro visual e atalho Shift;
- pulo duplo no ar, com contagem reiniciada ao tocar o solo;
- câmera de terceira pessoa aproximada para melhorar a leitura do personagem;
- arrasto de tela em primeira pessoa controla yaw e pitch para olhar para os lados;
- modelo completo do personagem oculto em primeira pessoa, mantendo colisão e câmera;
- camisa, braços e chapéu reagem ao movimento e ao vento;
- voz masculina grave e agressiva dos NPCs: “Peguem ele! Não deixem escapar!”;
- alerta de voz toca quando um NPC acerta o jogador, com intervalo para evitar repetição excessiva.

## Incluído

- joystick virtual circular com resposta para toque e mouse;
- botões arredondados e coloridos para ações principais;
- ataque normal e ataque contínuo “Ventilador”, com vários tapas por segundo;
- pulo com animação e voo limitado a 4 segundos;
- vendedor de frutas na ilha inicial;
- frutas de Fogo, Gelo, Magma e Lava, compradas com dinheiro;
- dinheiro e recompensas por NPC derrotado;
- ilhas e portos maiores, com desembarque corrigido em posição caminhável;
- barcos navegáveis e bloqueio de caminhada sobre a água;
- grama verde com flores, casas afastadas dos NPCs e vegetação procedural;
- minimapa, progressão de nível, respawn e barra de vida;
- tela inicial com escolha entre Marinheiro e Pirata;
- salvamento automático a cada 15 segundos, salvar manual e carregar save;
- APK Android arm64-v8a assinado com a chave debug do Godot para testes.
- todas as ilhas agora têm grama verde, sem o terreno vermelho;
- barco impedido de entrar ou atravessar as ilhas;
- frutas com preços a partir de 1.200 moedas;
- efeitos visuais para ataques normais, Ventilador e poderes elementais;
- personagem aumentado para ficar mais alto e visível durante caminhada e pulo.
- personagem humano articulado com cabeça, olhos, nariz, boca, braços e pernas;
- camisa amarela sem mangas, calção vermelho e pernas visíveis até os joelhos;
- animação de corrida com movimento alternado dos membros;
- soco visível com braço e punho em primeiro plano;
- mira no centro da tela e câmera giratória por arrasto touch/mouse;
- loja de armas com Espada Inicial ฿200, 3 Espadas do Zoro ฿1.700, Espada do Mihawk ฿10.000.000 e Estilingue do Usopp ฿100;
- sistema de skills por arma, com 3 skills para as espadas do Zoro e 9 para a espada do Mihawk.
- oceano maior, sem bloqueio invisível no deslocamento do jogador;
- natação liberada para atravessar o mar até outras ilhas;
- ilhas afastadas umas das outras para aumentar a exploração;
- personagem menor e mais corpulento, com os pés corrigidos sobre o solo;
- bases das ilhas com aparência concreta;
- habilidade inicial de vários murros removida da interface;
- fruta de gelo com 6 skills visíveis e cada outra fruta com seu próprio conjunto de poderes.
- cada fruta comida libera exatamente 6 botões de poderes;
- compra de fruta pergunta se o jogador quer guardar ou comer;
- inventário para guardar e comer frutas posteriormente;
- skill Deslize de Gelo permite atravessar o mar deslizando por 2 minutos;
- poderes comuns são enfraquecidos pela maldição do mar;
- grama com deformação temporária sob o jogador;
- câmera alternável entre primeira e terceira pessoa;
- inimigos com corpo humanoide e animação de corrida;
- joystick e botão de pulo corrigidos.
- skills com efeitos elementais específicos, em vez de um efeito genérico;
- Era do Gelo cria campo congelante e paralisa NPCs por 9 segundos;
- poderes de fogo usam projéteis flamejantes, gelo usa lâminas/cristais e magma/lava usam impactos sólidos e brilhantes;
- entrar no mar sem a fruta de gelo causa dano e afundamento progressivo até a morte;
- vento movimenta árvores, folhas, gramado e o chapéu do personagem;
- casas bloqueiam a passagem do jogador;
- primeira pessoa sem o rosto na tela;
- controles laterais substituem o joystick: frente, trás, esquerda e direita.
- correção da rotação: frente do botão, frente do personagem e direção do golpe agora coincidem;
- Bola de Fogo explode no impacto;
- Sopro Ígneo cria cone de chamas;
- Impulso Solar faz dash com rastro flamejante;
- Pilar de Lava, Escudo Ardente e Meteoro possuem efeitos próprios;
- Lança Glacial perfura e aplica lentidão visual;
- Era do Gelo congela NPCs próximos por 9 segundos;
- Patinação, Muralha de Cristal, Chuva de Granizo e Espada Congelada têm animações próprias.

> Para distribuição pública, gere uma nova exportação assinada com uma keystore de produção própria.
