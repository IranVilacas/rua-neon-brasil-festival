// SaveSystem.cs — Save local em JSON (Application.persistentDataPath).
// Sem conta, sem dados pessoais de criança. Nuvem futura: sincronizar o
// mesmo JSON via conta dos pais (Play Games/Game Center) com consentimento.
using System;
using System.IO;
using UnityEngine;

[Serializable]
public class KidsSaveData
{
    public int coinsTotal;
    public int qualityPreset = 2;
    public bool steeringAssist = true;
    public bool tiltSteering = true;
    public int trackIndex;      // 0 Praia, 1 Floresta, 2 Cidade do Futuro
    public int carIndex;
    public int paintIndex = -1; // -1 = cor original
    public int stickerIndex;    // estrela/coração/raio/arco-íris
    public int wheelIndex = 1;
}

public static class SaveSystem
{
    static string Path => System.IO.Path.Combine(Application.persistentDataPath, "rua_neon_kids_save.json");
    public static KidsSaveData Load()
    {
        try { if (File.Exists(Path)) return JsonUtility.FromJson<KidsSaveData>(File.ReadAllText(Path)); }
        catch (Exception e) { Debug.LogWarning($"Save ilegível, recomeçando: {e.Message}"); }
        return new KidsSaveData();
    }
    public static void Save(KidsSaveData data) => File.WriteAllText(Path, JsonUtility.ToJson(data, true));
    public static void Reset() { if (File.Exists(Path)) File.Delete(Path); }
}
