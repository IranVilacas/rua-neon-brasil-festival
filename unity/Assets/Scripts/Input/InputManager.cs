// InputManager.cs — Entrada unificada: teclado, gamepad, botões de toque
// grandes nos cantos inferiores e inclinação (giroscópio) opcional.
using UnityEngine;
using UnityEngine.InputSystem;

public class InputManager : MonoBehaviour
{
    public static InputManager Instance { get; private set; }
    public float Throttle { get; private set; }   // 0..1
    public float Brake { get; private set; }      // 0..1
    public float Steer { get; private set; }      // -1 esquerda .. +1 direita
    public bool Turbo { get; private set; }
    public bool HornPressed { get; private set; }
    [Tooltip("Virar o celular como volante (Área dos Pais pode desligar)")]
    public bool tiltSteering = true;

    // Botões mobile (UI) escrevem aqui via EventTrigger PointerDown/Up.
    float touchThrottle, touchBrake, touchSteer; bool touchTurbo;
    public void SetTouchThrottle(bool on) => touchThrottle = on ? 1f : 0f;
    public void SetTouchBrake(bool on) => touchBrake = on ? 1f : 0f;
    public void SetTouchSteer(float v) => touchSteer = v;
    public void SetTouchTurbo(bool on) => touchTurbo = on;
    public void PressHorn() => HornPressed = true;

    void Awake() { Instance = this; }

    void Update()
    {
        HornPressed = false;
        var kb = Keyboard.current; var gp = Gamepad.current;
        Throttle = touchThrottle; Brake = touchBrake; Steer = touchSteer; Turbo = touchTurbo;
        if (kb != null)
        {
            if (kb.wKey.isPressed || kb.upArrowKey.isPressed) Throttle = 1f;
            if (kb.sKey.isPressed || kb.downArrowKey.isPressed) Brake = 1f;
            if (kb.aKey.isPressed || kb.leftArrowKey.isPressed) Steer = -1f;
            if (kb.dKey.isPressed || kb.rightArrowKey.isPressed) Steer = 1f;
            Turbo |= kb.shiftKey.isPressed || kb.spaceKey.isPressed;
            HornPressed |= kb.hKey.wasPressedThisFrame;
        }
        if (gp != null)
        {
            Steer = Mathf.Abs(gp.leftStick.x.ReadValue()) > 0.15f ? gp.leftStick.x.ReadValue() : Steer;
            Throttle = Mathf.Max(Throttle, gp.rightTrigger.ReadValue());
            Brake = Mathf.Max(Brake, gp.leftTrigger.ReadValue());
            Turbo |= gp.buttonSouth.isPressed;
            HornPressed |= gp.buttonNorth.wasPressedThisFrame;
        }
        if (tiltSteering && Application.isMobilePlatform && Mathf.Abs(Steer) < 0.05f)
            Steer = Mathf.Clamp(-Input.acceleration.x * 1.6f, -1f, 1f);
    }
}
