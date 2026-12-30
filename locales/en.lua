local Translations = {
    notifications = {
        ["deleted_other_char"] = "You successfully deleted the character with citizen id %{citizenid}.",
        ["forgot_citizenid"] = "You forgot to input a citizen id!",
    },

    commands = {
        ["deletechar_description"] = "Deletes another players character",
        ["citizenid"] = "Citizen ID",
        ["citizenid_help"] = "The Citizen ID of the character you want to delete",
        ["logout_description"] = "Logout of Character (Admin Only)",
        ["closeNUI_description"] = "Close Multi NUI"
    },

    ui = {
        play_button = "Play",
        create_button = "Create Character",
        delete_button = "Delete Character",
        male = "Male",
        female = "Female",
        firstname = "First Name",
        lastname = "Last Name",
        nationality = "Nationality",
        gender = "Gender",
        birthdate = "Birthdate",

        chardel_header = "Character Registration",
        deletechar_description = "Are You Sure You Want To Delete Your Character?",
        cancel = "Cancel",
        confirm = "Confirm",
        retrieving_characters = "Retrieving characters",
        ran_into_issue = "We ran into an issue",
        profanity = "It seems like you are trying to use some type of profanity / bad words in your name or nationality!",
        forgotten_field = "It seems like you have forgotten to input one or multiple of the fields!",

        -- The other languages use these as they are, until someone translates them.
        busy = "One moment, please.",
        failed = "That didn't work. Please try again.",
        no_slot = "This place is already taken.",
        invalid_name = "Use 2 to 16 letters. A space, a hyphen or an apostrophe can be between them.",
        invalid_nationality = "Choose a nationality from the list.",
        invalid_date = "This date doesn't exist.",
        invalid_age = "This age is not allowed for a new character.",
        not_down = "You can't do this while you are down.",
        not_in_vehicle = "Get out of the vehicle first.",
        day = "Day",
        month = "Month",
        year = "Year",
    }
}

Lang = Lang or Locale:new({
    phrases = Translations,
    warnOnMissing = true
})
