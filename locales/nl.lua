local Translations = {
    notifications = {
        ["deleted_other_char"] = "Je hebt het personage met citizen id %{citizenid} met succes verwijderd.",
        ["forgot_citizenid"] = "Je vergat een citizen id in te vullen!",
    },

    commands = {
        ["deletechar_description"] = "Verwijdert een ander personage",
        ["citizenid"] = "Citizen ID",
        ["citizenid_help"] = "Het Citizen ID van het personage dat je wilt verwijderen",
        ["logout_description"] = "Uitloggen van karakter (alleen admin)",
        ["closeNUI_description"] = "Sluit Multi NUI"
    },

    ui = {
        play_button = "Speel",
        create_button = "Maak karakter",
        delete_button = "Verwijder karakter",
        male = "Man",
        female = "Vrouw",
        firstname = "Voornaam",
        lastname = "Achternaam",
        nationality = "Nationaliteit",
        gender = "Geslacht",
        birthdate = "Geboortedatum",

        chardel_header = "Karakterregistratie",
        deletechar_description = "Weet je zeker dat je dit personage wilt verwijderen?",
        cancel = "Annuleer",
        confirm = "Bevestig",
        retrieving_characters = "Ophalen van personages",
        ran_into_issue = "We kwamen een probleem tegen (report dit aub)",
        profanity = "Het lijkt erop dat u probeert een soort godslastering / slechte woorden in uw naam of nationaliteit te gebruiken!",
        forgotten_field = "Het lijkt erop dat je bent vergeten een of meerdere van de velden in te voeren!"
    }
}

if GetConvar('qb_locale', 'en') == 'nl' then
    Lang = Locale:new({
        phrases = Translations,
        warnOnMissing = true,
        fallbackLang = Lang,
    })
end
