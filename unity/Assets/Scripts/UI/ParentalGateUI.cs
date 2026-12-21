// ParentalGateUI.cs — Área dos Pais com conta de matemática.
// O jogo não tem compras/anúncios/chat; aqui ficam só ajustes e apagar save.
// Conformidade: COPPA/GDPR-K/LGPD — nenhum dado pessoal de criança é coletado.
using TMPro;
using UnityEngine;

public class ParentalGateUI : MonoBehaviour
{
    public GameObject panel;
    public TMP_Text questionLabel, feedbackLabel;
    public TMP_InputField answerInput;
    int answer;

    public void Open()
    {
        int a = Random.Range(6, 15), b = Random.Range(5, 13);
        answer = a + b;
        questionLabel.text = $"Para entrar, um adulto resolve: quanto é {a} + {b}?";
        feedbackLabel.text = "";
        answerInput.text = "";
        panel.SetActive(true);
    }

    public void Confirm()
    {
        feedbackLabel.text = answerInput.text.Trim() == answer.ToString()
            ? "Bem-vindo! Ajustes liberados abaixo."
            : "Ops, tente de novo.";
    }

    public void ToggleTilt()
    {
        var d = SaveSystem.Load(); d.tiltSteering = !d.tiltSteering; SaveSystem.Save(d);
        if (InputManager.Instance) InputManager.Instance.tiltSteering = d.tiltSteering;
    }
    public void ResetProgress() => SaveSystem.Reset();
    public void Close() => panel.SetActive(false);
}
