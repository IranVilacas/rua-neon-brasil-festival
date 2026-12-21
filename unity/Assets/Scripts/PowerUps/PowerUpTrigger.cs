// PowerUpTrigger.cs — Moeda, bolha de sabão, mola e ímã de moedas.
// Feedback visual imediato: confetes + som alegre, sem punição.
using UnityEngine;

public enum PowerUpKind { Coin, Bubble, Spring, Magnet }

public class PowerUpTrigger : MonoBehaviour
{
    public PowerUpKind kind;
    public AudioClip collectSound;
    bool taken;
    Vector3 home;

    void Awake() => home = transform.position;
    void Update()
    {
        transform.Rotate(0f, 140f * Time.deltaTime, 0f);
        transform.position = home + Vector3.up * Mathf.Sin(Time.time * 2.4f) * 0.22f;
        // Ímã de moedas: moedas voam até o carro.
        if (kind == PowerUpKind.Coin && !taken)
        {
            var car = FindFirstObjectByType<KidsCarController>();
            if (car != null && car.MagnetActive &&
                Vector3.Distance(transform.position, car.transform.position) < 20f)
                home = Vector3.MoveTowards(home, car.transform.position + Vector3.up * 1.2f,
                    26f * Time.deltaTime);
        }
    }

    void OnTriggerEnter(Collider other)
    {
        if (taken || !other.TryGetComponent<KidsCarController>(out var car)) return;
        taken = true;
        switch (kind)
        {
            case PowerUpKind.Coin: GameState.AddCoin(); break;
            case PowerUpKind.Bubble: car.ActivateBubbleBoost(); break; // valida feedback visual
            case PowerUpKind.Spring: car.SpringJump(); break;
            case PowerUpKind.Magnet: car.ActivateMagnet(); break;
        }
        if (collectSound) AudioSource.PlayClipAtPoint(collectSound, transform.position);
        gameObject.SetActive(false);
    }
}

public static class GameState
{
    public static int Coins { get; private set; }
    public static void AddCoin() { Coins++; var d = SaveSystem.Load(); d.coinsTotal++; SaveSystem.Save(d); }
}
