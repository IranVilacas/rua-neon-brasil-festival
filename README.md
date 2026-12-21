# Rua Neon Brasil — Festival + Modo Família/Kids (PC + Android + Web)

Jogo original de corrida em mundo aberto brasileiro, inspirado no espírito de festival
de corrida (sem copiar marca, carros, músicas ou assets de nenhum jogo existente).
Feito em **Godot 4.3 (Compatibility/OpenGL)** — roda no PC e no Android sem tela preta.
Cidade/carros 100% procedurais; abertura e perfil do piloto com o logotipo e a foto de Iran Vilacas.

## O que tem
- **Mundo aberto**: cidade noturna densa (240 prédios, letreiros neon brasileiros),
  praia com mar e morro, rodovia costeira com tráfego, montanhas, palco do festival,
  roda-gigante, balões e bandeiras.
- **Gráficos**: neon com bloom/glow, neblina, tonemap ACES, chuva, spray dos pneus,
  faróis reais, neon sob o carro (efeitos pesados desligados no celular).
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
Baixe na aba **Releases** (v1.1.0): Windows (.exe), Linux e Android (.apk, assinatura debug/preview).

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

## v1.1.0 — Modo Família / Kids (classificação livre)
Botão **MODO FAMÍLIA / KIDS** na garagem: corrida infantil ensolarada, sem
colisões violentas/danos, sem cronômetro no **Passeio Livre**, sem compras,
anúncios ou chat. Logotipo/foto de Iran Vilacas mantidos na abertura/garagem.

- **Protagonistas**: Monster Trucks e SUVs aventura vibrantes (pintura metálica,
  pneus grandes com cravos, suspensão visível com molas), elétricos futuristas,
  olhos expressivos, sorriso e bochechas. Centro de gravidade baixo: **não capota**.
- **3 pistas**: Estrada da Praia, Parque da Floresta e Cidade do Futuro
  (céu/sol/neblina próprios), poças brilhantes no asfalto molhado, folhagem,
  flores, arcos arco-íris, poeirinha e confetes.
- **Jogabilidade infantil**: assistência de direção, travagem inteligente antes
  das curvas, turbo arco-íris, power-ups (moedas, bolha de sabão protetora,
  mola, ímã de moedas), rampas com saltos e confetes, buzina (**H** / botão).
- **Personalização**: cor, adesivo (estrela/coração/raio/arco-íris) e rodas.
- **QualityManager** (`scripts/quality_manager.gd`): Ultra/Alto (PC) e
  Balanced/Performance (mobile, alvo 60 FPS) — botão na garagem, salvo no save.
  Android continua **Compatibility/OpenGL** (sem tela preta).
- **InputManager** (`scripts/input_manager.gd`): teclado, gamepad, botões de
  toque grandes nos cantos inferiores e inclinação/giroscópio opcional.
- **KidsCarController** (`scripts/kids_car_controller.gd`): assistência,
  travagem inteligente, CG baixo e colisão macia.
- **Save local** (`user://rua_neon_kids_save.cfg`): moedas, qualidade,
  assistência, pista e personalização. Nuvem futura só via conta dos pais.
- **Área dos Pais** com conta de matemática: inclinação on/off e apagar
  progresso. Privacidade COPPA/GDPR-K/LGPD: nenhum dado pessoal de criança.
- **Unity URP**: pasta `unity/` com documento de design técnico, árvore
  `Assets/`, scripts C# comentados (QualityManager, KidsCarController,
  InputManager, SaveSystem, PowerUpTrigger, ParentalGateUI) e tabela URP
  PC vs Mobile — arquitetura equivalente para migração futura (UE5/Web idem).
- **Web**: protótipo jogável Three.js em `web-kids/index.html` (pista
  ensolarada, Monster Truck, moedas/bolhas, turbo arco-íris, botões de toque,
  seletor de qualidade, save em localStorage). Abrir via servidor local/CDN.
- iOS/macOS: exigem build em macOS/Xcode (documentado; não gerado aqui).
