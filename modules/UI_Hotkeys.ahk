; === Hotkeys_UI.ahk ===

IsCyr2LatActive() {
    global currentMode
    return (!A_IsSuspended && currentMode = "cyr2lat")
}

CommitBuffer() {
    global ih, wordBuffer
    if (IsCyr2LatActive() && ih.InProgress && wordBuffer != "") {
        ih.Stop()
        Sleep(30)
    }
}

ShowHint(text, duration := 1500) {
    ToolTip(text)
    SetTimer(() => ToolTip(), -duration)
}

#SuspendExempt

F12:: {
    global ih
    CommitBuffer()
    Suspend(-1)
    ClearWordState()
    UpdateTrayIcon()

    if (A_IsSuspended) {
        ih.Stop()
        ShowHint("Конвертация ВЫКЛЮЧЕНА")
    } else {
        if (IsCyr2LatActive())
            ih.Start()
        ShowHint("Конвертация ВКЛЮЧЕНА")
    }
}

^+!F12:: {
    CommitBuffer()
    nextMode := (currentMode = "cyr2lat") ? "hotstrings" : (currentMode = "hotstrings") ? "lat2lat" : "cyr2lat"
    SetMode(nextMode)
}

!F12:: ShowSelectionTranslation()          ; Показать перевод в окне (Alt + F12)
+F12:: ConvertSelection(false)              ; Заменить выделение на перевод (Shift + F12)
^F12:: ConvertSelection(true)               ; Вставить перевод после оригинала (Ctrl + F12)
^+F12:: ConvertSelection(true, true, true)  ; Перевести всё поле и отправить (Ctrl + Shift + F12)

#SuspendExempt False

ConvertSelection(appendMode := false, selectAll := false, autoSend := false) {
    if (selectAll) {
        Send("^a")
        Sleep(30)
    }

    selectedText := UIAHelper.GetSelectedText()
    if (selectedText = "")
        return

    convertedText := ConvertBycurrentMode(selectedText)
    if (convertedText == selectedText) {
        if (autoSend)
            Send("{Enter}")
        return
    }

    if (IsCyr2LatActive())
        ResetBuffer()

    finalText := appendMode ? (selectedText . "`n`n" . convertedText) : convertedText
    UIAHelper.ReplaceSelectedText(selectedText, finalText, autoSend)
}

ShowSelectionTranslation() {
    static TranslationPopup := ""

    selectedText := UIAHelper.GetSelectedText()
    if (selectedText = "") {
        ShowHint("Не удалось получить выделенный текст")
        return
    }

    convertedText := ConvertBycurrentMode(selectedText)

    if (TranslationPopup != "") {
        try TranslationPopup.Destroy()
    }

    popup := Gui("+AlwaysOnTop -MinimizeBox -MaximizeBox", "Перевод")
    popup.SetFont("s10", "Segoe UI")
    popup.Add("Edit", "w640 r16 ReadOnly Multi", convertedText)
    closeButton := popup.Add("Button", "xm w100", "Закрыть")
    closeButton.OnEvent("Click", (*) => popup.Destroy())
    popup.OnEvent("Escape", (*) => popup.Destroy())
    popup.OnEvent("Close", (*) => popup.Destroy())
    TranslationPopup := popup
    popup.Show("AutoSize Center")
    closeButton.Focus()
}



