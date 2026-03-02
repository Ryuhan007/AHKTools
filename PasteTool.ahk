#Requires AutoHotkey v2.0
#SingleInstance Force

toastMs := 900
typeDelay := 2          ; 너무 빠르면 누락될 수 있어서 1~5 정도 추천
chunkSize := 400        ; 한 번에 너무 길면 쪼개서 입력

; 트레이
A_TrayMenu.Delete()
A_TrayMenu.Add("Exit (Ctrl+F12)", (*) => ExitApp())
A_TrayMenu.Tip := "MCP Paste Helper (ON) - F12 Type Clipboard / Ctrl+F12 Exit"

; 상주 GUI
g := Gui("+AlwaysOnTop +ToolWindow -Caption +Border")
g.SetFont("s10", "Segoe UI")
g.AddText("w260 Center", "🟢 MCP Paste Helper ON`nF12: TYPE Clipboard  |  Ctrl+F12: Exit")
x := A_ScreenWidth - 280, y := 20
g.Show("x" x " y" y " w260 h52 NoActivate")

Toast("ON: F12=타이핑 입력 / Ctrl+F12=종료", toastMs)

F12::TypeClipboard()
^F12::ExitNow()

TypeClipboard() {
    global toastMs, typeDelay, chunkSize

    txt := A_Clipboard
    if (txt = "") {
        Toast("클립보드가 비어있어요.", toastMs)
        return
    }

    ; 줄바꿈 통일(필요시)
    txt := StrReplace(txt, "`r`n", "`n")

    Toast("입력(타이핑) 시작…", 400)

    ; 너무 긴 텍스트는 쪼개서 SendText
    i := 1
    len := StrLen(txt)
    while (i <= len) {
        part := SubStr(txt, i, chunkSize)
        SendText(part)
        Sleep(typeDelay)
        i += chunkSize
    }

    Toast("입력 완료", 500)
}

ExitNow() {
    Toast("OFF", 500)
    Sleep(150)
    ExitApp()
}

Toast(msg, ms := 800) {
    ToolTip(msg)
    SetTimer(() => ToolTip(), -ms)
}