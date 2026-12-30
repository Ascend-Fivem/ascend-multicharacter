local Translations = {
    notifications = {
        ["deleted_other_char"] = "Úspěšně jste odstranili postavu s ID občana %{citizenid}.",
        ["forgot_citizenid"] = "Zapomněli jste zadat ID občana!",
    },

    commands = {
        ["deletechar_description"] = "Odstranění postavy jiného hráče",
        ["citizenid"] = "ID občana",
        ["citizenid_help"] = "ID občana postavy, kterou chcete odstranit.",
        ["logout_description"] = "Odhlásit z postavy (Admin Only)",
        ["closeNUI_description"] = "Zavřít multicharakter"
    },

    ui = {
        play_button = "Hrát",
        create_button = "Vytvořit postavu",
        delete_button = "Smazat postavu",
        male = "Můž",
        female = "Žena",
        firstname = "Křestní jméno",
        lastname = "Příjmení",
        nationality = "Národnost",
        gender = "Pohlaví",
        birthdate = "Datum narození",

        chardel_header = "Registrace postavy",
        deletechar_description = "Jste si jisti, že chcete svou postavu smazat?",
        cancel = "Zrušit",
        confirm = "Potvrdit",
        retrieving_characters = "Získávání znaků",
        ran_into_issue = "Narazili jsme na problém",
        profanity = "Zdá se, že se snažíte použít nějaký druh nadávek / sprostých slov ve svém jménu nebo národnosti!",
        forgotten_field = "Zdá se, že jste zapomněli zadat jedno nebo více polí!"
    }
}

if GetConvar('qb_locale', 'en') == 'cs' then
    Lang = Locale:new({
        phrases = Translations,
        warnOnMissing = true,
        fallbackLang = Lang,
    })
end
