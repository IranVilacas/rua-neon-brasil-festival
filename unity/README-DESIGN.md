# Rua Neon Kids — Documento de Design Técnico (Unity URP)

Jogo de corrida infantil (classificação livre) de Iran Vilacas: Monster Trucks e
SUVs simpáticos com olhos expressivos, pistas ensolaradas, sem colisões violentas,
sem danos, sem cronômetro no Passeio Livre, sem compras/anúncios/chat.
**O jogo jogável atual é a versão Godot** (raiz do repo, builds PC/Android);
esta pasta `unity/` guarda a arquitetura equivalente para migração futura.

## Árvore de pastas (Assets/)
```
Assets/
  Scripts/
    Core/QualityManager.cs      presets URP adaptativos
    Car/KidsCarController.cs    assistência, travagem inteligente, CG baixo
    Input/InputManager.cs       teclado/gamepad/toque/inclinação unificados
    Save/SaveSystem.cs          save local JSON (nuvem via conta dos pais)
    PowerUps/PowerUpTrigger.cs  moeda/bolha/mola/ímã + feedback visual
    UI/ParentalGateUI.cs        Área dos Pais com conta de matemática
  Scenes/        BeachHighway.unity · ForestPark.unity · FutureCity.unity
  Prefabs/Cars/  MonsterTruck, SUVAventura, EletricoFuturo (cores/adesivos/rodas)
  Prefabs/PowerUps/ Coin, Bubble, Spring, Magnet, Ramp
  Materials/  Art/Cars/  Art/Tracks/  Audio/
  Settings/URP/  UltraPC · HighPC · BalancedMobile · PerformanceMobile (.asset)
```

## Pistas
1. **Estrada da Praia (BeachHighway)** — rodovia costeira ensolarada, mar, palmeiras, poças brilhantes.
2. **Parque da Floresta (ForestPark)** — folhagem detalhada, flores, sombra suave das árvores.
3. **Cidade do Futuro (FutureCity)** — prédios amigáveis, arcos arco-íris, carros elétricos futuristas.

## Carros personalizáveis
Monster Trucks, SUVs aventura e elétricos futuristas: pintura metálica vibrante,
pneus grandes com cravos, suspensão visível, olhos/sorriso; personalização de
**cor, adesivo** (estrela/coração/raio/arco-íris) **e rodas** — tudo desbloqueado,
sem moeda paga.

## Configs URP por plataforma (referência dos presets jogáveis)
| Parâmetro | Ultra (PC) | Alto (PC) | Balanced (Mobile) | Performance (Mobile) |
|---|---|---|---|---|
| HDR | Sim | Sim | Não | Não |
| MSAA | 4x | 2x | 2x | Desligado |
| Render Scale | 1.0 | 1.0 | 0.85 | 0.7 |
| Sombras | 2048, cascatas | 1024 | 1024, 1 cascata | Desligadas |
| SSAO / Bloom | Sim/Sim | Não/Sim | Não/Leve | Não/Não |
| Partículas | 100% | 75% | 50% | 30% |
| FPS alvo | Monitor | Monitor | 60 | 60 |
| Texturas | Full | Full | ASTC/ETC2 | ASTC/ETC2 + LOD agressivo |

Mobile: baked lighting sempre que possível, LODs agressivos e compressão
ASTC/ETC2 para não sobreaquecer. iOS exige build em macOS/Xcode (documentado,
não gerado neste ambiente); Android/PC saem daqui.

## Testes de validação (equivalente já aplicado no Godot)
- Cena BeachHighway com pista, `centerOfMass` baixo e física interpolada
  (`RigidbodyInterpolation.Interpolate`) — no Godot: roll limitado + CG baixo.
- InputManager ligado aos botões mobile grandes nos cantos inferiores.
- QualityManager alternando os 4 presets em tempo real (botão na garagem).
- Trigger de bolhas chamando `ActivateBubbleBoost()` com feedback visual
  (bolha protetora + confetes) — validado no screenshot do Passeio Livre.

## Privacidade infantil
COPPA/GDPR-K/LGPD: nenhum dado pessoal de criança, sem conta, sem chat, sem
anúncios, sem compras. Save 100% local; nuvem futura só via conta dos pais
(Play Games/Game Center) com consentimento. Área dos Pais protegida por conta
de matemática controla inclinação, qualidade e apagar progresso.

## Equivalência de engines
| Sistema | Unity URP | Godot (jogável) | Unreal 5 | Web |
|---|---|---|---|---|
| Qualidade | QualityManager + URP assets | scripts/quality_manager.gd | Scalability/QualityManager | seletor Three.js |
| Carro | KidsCarController (Rigidbody) | scripts/kids_car_controller.gd | Chaos Vehicle assistido | física arcade JS |
| Entrada | InputManager (Input System) | scripts/input_manager.gd | Enhanced Input | teclado/toque/gamepad |
| Save | SaveSystem JSON local | ConfigFile user:// | SaveGame | localStorage |
| Visual | URP + baked lighting | Compatibility/OpenGL | Lumen/Nanite (PC) | Three.js WebGL |
