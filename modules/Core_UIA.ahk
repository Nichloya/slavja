#include lib/UIA.ahk

class UIAHelper {
    static cachedEl := ""
    static cachedHwnd := 0
    static ExcludeUIAWrite := ["thorium.exe"]
    static ShowTips := false ; Поменяйте на false, чтобы отключить подсказки

    static ResetCache() {
        this.cachedEl := ""
        this.cachedHwnd := 0
    }

    static IsUIAWriteExcluded() {
        try {
            proc := StrLower(WinGetProcessName("A"))
            for item in this.ExcludeUIAWrite {
                if (proc == StrLower(item))
                    return true
            }
        }
        return false
    }

    static ShowMethodTip(text) {
        if (!this.ShowTips)
            return

        CoordMode("Caret", "Screen")
        CoordMode("Mouse", "Screen")

        if CaretGetPos(&x, &y) {
            ToolTip(text, x + 15, y + 20)
        } else {
            MouseGetPos(&mx, &my)
            ToolTip(text, mx + 15, my + 20)
        }
        SetTimer(() => ToolTip(), -1000)
    }

    static GetFocused() {
        try {
            activeHwnd := WinActive("A")
            if (activeHwnd != this.cachedHwnd || !this.cachedEl) {
                this.cachedEl := UIA.GetFocusedElement()
                this.cachedHwnd := activeHwnd
            }
            return this.cachedEl
        } catch {
            this.ResetCache()
            return ""
        }
    }

    static WithClipboard(callback) {
        savedClip := ClipboardAll()
        try {
            return callback()
        } finally {
            A_Clipboard := savedClip
        }
    }

    static ReplaceTail(oldLen, newText, expectedScreenWord := "") {
        if (!this.IsUIAWriteExcluded()) {
            el := this.GetFocused()
            try {
                if (el && el.IsValuePatternAvailable && !el.IsReadOnly) {
                    curVal := el.Value
                    if (StrLen(curVal) >= oldLen) {
                        tail := SubStr(curVal, StrLen(curVal) - oldLen + 1)
                        if (expectedScreenWord == "" || tail == expectedScreenWord) {
                            el.Value := SubStr(curVal, 1, StrLen(curVal) - oldLen) . newText
                            if (el.IsTextPatternAvailable) {
                                try {
                                    docRange := el.TextPattern.DocumentRange
                                    endRange := docRange.Clone()
                                    endRange.MoveEndpointByRange(UIA.TextPatternRangeEndpoint.Start, docRange, UIA.TextPatternRangeEndpoint.End)
                                    endRange.Select()
                                }
                            }
                            this.ShowMethodTip("UIA")
                            return true
                        }
                    }
                }
            } catch {
                this.ResetCache()
            }
        }
        if (oldLen > 0)
            Send("{Backspace " oldLen "}")
        SendText(newText)
        this.ShowMethodTip("Клавиатура")
        return false
    }

    static GetSelectedText() {
        el := this.GetFocused()
        try {
            if (el && el.IsTextPatternAvailable) {
                selRanges := el.GetSelection()
                if (selRanges.Length > 0) {
                    text := selRanges[1].GetText(-1)
                    if (text != "")
                        return text
                }
            }
        } catch {
            this.ResetCache()
        }

        return this.WithClipboard(() => (
            A_Clipboard := "",
            Send("^c"),
            ClipWait(0.5) ? A_Clipboard : ""
        ))
    }

    static ReplaceSelectedText(oldText, newText, autoSend := false) {
        if (!this.IsUIAWriteExcluded()) {
            el := this.GetFocused()
            try {
                if (el && el.IsValuePatternAvailable && !el.IsReadOnly) {
                    fullText := el.Value
                    StrReplace(fullText, oldText, , , &matchCount)
                    if (matchCount == 1) {
                        el.Value := StrReplace(fullText, oldText, newText, , , 1)
                        if (el.IsTextPatternAvailable) {
                            try {
                                docRange := el.TextPattern.DocumentRange
                                endRange := docRange.Clone()
                                endRange.MoveEndpointByRange(UIA.TextPatternRangeEndpoint.Start, docRange, UIA.TextPatternRangeEndpoint.End)
                                endRange.Select()
                            }
                        }
                        if (autoSend)
                            Send("{Enter}")
                        return true
                    }
                }
            } catch {
                this.ResetCache()
            }
        }

        this.WithClipboard(() => (
            A_Clipboard := newText,
            Send("^v"),
            Sleep(50),
            autoSend ? Send("{Enter}") : ""
        ))
        return false
    }
}
