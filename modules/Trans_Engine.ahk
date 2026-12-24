#include Trans_ToLatin.ahk
#include Trans_ToCyril.ahk

; === Engine_Core.ahk ===

GetCaseVariants(src, dst) {
    variants := [
        [src, dst],
        [StrTitle(SubStr(src, 1, 1)) . SubStr(src, 2),
         StrTitle(SubStr(dst, 1, 1)) . SubStr(dst, 2)]
    ]
    if (StrLen(src) > 1)
        variants.Push([StrUpper(src), StrUpper(dst)])
    return variants
}

BuildTranslationMap(table) {
    result := Map()
    result.CaseSense := "On"
    maxLen := 1
    for pair in table {
        src := pair[1]
        dst := pair[2]
        for variant in GetCaseVariants(src, dst) {
            if (!result.Has(variant[1]))
                result[variant[1]] := variant[2]
        }
        if (StrLen(src) > maxLen)
            maxLen := StrLen(src)
    }
    return {map: result, maxLen: maxLen}
}

TranslateText(input, translationMap, maxLen) {
    output := ""
    inputLen := StrLen(input)
    pos := 1
    while (pos <= inputLen) {
        matched := false
        checkLen := Min(maxLen, inputLen - pos + 1)
        while (checkLen >= 1) {
            token := SubStr(input, pos, checkLen)
            
            ; Быстрая проверка контекста мягкого знака
            if (checkLen = 2) {
                secondChar := SubStr(input, pos + 1, 1)
                if (secondChar == "ь" || secondChar == "Ь") {
                    next2 := StrLower(SubStr(input, pos + 1, 2))
                    next3 := StrLower(SubStr(input, pos + 1, 3))
                    if ((StrLen(next2) = 2 && (next2 = "ьр" || next2 = "ьь" || next2 = "ьц" || next2 = "ьњ" || next2 = "ьљ") && StrLower(token) != next2)
                        || (StrLen(next3) = 3 && translationMap.Has(next3))) {
                        checkLen -= 1
                        continue
                    }
                }
            }

            if (translationMap.Has(token)) {
                output .= translationMap[token]
                pos += checkLen
                matched := true
                break
            }
            checkLen -= 1
        }
        if (!matched) {
            output .= SubStr(input, pos, 1)
            pos += 1
        }
    }
    return output
}
