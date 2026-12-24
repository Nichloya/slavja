; === ТАБЛИЦЫ И ПРАВИЛА ТРАНСЛИТЕРАЦИИ ===

Cyr2Lat_Table := [
; obća kirilica  
  ["а", "a"], ["б", "b"], ["в", "v"], ["г", "g"], ["д", "d"],
  ["е", "e"], ["ж", "ž"], ["з", "z"], ["и", "i"], ["ы", "y"],
  ["к", "k"], ["л", "l"], ["м", "m"], ["н", "n"], ["о", "o"],
  ["п", "p"], ["р", "r"], ["с", "s"], ["т", "t"], ["у", "u"],
  ["ф", "f"], ["ц", "c"], ["ч", "č"], ["ш", "š"],
; vukovica
  ["њ", "nj"], ["љ", "lj"], ["ј", "j"], ["ћ", "ć"], ["ђ", "đ"],
; staroslovjańske
  ["ѫ", "ų"], ["ѧ", "ę"], ["ѣ", "ě"],
; custom 
  ["ӑ", "å"]
]

Cyr2Lat_Rules := [
    ["льњ", "ľnj"], ["ьљ", "èlj"], ["ьњ", "ènj"],
    ["ьль", "èľ"], ["ьть", "èť"], ["ьдь", "èď"],
    ["ьнь", "èń"], ["ьрь", "èŕ"], ["ьсь", "èś"],
    ["ьзь", "èź"], ["льр", "ľr"],

    ["ьр", "ŕ"], ["сь", "ś"], ["зь", "ź"],
    ["нь", "ń"], ["рь", "ŕ"],

    ["ьц", "èc"], ["еь", "è"], ["ьь", "è"], ["ѐ", "è"],
    ["оь", "ò"], ["ъ", "ò"], ["ль", "ľ"],
    ["ть", "ť"], ["дь", "ď"], ["ь", "è"]
]

NewAlphabet_Map := Map(
    "è", "ė",
    "ò", "ȯ",
    "ľ", "ĺ",
    "ť", "t́",
    "ď", "d́"
)

CookCyr2Lat() {
    global Cyr2Lat_Map, Cyr2Lat_MaxLen, Cyr2Lat_Table, Cyr2Lat_Rules, NewAlphabet_Map
    global khChar, diacritics

    temp := [["х", khChar]]

    for pair in Cyr2Lat_Rules {
        dst := pair[2]
        if (diacritics = "new") {
            for oldChar, newChar in NewAlphabet_Map
                dst := StrReplace(dst, oldChar, newChar)
        }
        temp.Push([pair[1], dst])
    }

    for pair in Cyr2Lat_Table
        temp.Push(pair)

    built := BuildTranslationMap(temp)
    Cyr2Lat_Map := built.map
    Cyr2Lat_MaxLen := built.maxLen
}
