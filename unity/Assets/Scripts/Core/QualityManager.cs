// QualityManager.cs — Presets URP adaptativos (PC Ultra/Alto, Mobile Balanced/Performance).
// Referência dos presets do jogo jogável (Godot scripts/quality_manager.gd).
using UnityEngine;
using UnityEngine.Rendering;
using UnityEngine.Rendering.Universal;

public enum QualityPreset { UltraPC, HighPC, BalancedMobile, PerformanceMobile }

public class QualityManager : MonoBehaviour
{
    public static QualityManager Instance { get; private set; }
    [Header("Assets URP por preset (arrastar no Inspector)")]
    public UniversalRenderPipelineAsset ultraPC;        // HDR, MSAA 4x, sombras 2048, SSAO, Bloom
    public UniversalRenderPipelineAsset highPC;         // HDR, MSAA 2x, sombras 1024, Bloom
    public UniversalRenderPipelineAsset balancedMobile; // sem HDR, MSAA 2x, sombras 1024, renderScale 0.85
    public UniversalRenderPipelineAsset performanceMobile; // sem HDR/MSAA/sombras, renderScale 0.7, 60 FPS
    public QualityPreset Current { get; private set; }

    void Awake()
    {
        if (Instance != null) { Destroy(gameObject); return; }
        Instance = this; DontDestroyOnLoad(gameObject);
        // Padrão por plataforma: mobile nasce em Balanced (alvo 60 FPS estáveis).
        Apply(Application.isMobilePlatform ? QualityPreset.BalancedMobile : QualityPreset.HighPC);
    }

    public void Apply(QualityPreset preset)
    {
        Current = preset;
        GraphicsSettings.defaultRenderPipeline = preset switch
        {
            QualityPreset.UltraPC => ultraPC,
            QualityPreset.HighPC => highPC,
            QualityPreset.BalancedMobile => balancedMobile,
            _ => performanceMobile,
        };
        // Mobile: mira 60 FPS e evita aquecimento; PC: sem teto (VSync do monitor).
        Application.targetFrameRate = Application.isMobilePlatform ? 60 : -1;
        QualitySettings.vSyncCount = Application.isMobilePlatform ? 0 : 1;
        PlayerPrefs.SetInt("quality_preset", (int)preset);
    }

    public void Cycle() => Apply((QualityPreset)(((int)Current + 1) % 4));
}
