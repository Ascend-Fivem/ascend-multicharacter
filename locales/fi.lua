local Translations = {
    notifications = {
        ["deleted_other_char"] = "Sinä olet poistanut hahmon kansalaistunnuksella %{citizenid}.",
        ["forgot_citizenid"] = "Sinä unohdit lisätä kansalaistunnuksen!",
    },

    commands = {
        ["deletechar_description"] = "Poistaa toisen pelaajan hahmon",
        ["citizenid"] = "Kansalaisuustunnus",
        ["citizenid_help"] = "Poistettavan hahmon kansalaisuustunnus",
        ["logout_description"] = "Kirjaudu ulos hahmolta (Vain Valvoja)",
        ["closeNUI_description"] = "Sammuta Multi NUI"
    },

    ui = {
        play_button = "Pelaa",
        create_button = "Luo hahmo",
        delete_button = "Poista hamho",
        male = "Mies",
        female = "Nainen",
        firstname = "Etunimi",
        lastname = "Sukunimi",
        nationality = "Kansalaisuus",
        gender = "Sukupuoli",
        birthdate = "Syntymäpäivä",

        chardel_header = "Hahmon luonti",
        deletechar_description = "Haluatko varmasti poistaa hahmon?",
        cancel = "Peruuta",
        confirm = "Vahvista",
        retrieving_characters = "Haetaan hahmoja",
        ran_into_issue = "Törmäsimme ongelmaan",
        profanity = "Vaikuttaa siltä, että yrität käyttää jonkinlaista kiroilua/pahoja sanoja nimessäsi tai kansallisuudessasi!",
        forgotten_field = "Näyttää siltä, että olet unohtanut syöttää yhden tai useita kenttiä!"
    }
}

if GetConvar('qb_locale', 'en') == 'fi' then
    Lang = Locale:new({
        phrases = Translations,
        warnOnMissing = true,
        fallbackLang = Lang,
    })
end
