#NoEnv
#SingleInstance Force
#UseHook
SetCapsLockState, AlwaysOff
SetStoreCapsLockMode, Off

; ------------------------------------------------------------
; DEBUG = true -> every press is written to the log next to the script
; TODO: set DEBUG := false (and drop layout_debug_temp.ahk) once the
;       missed-switch issue is diagnosed
; ------------------------------------------------------------
global DEBUG := true
global LOG_FILE := A_ScriptDir "\layout_change_capslock_2_shift_alt.log"
global gBefore, gExe, gMods, gSince

; CapsLock -> switch input profile with Win+Space
*CapsLock::
    gSince  := A_TimeSincePriorHotkey
    gMods   := ModsState()
    gBefore := GetLayout()
    WinGet, gExe, ProcessName, A

    ; Use the Windows input-profile switcher.
    SendInput, #{Space}

    if (DEBUG)
        SetTimer, CheckLayout, -300

    ; block auto-repeat while CapsLock is held (otherwise double toggle)
    KeyWait, CapsLock
return

; Shift+CapsLock -> real Caps Lock toggle
+CapsLock::
    if GetKeyState("CapsLock", "T")
        SetCapsLockState, AlwaysOff
    else
        SetCapsLockState, AlwaysOn
    if (DEBUG) {
        WinGet, exe, ProcessName, A
        Log("SHIFT+CAPS  caps=" GetKeyState("CapsLock", "T") "  exe=" exe)
    }
    KeyWait, CapsLock
return

CheckLayout:
    after := GetLayout()
    status := (after = gBefore) ? "MISS" : "ok  "
    Log(status "  " gBefore " -> " after "  mods=[" gMods "]  sincePrev=" gSince "ms  exe=" gExe)
return

GetLayout() {
    WinGet, hwnd, ID, A
    tid := DllCall("GetWindowThreadProcessId", "Ptr", hwnd, "Ptr", 0, "UInt")
    hkl := DllCall("GetKeyboardLayout", "UInt", tid, "Ptr")
    return Format("{:04X}", hkl & 0xFFFF)
}

ModsState() {
    s := ""
    for _, k in ["LShift", "RShift", "LCtrl", "RCtrl", "LAlt", "RAlt", "LWin", "RWin"]
        if GetKeyState(k, "P")
            s .= k " "
    return RTrim(s)
}

Log(msg) {
    FormatTime, t, , HH:mm:ss
    FileAppend, % t "." A_MSec "  " msg "`n", %LOG_FILE%, UTF-8
}
