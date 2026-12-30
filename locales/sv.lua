local Translations = {
    notifications = {
        ["deleted_other_char"] = "Du tog bort karaktären med citizen id %{citizenid}.",
        ["forgot_citizenid"] = "Du glömde skriva in ett giltigt citizen id!",
    },

    commands = {
        ["deletechar_description"] = "Raderar en karaktär",
        ["citizenid"] = "Citizen ID",
        ["citizenid_help"] = "Citizen ID:et på karaktären som du vill radera",
        ["logout_description"] = "Loggar ut ur din karaktär (Admin Endast)",
        ["closeNUI_description"] = "Stänger ned karaktärs UI:et"
    },

    ui = {
        play_button = "Spela",
        create_button = "Skapa Karaktär",
        delete_button = "Radera Karaktär",
        male = "Man",
        female = "Kvinna",
        firstname = "Förnamn",
        lastname = "Efternamn",
        nationality = "Nationalitet",
        gender = "Kön",
        birthdate = "Födelsedatum",

        chardel_header = "Karaktärs registrering",
        deletechar_description = "Är du säker på att du vill ta bort din karaktär?",
        cancel = "Avbryt",
        confirm = "Bekräfta",
        retrieving_characters = "Hämtar karaktärer",
        ran_into_issue = "Vi stötte på ett problem",
        profanity = "Du verkar ha försökt använda någon sorts svordom eller fult ord i ditt namn eller nationalitet!",
        forgotten_field = "Det verkar som att du glömt fylla i någon utav fälten!"
    }
}

if GetConvar('qb_locale', 'en') == 'sv' then
    Lang = Locale:new({
        phrases = Translations,
        warnOnMissing = true,
        fallbackLang = Lang,
    })
end
