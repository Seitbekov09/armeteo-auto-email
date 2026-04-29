; armeteo_send.ahk
; Mozilla Firefox-тагы дайын хатты автоматты жіберу
; AutoHotkey v1.1

#SingleInstance Force
#NoEnv
SetWorkingDir %A_ScriptDir%

; Firefox терезесін іздеу ("Жаңа хат" немесе "Новое письмо" тақырыбымен)
mailWindow := ""
if WinExist("Жаңа хат")
    mailWindow := "Жаңа хат"
else if WinExist("Новое письмо")
    mailWindow := "Новое письмо"
else if WinExist("ahk_exe firefox.exe")
    mailWindow := "ahk_exe firefox.exe"

if (mailWindow = "")
{
    MsgBox 48, Ескерту, Mozilla Firefox ашылмаған немесе хат жазу терезесі табылмады!`n`nМозилла браузерінде mail.ru-да хатты алдын-ала дайындап қойыңыз.
    ExitApp
}

; Firefox терезесін алдыңғы планға шығару
WinActivate, %mailWindow%
WinWaitActive, %mailWindow%,, 5
Sleep, 800

; Ctrl+Enter — mail.ru хат жіберу пернелер тіркесімі
Send, ^{Enter}
Sleep, 2500

; Тексеру: хат жіберілді ме (терезе атауы өзгерді ме)
stillCompose := WinExist("Жаңа хат") || WinExist("Новое письмо")

if !stillCompose
{
    TrayTip, ARMETEO Email, Хат сәтті жіберілді! %A_Hour%:%A_Min%, 5, 1
}
else
{
    ; Ctrl+Enter жұмыс істемесе — "Жіберу" батырмасын іздеп басу
    WinActivate, %mailWindow%
    Sleep, 500

    ; Tab пернесімен "Жіберу" батырмасына бару және Enter басу
    Send, {Tab}
    Sleep, 200
    Send, {Tab}
    Sleep, 200
    Send, {Enter}
    Sleep, 2000

    TrayTip, ARMETEO Email, Хат жіберілуге тырысылды — тексеріңіз!, 8, 2
}
