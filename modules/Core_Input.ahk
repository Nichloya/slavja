; === Input.ahk ===
wordBuffer := ""
endChar := ""
cancelInput := false
shiftEnterPressed := false
previewMap := Map()
previewMaxLen := 0

ih := InputHook("VI")
ih.MinSendLevel := 1
ih.KeyOpt("{Space}{Tab}{Enter}", "E")
ih.OnChar := OnHookChar
ih.OnEnd := ProcessWord

OnHookChar(ih, char) {
    global wordBuffer, endChar, previewMap, previewMaxLen

    if (InStr(".,!?:;()", char)) {
        endChar := char
        ih.Stop()
        return
    }

    wordBuffer .= char

    if (IsCyr2LatActive() && previewMaxLen > 0) {
        bufLen := StrLen(wordBuffer)
        checkLen := Min(bufLen, previewMaxLen)

        while (checkLen >= 1) {
            tail := SubStr(wordBuffer, bufLen - checkLen + 1)
            if (previewMap.Has(tail)) {
                replacement := previewMap[tail]
                wordBuffer := SubStr(wordBuffer, 1, bufLen - checkLen) . replacement
                SendLevel(0)
                Send("{Backspace " checkLen "}")
                SendText(replacement)
                UIAHelper.ShowMethodTip("Клавиатура (предпросмотр)")
                break
            }
            checkLen--
        }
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

; === РЕГИСТРАЦИЯ ХОТСТРИНГОВ И ПРЕДПРОСМОТРА ===
InitHotstrings() {
    BuildPreviewMap()

    HotIf (*) => (!A_IsSuspended && currentMode = "hotstrings")
    SetupPreviewHotstrings()

    HotIf (*) => (!A_IsSuspended && currentMode = "lat2lat")
    SetupLat2LatHotstrings()

    HotIf()
}

GetPreviewPairs() {
    return [
        ; Диграфы (2 символа)
        ["ћщ", "ђ"], ["нй", "њ"], ["лй", "љ"],
        ["аь", "ӑ"], ["оь", "ъ"], ["еь", "ѐ"], ["ьь", "ѐ"],
        ; Одиночные буквы (1 символ)
        ["щ", "ћ"], ["й", "ј"], ["э", "ѣ"], ["ю", "ѫ"], ["я", "ѧ"]
    ]
}

BuildPreviewMap() {
    global previewMap, previewMaxLen
    previewMap := Map()
    previewMap.CaseSense := "On"
    previewMaxLen := 0

    for pair in GetPreviewPairs() {
        for v in GetCaseVariants(pair[1], pair[2]) {
            previewMap[v[1]] := v[2]
            if (StrLen(v[1]) > previewMaxLen)
                previewMaxLen := StrLen(v[1])
        }
    }
}

SetupPreviewHotstrings() {
    for pair in GetPreviewPairs() {
        for v in GetCaseVariants(pair[1], pair[2])
            Hotstring(":*?C:" v[1], v[2])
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
