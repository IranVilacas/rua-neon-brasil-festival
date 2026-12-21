// KidsCarController.cs — Monster Truck/SUV infantil: centro de gravidade
// baixo (nunca capota), assistência de direção, travagem inteligente,
// turbo arco-íris, saltos com confetes e colisões macias sem danos.
using UnityEngine;

[RequireComponent(typeof(Rigidbody))]
public class KidsCarController : MonoBehaviour
{
    [Header("Desempenho amigável")]
    public float topSpeed = 26f;          // m/s (~94 km/h visual, sensação rápida e segura)
    public float acceleration = 14f;
    public float turnSpeed = 1.5f;
    [Header("Assistências (Área dos Pais)")]
    public bool steeringAssist = true;
    public bool smartBraking = true;
    [Header("Referências")]
    public Transform[] wheelVisuals;      // rodas grandes com cravos
    public ParticleSystem rainbowTrail;   // turbo arco-íris
    public ParticleSystem confetti;       // saltos/coletas
    public GameObject bubbleShield;       // bolha de sabão protetora
    public AudioSource horn;              // buzina do Passeio Livre

    Rigidbody rb; float bubbleTimer, magnetTimer;
    public bool MagnetActive => magnetTimer > 0f;

    void Awake()
    {
        rb = GetComponent<Rigidbody>();
        // Física interpolada + centro de gravidade BAIXO: visual alto de
        // Monster Truck, mas sem capotar nunca.
        rb.interpolation = RigidbodyInterpolation.Interpolate;
        rb.centerOfMass = new Vector3(0f, -0.55f, 0f);
        rb.constraints = RigidbodyConstraints.FreezeRotationX | RigidbodyConstraints.FreezeRotationZ;
    }

    void FixedUpdate()
    {
        var input = InputManager.Instance; if (input == null) return;
        float speed = Vector3.Dot(rb.linearVelocity, transform.forward);
        float steer = input.Steer;
        if (steeringAssist) steer = AssistSteer(steer);
        float brake = input.Brake;
        if (smartBraking) brake = Mathf.Max(brake, SmartBrake(speed));
        if (input.Throttle > 0f && speed < topSpeed)
            rb.AddForce(transform.forward * acceleration * input.Throttle, ForceMode.Acceleration);
        if (brake > 0f && speed > 0.5f)
            rb.AddForce(-transform.forward * 18f * brake, ForceMode.Acceleration);
        if (Mathf.Abs(speed) > 0.6f)
            rb.MoveRotation(rb.rotation * Quaternion.Euler(0f,
                steer * turnSpeed * Mathf.Sign(speed) * Time.fixedDeltaTime * Mathf.Rad2Deg * 0.9f, 0f));
        // Aderência lateral alta = sem derrapagem assustadora.
        Vector3 lateral = transform.right * Vector3.Dot(rb.linearVelocity, transform.right);
        rb.linearVelocity -= lateral * Mathf.Clamp(6f * Time.fixedDeltaTime, 0f, 1f);
        bool turbo = input.Turbo && input.Throttle > 0.1f;
        if (turbo) rb.AddForce(transform.forward * 10f, ForceMode.Acceleration);
        if (rainbowTrail != null && rainbowTrail.isEmitting != turbo)
            { if (turbo) rainbowTrail.Play(); else rainbowTrail.Stop(); }
        bubbleTimer -= Time.fixedDeltaTime; magnetTimer -= Time.fixedDeltaTime;
        if (bubbleShield != null) bubbleShield.SetActive(bubbleTimer > 0f);
        foreach (var w in wheelVisuals) if (w) w.Rotate(speed / 0.7f * Time.fixedDeltaTime * Mathf.Rad2Deg, 0, 0);
    }

    // Assistência: mistura a direção da criança com a tangente da pista
    // (spline/waypoints da cena, ex.: BeachHighway) e o centro da pista.
    float AssistSteer(float playerSteer)
    {
        Vector3 trackForward = TrackSpline.ForwardAt(transform.position, out float lateralError);
        float desired = Vector3.SignedAngle(transform.forward, trackForward, Vector3.up) / 45f;
        desired -= Mathf.Clamp(lateralError * 0.05f, -0.4f, 0.4f);
        float auto = Mathf.Clamp(desired, -1f, 1f);
        return Mathf.Abs(playerSteer) < 0.05f ? auto
            : Mathf.Clamp(playerSteer * 0.72f + auto * 0.38f, -1f, 1f);
    }

    // Travagem inteligente: freia sozinho antes de curva fechada.
    float SmartBrake(float speed)
    {
        float bend = TrackSpline.BendAhead(transform.position, 35f); // radianos
        float safe = Mathf.Clamp(24f - bend * 30f, 9f, 24f);
        return speed <= safe ? 0f : Mathf.Clamp((speed - safe) / 12f, 0f, 1f);
    }

    // Power-ups (chamados pelo PowerUpTrigger).
    public void ActivateBubbleBoost() { bubbleTimer = 12f; confetti?.Play(); }
    public void ActivateMagnet() { magnetTimer = 14f; confetti?.Play(); }
    public void SpringJump(float force = 9f)
    {
        rb.linearVelocity = new Vector3(rb.linearVelocity.x, force, rb.linearVelocity.z);
        confetti?.Play(); // salto alegre, aterrissagem sem dano
    }
    public void Honk() { if (horn) horn.Play(); confetti?.Play(); }

    void OnCollisionEnter(Collision c)
    {
        // Colisão macia: empurrãozinho elástico, sem dano nem tela de derrota.
        Vector3 away = (transform.position - c.contacts[0].point); away.y = 0f;
        rb.linearVelocity = rb.linearVelocity * 0.82f + away.normalized * 3.2f;
    }
}

// Stub da spline da pista (substituir por Spline do Unity Splines package).
public static class TrackSpline
{
    public static Vector3 ForwardAt(Vector3 pos, out float lateralError)
    { lateralError = 0f; return Vector3.forward; }
    public static float BendAhead(Vector3 pos, float distance) => 0f;
}
