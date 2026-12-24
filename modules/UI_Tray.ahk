; === Tray_Manager.ahk ===

TrayMenuItems := {
    kh: ["Буква Х → h", "Буква Х → x"],
    diacritics: ["Алфавит: Классика", "Алфавит: Новый (не рекоменд.)"],
    modes: Map(
        "cyr2lat", "Режим: Полный перевод (Cyr → Lat)",
        "hotstrings", "Режим: Только хотстринги (Cyr)",
        "lat2lat", "Режим: Latin → Latin"
    )
}

CheckRadioItem(menu, items, activeItem) {
    for item in items
        menu.Uncheck(item)
    menu.Check(activeItem)
}

InitTray() {
    global TrayMenuItems

    A_TrayMenu.Add()
    for item in TrayMenuItems.kh
        A_TrayMenu.Add(item, SetkhChar)
    A_TrayMenu.Check(TrayMenuItems.kh[1])

    A_TrayMenu.Add()
    for item in TrayMenuItems.diacritics
        A_TrayMenu.Add(item, Setdiacritics)
    A_TrayMenu.Check(TrayMenuItems.diacritics[1])

    A_TrayMenu.Add()
    for modeKey, modeTitle in TrayMenuItems.modes
        A_TrayMenu.Add(modeTitle, ((m, *) => SetMode(m)).Bind(modeKey))
    A_TrayMenu.Check(TrayMenuItems.modes["cyr2lat"])

    UpdateTrayIcon()
}

UpdateTrayIcon() {
    global currentMode
    iconName := A_IsSuspended ? "disabled" : currentMode
    iconFile := A_ScriptDir "\icons\" iconName ".ico"

    if FileExist(iconFile)
        TraySetIcon(iconFile, 1, 1)
}

SetkhChar(ItemName, ItemPos, MyMenu) {
    global khChar, TrayMenuItems
    CheckRadioItem(MyMenu, TrayMenuItems.kh, ItemName)

    khChar := (ItemName = TrayMenuItems.kh[1]) ? "h" : "x"
    CookCyr2Lat()
    ShowHint("Выбрано: х → " khChar)
}

Setdiacritics(ItemName, ItemPos, MyMenu) {
    global diacritics, TrayMenuItems
    CheckRadioItem(MyMenu, TrayMenuItems.diacritics, ItemName)

    diacritics := InStr(ItemName, "Новый") ? "new" : "classic"
    CookCyr2Lat()
    ShowHint("Выбран: " ItemName)
}

SetMode(newMode) {
    global currentMode, ih, TrayMenuItems
    currentMode := newMode
    ClearWordState()

    modeNames := []
    for _, title in TrayMenuItems.modes
        modeNames.Push(title)

    CheckRadioItem(A_TrayMenu, modeNames, TrayMenuItems.modes[newMode])

    if (IsCyr2LatActive())
        ih.Start()
    else
        ih.Stop()

    UpdateTrayIcon()
    ShowHint(TrayMenuItems.modes[newMode])
}
