local Translations = {
    notifications = {
        ["deleted_other_char"] = "Vous avez supprimé le personnage d'ID citoyen %{citizenid}.",
        ["forgot_citizenid"] = "Vous avez oublié l'ID citoyen!",
    },

    commands = {
        ["deletechar_description"] = "Supprime le personnage d'un autre joueur",
        ["citizenid"] = "ID Citoyen",
        ["citizenid_help"] = "L'ID Citoyen du personnage que vous voulez supprimer",
        ["logout_description"] = "Déconnecter du personnage (Admin Seulement)",
        ["closeNUI_description"] = "Fermer l'UI du multicharacter"
    },

    ui = {
        play_button = "Jouer",
        create_button = "Créer personnage",
        delete_button = "Supprimer personnage",
        male = "Homme",
        female = "Femme",
        firstname = "Prénom",
        lastname = "Nom",
        nationality = "Nationalité",
        gender = "Genre",
        birthdate = "Date de Naissance",

        chardel_header = "Enregistrement de personnage",
        deletechar_description = "Êtes vous sûr de vouloir supprimer ce personnage?",
        cancel = "Annuler",
        confirm = "Confirmer",
        retrieving_characters = "Récupération des personnages",
        ran_into_issue = "Nous avons rencontré un problème",
        profanity = "Il semblerait que vous essayez d'utiliser une profanité / gros mot dans votre nom / nationalité!",
        forgotten_field = "Il semblerait que vous avez oublié de remplir un ou plusieurs champ(s)!"
    }
}

if GetConvar('qb_locale', 'en') == 'fr' then
    Lang = Locale:new({
        phrases = Translations,
        warnOnMissing = true,
        fallbackLang = Lang,
    })
end
