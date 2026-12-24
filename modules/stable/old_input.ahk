; === Input.ahk ===
wordBuffer := ""
endChar := ""
cancelInput := false
shiftEnterPressed := false

ih := InputHook("VI")
ih.MinSendLevel := 1
ih.KeyOpt("{Space}{Tab}{Enter}", "E")
ih.OnChar := OnHookChar
ih.OnEnd := ProcessWord

OnHookChar(ih, char) {
    global wordBuffer, endChar
    if (InStr(".,!?:;()", char)) {
        endChar := char
        ih.Stop()
    } else {
        wordBuffer .= char
    }
}

ClearWordState() {
    global wordBuffer, endChar
    wordBuffer := ""
    endChar := ""
}

ResetProcessFlags() {
    global cancelInput, shiftEnterPressed
    ClearWordState()
    cancelInput := false
    shiftEnterPressed := false
}

ResetBuffer() {
    global cancelInput := true
    ClearWordState()
    UIAHelper.ResetCache()
    ih.Stop()
}

; === БЛОК УПРАВЛЕНИЯ, BACKSPACE И АВТОСБРОСА ===
#HotIf (IsCyr2LatActive())
~LButton:: UIAHelper.ResetCache()

~Backspace:: {
    global wordBuffer
    if (StrLen(wordBuffer) > 0)
        wordBuffer := SubStr(wordBuffer, 1, -1)
}

~!Tab::
~LAlt::
~^a::
~^x::
~^v::
~^z::
~^Backspace::
~Down::
~Home::
~End:: ResetBuffer()

#HotIf (ih.InProgress && wordBuffer != "" && !A_IsSuspended)
Esc:: ResetBuffer()
Enter:: ih.Stop()
+Enter:: {
    global shiftEnterPressed := true
    ih.Stop()
}

#HotIf (ih.InProgress && wordBuffer == "" && !A_IsSuspended)
+Enter:: {
    ResetBuffer()
    Send("+{Enter}")
}
#HotIf

; === РЕГИСТРАЦИЯ ХОТСТРИНГОВ ===
InitHotstrings() {
    HotIf (*) => (!A_IsSuspended && (currentMode = "cyr2lat" || currentMode = "hotstrings"))
    SetupPreviewHotstrings()

    HotIf (*) => (!A_IsSuspended && currentMode = "lat2lat")
    SetupLat2LatHotstrings()

    HotIf()
}

SetupPreviewHotstrings() {
    pairs := [
        ; Диграфы (2 символа)
        ["щщ", "ђ"], ["нй", "њ"], ["лй", "љ"],
        ["аь", "ӑ"], ["оь", "ъ"], ["еь", "ѐ"], ["ьь", "ѐ"],
        ; Одиночные буквы (1 символ)
        ["щ", "ћ"], ["й", "ј"], ["э", "ѣ"], ["ю", "ѫ"], ["я", "ѧ"]
    ]

    for pair in pairs {
        src := pair[1], dst := pair[2]
        len := StrLen(src)

        for v in GetCaseVariants(src, dst)
            Hotstring(":*?CXB0:" v[1], ((cnt, ch, *) => ApplyPreview(cnt, ch)).Bind(len, v[2]))
    }
}

SetupLat2LatHotstrings() {
    latPairs := [
        ["c'", "ć"],
        ["s'", "š"],
        ["z'", "ž"]
    ]

    for pair in latPairs {
        for v in GetCaseVariants(pair[1], pair[2])
            Hotstring(":*?C:" v[1], v[2])
    }
}

ApplyPreview(charsToRemove, previewChar) {
    global wordBuffer
    SendLevel(0)
    Send("{Backspace " charsToRemove "}")
    if (IsCyr2LatActive() && StrLen(wordBuffer) >= charsToRemove) {
        wordBuffer := SubStr(wordBuffer, 1, -charsToRemove) . previewChar
    }
    SendText(previewChar)
}

ProcessWord(ih) {
    global wordBuffer, endChar, cancelInput, Cyr2Lat_Map, Cyr2Lat_MaxLen, shiftEnterPressed

    if (A_IsSuspended) {
        ResetProcessFlags()
        return
    }

    if (!cancelInput && wordBuffer != "") {
        word := wordBuffer
        endKey := ih.EndKey
        newWord := TranslateText(word, Cyr2Lat_Map, Cyr2Lat_MaxLen)
        
        tailChar := (endKey == "Space") ? " " : (endKey == "Tab") ? "`t" : endChar

        if (newWord != word) {
            screenWord := word . tailChar
            finalText := newWord . tailChar
            UIAHelper.ReplaceTail(StrLen(screenWord), finalText, screenWord)
        }
    }

    if (shiftEnterPressed)
        Send("+{Enter}")
    
    ResetProcessFlags()
    if (IsCyr2LatActive())
        ih.Start()
}
