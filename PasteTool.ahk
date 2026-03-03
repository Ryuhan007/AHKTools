#Requires AutoHotkey v2.0
#SingleInstance Force

; ===== 설정 =====
toastMs := 900
typeDelay := 2
chunkSize := 400

; 위치 저장 파일
iniPath := A_ScriptDir "\PasteTool.ini"
iniSection := "HUD"

; 트레이
A_TrayMenu.Delete()
A_TrayMenu.Add("Exit (Ctrl+F12)", (*) => ExitApp())
A_TrayMenu.Tip := "MCP Paste Helper (ON) - F12 Type Clipboard / Ctrl+F12 Exit"

; ===== 상주 GUI =====
g := Gui("+AlwaysOnTop +ToolWindow -Caption +Border")
g.SetFont("s10", "Segoe UI")
g.AddText("w280 Center", "🟢 MCP Paste Helper ON`nF12: TYPE Clipboard  |  Ctrl+F12: Exit`n(드래그로 이동)")

; 저장된 위치 읽기 (없으면 중앙 상단)
x := IniRead(iniPath, iniSection, "x", "")
y := IniRead(iniPath, iniSection, "y", "")
if (x = "" || y = "") {
    x := (A_ScreenWidth - 300) // 2
    y := 20
}

g.Show("x" x " y" y " w280 h70 NoActivate")

; ✅ GUI 드래그 이동: WM_LBUTTONDOWN 메시지로 처리
OnMessage(0x201, WM_LBUTTONDOWN)  ; 0x201 = WM_LBUTTONDOWN

Toast("ON: F12=타이핑 입력 / Ctrl+F12=종료", toastMs)

; ===== 핫키 =====
F12::TypeClipboard()
^F12::ExitNow()

TypeClipboard() {
    global toastMs, typeDelay, chunkSize
    txt := A_Clipboard
    if (txt = "") {
        Toast("클립보드가 비어있어요.", toastMs)
        return
    }

    txt := StrReplace(txt, "`r`n", "`n")

    Toast("입력(타이핑) 시작…", 400)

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
    global g, iniPath, iniSection
    SaveHudPos(g)
    Toast("OFF", 500)
    Sleep(150)
    ExitApp()
}

Toast(msg, ms := 800) {
    ToolTip(msg)
    SetTimer(() => ToolTip(), -ms)
}

; ✅ 마우스 다운 메시지 핸들러
WM_LBUTTONDOWN(wParam, lParam, msg, hwnd) {
    global g
    if (hwnd != g.Hwnd)
        return

    ; 창을 캡션 드래그처럼 이동
    PostMessage(0xA1, 2, 0, , "ahk_id " g.Hwnd) ; WM_NCLBUTTONDOWN(0xA1), HTCAPTION(2)

    ; 드래그 끝난 뒤 위치 저장 (약간 딜레이)
    SetTimer(() => SaveHudPos(g), -150)
}

SaveHudPos(guiObj) {
    global iniPath, iniSection
    try {
        WinGetPos(&x, &y, &w, &h, "ahk_id " guiObj.Hwnd)
        IniWrite(x, iniPath, iniSection, "x")
        IniWrite(y, iniPath, iniSection, "y")
    }
}