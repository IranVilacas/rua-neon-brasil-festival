# Rua Neon Brasil — Festival (PC + Android)

Jogo original de corrida em mundo aberto brasileiro, inspirado no espírito de festival
de corrida (sem copiar marca, carros, músicas ou assets de nenhum jogo existente).
Feito em **Godot 4.3 (Compatibility/OpenGL)** — roda no PC e no Android sem tela preta.
Cidade/carros 100% procedurais; abertura e perfil do piloto com o logotipo e a foto de Iran Vilacas.

## O que tem
- **Mundo aberto**: cidade noturna densa (240 prédios, letreiros neon brasileiros),
  praia com mar e morro, rodovia costeira com tráfego, montanhas, palco do festival,
  roda-gigante, balões e bandeiras.
- **Gráficos (v1.2.0, mais realista)**: texturas procedurais de asfalto/fachadas com
  janelas acesas, céu procedural, asfalto molhado com poças e reflexos neon
  simulados, pintura metálica, faróis com cone de luz, sombras, guard-rails,
  cones, telhados detalhados, bloom/glow, neblina, tonemap ACES, chuva e spray.
  Compatibility/OpenGL no Android (sem tela preta); presets de qualidade na garagem.
- **Abertura**: logotipo de Iran Vilacas em tela cheia + "Um jogo de Iran Vilacas";
  na garagem, cartão do piloto com a foto dele. Ícone do app = logotipo.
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
Baixe na aba **Releases** (v1.2.0): Windows (.exe), Linux e Android (.apk, assinatura debug/preview).

## Rodar do código / gerar build
1. Instale o Godot 4.3 e os export templates.
2. Abra o projeto e rode (F5), ou exporte:
   `godot --headless --export-release "Windows" builds/windows/RuaNeonBrasil.exe`
   (idem "Linux" e "Android"; Android exige JDK 17 + Android SDK configurados no editor).

## Limites honestos
É um jogo indie procedural feito por uma pessoa com IA: não é um AAA de estúdio
(sem modelos licenciados, sem multiplayer online, física arcade). O foco é clima,
liberdade e diversão imediata no PC e no celular.

## v1.0.1 — correção da tela preta no Android
A v1.0 usava o renderizador **Forward+ (Vulkan)** também no celular, com SSR, neblina
volumétrica, SSAO e sonda de reflexo sempre atualizando — em muitos Android isso abre
em tela preta ou trava. A v1.0.1 usa **Compatibility (OpenGL)** em todas as plataformas,
viewport 1280x720, MSAA desligado e, no mobile, sem sombras pesadas/reflexos e com
chuva/luzes reduzidas. Menu com fundo sólido e ambiente mais claro: nunca tela preta.
Testado rodando de verdade (abertura, garagem e corrida capturados em `screenshots/v101-*.png`)
antes de exportar o APK assinado (versionCode 2).


## v1.2.0 — mais realista, sem Modo Família
A pedido do dono, o Modo Família/Kids foi removido e o foco voltou ao festival
de corrida adulto, com o visual mais realista possível no Godot Compatibility:
texturas procedurais, fachadas com janelas, céu procedural, reflexos simulados
no asfalto molhado, carros mais detalhados e câmera mais baixa.
Limite honesto: continua indie procedural, não é fotorrealismo AAA/UE5.
