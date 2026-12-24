#Requires AutoHotkey v2.0
SetKeyDelay(-1, -1)

khChar := "h"
diacritics := "classic"
currentMode := "cyr2lat" ; Варианты: "cyr2lat", "hotstrings", "lat2lat"

#include modules/Core_UIA.ahk
#include modules/Trans_Engine.ahk
#include modules/Core_Input.ahk
#include modules/UI_Hotkeys.ahk
#include modules/UI_Tray.ahk

InitTray()
CookCyr2Lat()
CookLat2Cyr()
InitHotstrings()

if (IsCyr2LatActive())
    ih.Start()

