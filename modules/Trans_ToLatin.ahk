; === ТАБЛИЦЫ И ДВИЖОК LAT2CYR ===

Lat2Cyr_Table := [
  ["ja", "я"], ["ju", "ю"],
  ["je", "ѥ"], ["jě", "ѣ"],
  ["ję", "ѩ"], ["jų", "ѭ"],
  ["ji", "ї"], ["ch", "х"],

  ["nja", "ня"], ["nju", "ню"],
  ["nje", "нѥ"], ["njų", "нѭ"],
  ["nji", "ни"], ["nj", "нь"],
  
  ["lja", "ля"], ["lju", "лю"],
  ["lje", "лѥ"], ["ljų", "лѭ"],
  ["lji", "ли"], ["lj", "ль"], 
  
  ["ťa", "тя"], ["ťu", "тю"], ["ťe", "тѥ"],  
  ["ďa", "дя"], ["ďu", "дю"], ["ďe", "дѥ"],
  
  ["śa", "ся"], ["śu", "сю"], ["śe", "сѥ"],
  ["śų", "сѭ"],
  ["źa", "зя"], ["źu", "зю"], ["źe", "зѥ"],
 
  ["ŕa", "ря"], ["ŕu", "рю"], ["ŕe", "рѥ"],
  ["ŕų", "рѭ"],

  ["ť", "ть"], ["ď", "дь"],
  ["ń", "нь"], ["ľ", "ль"], 
  ["ś", "сь"], ["ź", "зь"],
  ["ŕ", "рь"],
  
  ["ć", "ћ"], ["đ", "ђ"], ["šć", "щ"], 
  ["ę", "ѧ"], ["ų", "ѫ"],
  
  ["è", "ь"], ["ò", "ъ"],
  ["å", "ӑ"], 

  ["a", "а"], ["e", "е"], ["ě", "ѣ"],
  ["i", "и"], ["j", "й"], ["o", "о"],
  ["u", "у"], ["b", "б"], ["c", "ц"],
  ["č", "ч"], ["d", "д"], ["f", "ф"],
  ["g", "г"], ["h", "х"], ["k", "к"],
  ["l", "л"], ["m", "м"], ["n", "н"],
  ["p", "п"], ["r", "р"], ["s", "с"],
  ["š", "ш"], ["t", "т"], ["v", "в"],
  ["y", "ы"], ["z", "з"], ["ž", "ж"]
]

Lat2Cyr_Map := Map()
Lat2Cyr_MaxLen := 1

CookLat2Cyr() {
    global Lat2Cyr_Map, Lat2Cyr_MaxLen, Lat2Cyr_Table, NewAlphabet_Map
    
    fullTable := Lat2Cyr_Table.Clone()
    for pair in Lat2Cyr_Table {
        src := pair[1], dst := pair[2]
        for oldChar, newChar in NewAlphabet_Map {
            if (InStr(src, oldChar))
                fullTable.Push([StrReplace(src, oldChar, newChar), dst])
        }
    }

    built := BuildTranslationMap(fullTable)
    Lat2Cyr_Map := built.map
    Lat2Cyr_MaxLen := built.maxLen
}

ConvertBycurrentMode(text) {
    global Lat2Cyr_Map, Lat2Cyr_MaxLen, currentMode, Cyr2Lat_Map, Cyr2Lat_MaxLen
    
    if (currentMode = "hotstrings") {
        return TranslateText(text, Cyr2Lat_Map, Cyr2Lat_MaxLen)
    }

    consonants := "bdhmnpsśštťvzBDHMNPSŚŠTŤVZ"
    res := RegExReplace(text, "(?<=[" . consonants . "])ŕ(?=[" . consonants . "])", "ьр")
    res := RegExReplace(res, "(?<=[" . consonants . "])Ŕ(?=[" . consonants . "])", "ЬР")
    res := RegExReplace(res, "(?<=[bcčćdđfghkmpsštvxyzžBCČĆDĐFGHKMPSŠTVXYZŽ])[jJ]", "'$0")
    
    return TranslateText(res, Lat2Cyr_Map, Lat2Cyr_MaxLen)
}
