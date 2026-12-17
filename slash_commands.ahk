#NoEnv  ; Recommended for performance and compatibility with future AutoHotkey releases.
#SingleInstance Force  ; Allows only one instance of the script to run.
SendMode Input  ; Recommended for new scripts due to its superior speed and reliability.

; Ctrl+Alt+M -> type "/model"
^!m::
    TypeSlashCommand("/model")
return

; Ctrl+Alt+U -> type "/usage"
^!u::
    TypeSlashCommand("/usage")
return

; Ctrl+Alt+Y -> type "/status"
^!y::
    TypeSlashCommand("/status")
return

TypeSlashCommand(text) {
    if !WinActive("ahk_exe Code.exe") {
        SendInput, {Text}%text%
        return
    }

    clipboardBackup := ClipboardAll
    Clipboard := text
    ClipWait, 0.2
    SendInput, ^v
    Clipboard := clipboardBackup
    VarSetCapacity(clipboardBackup, 0)
}
