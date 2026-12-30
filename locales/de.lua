local Translations = {
    notifications = {
        ["deleted_other_char"] = "Du hast den Charakter mit der Bürger-ID %{citizenid} erfolgreich gelöscht.",
        ["forgot_citizenid"] = "Du hast vergessen, eine Bürger-ID einzugeben!",
    },

    commands = {
        ["deletechar_description"] = "Löscht den Charakter eines anderen Spielers",
        ["citizenid"] = "Bürger-ID",
        ["citizenid_help"] = "Die Bürger-ID des Charakters, den du löschen möchtest",
        ["logout_description"] = "Charakter abmelden (nur Admin)",
        ["closeNUI_description"] = "Multi-NUI schließen"
    },

    ui = {
        play_button = "Spielen",
        create_button = "Charakter erstellen",
        delete_button = "Charakter löschen",
        male = "Männlich",
        female = "Weiblich",
        firstname = "Vorname",
        lastname = "Nachname",
        nationality = "Nationalität",
        gender = "Geschlecht",
        birthdate = "Geburtsdatum",

        chardel_header = "Charakterregistrierung",
        deletechar_description = "Bist du sicher, dass du deinen Charakter löschen möchtest?",
        cancel = "Abbrechen",
        confirm = "Bestätigen",
        retrieving_characters = "Charaktere werden abgerufen",
        ran_into_issue = "Wir haben ein Problem festgestellt",
        profanity = "Es scheint, als würdest du versuchen, Schimpfwörter oder unangemessene Begriffe in deinem Namen oder deiner Nationalität zu verwenden!",
        forgotten_field = "Es scheint, als hättest du eines oder mehrere Felder vergessen auszufüllen!"
    }
}

if GetConvar('qb_locale', 'en') == 'de' then
    Lang = Locale:new({
        phrases = Translations,
        warnOnMissing = true,
        fallbackLang = Lang,
    })
end
