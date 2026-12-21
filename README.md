# Rua Neon Brasil — Festival (PC + Android)

Jogo original de corrida em mundo aberto brasileiro, inspirado no espírito de festival
de corrida (sem copiar marca, carros, músicas ou assets de nenhum jogo existente).
Feito em **Godot 4.3 (Forward+)**, 100% procedural, sem assets externos.

## O que tem
- **Mundo aberto**: cidade noturna densa (240 prédios, letreiros neon brasileiros),
  praia com mar e morro, rodovia costeira com tráfego, montanhas, palco do festival,
  roda-gigante, balões e bandeiras.
- **Gráficos**: asfalto molhado com SSR + sonda de reflexo, bloom/glow, neblina
  volumétrica, SSAO, tonemap ACES, chuva, spray dos pneus, faróis reais, neon sob o carro.
- **Ciclo dia/noite** (6 min; tecla **T** avança o horário).
- **12 carros brasileiros genéricos** tunáveis (pintura, neon, motor 1.0/1.6 Flex/2.0 Turbo,
  rodas aro 15/17/20): hatch, sedan, picape, esportivo turbo, buggy, cupê retrô, SUV,
  conversível, elétrico, supercarro, fusca tunado e caminhonete agro.
- **Modos**: Corrida do Festival (5 rivais IA, 3 voltas), **Mundo Livre**,
  **História** (5 capítulos com recompensas), **Evento Drift** e **Evento Velocidade**.
- Economia simples: dinheiro e XP por resultados; HUD arcade, minimapa, 3 câmeras,
  som de motor sintetizado, chamas de nitro.

## Controles
- PC: WASD/setas dirigir · SHIFT nitro · ESPAÇO drift · C câmera · R pista · T dia/noite · ESC garagem
- Android: botões de toque na tela (direção, acelerar, freio, N₂O, drift)

## Builds
Baixe na aba **Releases**: Windows (.exe), Linux e Android (.apk, assinatura debug/preview).

## Rodar do código / gerar build
1. Instale o Godot 4.3 e os export templates.
2. Abra o projeto e rode (F5), ou exporte:
   `godot --headless --export-release "Windows" builds/windows/RuaNeonBrasil.exe`
   (idem "Linux" e "Android"; Android exige JDK 17 + Android SDK configurados no editor).

## Limites honestos
É um jogo indie procedural feito por uma pessoa com IA: não é um AAA de estúdio
(sem modelos licenciados, sem multiplayer online, física arcade). O foco é clima,
liberdade e diversão imediata no PC e no celular.
