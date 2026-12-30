local Translations = {
    notifications = {
        ["deleted_other_char"] = "Hai eliminato con successo il personaggio con Citizen ID: %{citizenid}.",
        ["forgot_citizenid"] = "Hai dimenticato di inserire il Citizen ID!",
    },

    commands = {
        ["deletechar_description"] = "Elimina il personaggio di un altro giocatore",
        ["citizenid"] = "Citizen ID",
        ["citizenid_help"] = "Il Citizen ID del personaggio che desideri eliminare",
        ["logout_description"] = "Logout (Admin Only)",
        ["closeNUI_description"] = "Chiudi NUI"
    },

    ui = {
        play_button = "Gioca",
        create_button = "Crea Personaggio",
        delete_button = "Elimina Personaggio",
        male = "Uomo",
        female = "Donna",
        firstname = "Nome",
        lastname = "Cognome",
        nationality = "Nazionalità",
        gender = "Genere",
        birthdate = "Data di Nascita",

        chardel_header = "Registrazione del personaggio",
        deletechar_description = "Sei sicuro di voler eliminare il tuo personaggio?",
        cancel = "Annulla",
        confirm = "Conferma",
        retrieving_characters = "Recupero i dati dei personaggi",
        ran_into_issue = "Abbiamo riscontrato un problema, contatta lo staff",
        profanity = "Sembra che tu stia usando qualche parola non consentita nella creazione del personaggio!",
        forgotten_field = "Tutti i campi devono essere compialti!"
    }
}

if GetConvar('qb_locale', 'en') == 'it' then
    Lang = Locale:new({
        phrases = Translations,
        warnOnMissing = true,
        fallbackLang = Lang,
    })
end
