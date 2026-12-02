# Automação Android: Ecos de Solária em paisagem

O APK agora solicita tela cheia e orientação horizontal. Para também restaurar automaticamente o retrato quando o jogo for fechado, use **MacroDroid** ou **Tasker**, porque o Android não permite que um jogo comum altere sozinho a orientação global do aparelho depois que ele é encerrado.

## Opção recomendada: MacroDroid

1. Instale o MacroDroid pela Play Store e abra-o.
2. Toque em **Adicionar macro**.
3. Em **Gatilho**, escolha **Aplicativo > Aplicativo iniciado/fechado > Aplicativo iniciado**.
4. Selecione **Ecos de Solária**.
5. Em **Ações**, escolha **Tela > Rotação da tela > Paisagem** ou **Paisagem forçada**.
6. Salve com o nome `Ecos de Solária - Paisagem`.
7. Crie uma segunda macro.
8. Em **Gatilho**, escolha **Aplicativo > Aplicativo iniciado/fechado > Aplicativo fechado** e selecione **Ecos de Solária**.
9. Em **Ações**, escolha **Tela > Rotação da tela > Retrato**.
10. Salve como `Ecos de Solária - Voltar ao Retrato`.
11. Permita ao MacroDroid aparecer sobre outros apps e funcionar em segundo plano quando o Android solicitar.

## Opção Tasker

Crie dois perfis:

- **Perfil de entrada:** `Application > Ecos de Solária` → tarefa `Display Orientation: Landscape` e, se disponível, `Immersive Mode: Fullscreen`.
- **Perfil de saída:** use o mesmo aplicativo como contexto de saída → tarefa `Display Orientation: Portrait`.

No Android 13 ou mais recente, permita ao Tasker/MacroDroid a autorização especial para controlar a orientação, caso o aparelho solicite. Se a fabricante bloquear essa permissão, use o bloco rápido **Rotação automática** antes de abrir o jogo; o projeto continuará ocupando a tela horizontal sem ficar espremido em um quadrado vertical.

## O que o jogo já faz sozinho

O projeto usa viewport 1280x720, modo de tela cheia e orientação horizontal no `project.godot`. Assim, a automação externa só precisa cuidar da troca global de volta para retrato ao fechar o APK.
