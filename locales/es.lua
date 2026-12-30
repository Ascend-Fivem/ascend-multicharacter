local Translations = {
    notifications = {
        ["deleted_other_char"] = "Has borrado con éxito el personaje con id de ciudadano %{citizenid}",
        ["forgot_citizenid"] = "¡Olvidaste introducir un id de ciudadano!",
    },

    commands = {
        ["deletechar_description"] = "Borra el personaje de otro jugador",
        ["citizenid"] = "ID del ciudadano",
        ["citizenid_help"] = "El ID de ciudadano del personaje que quieres eliminar",
        ["logout_description"] = "Cierre de sesión del personaje (sólo para el administrador)",
        ["closeNUI_description"] = "Cerrar Multi NUI"
    },

    ui = {
        play_button = "Jugar",
        create_button = "Crear personaje",
        delete_button = "Eliminar personaje",
        male = "Hombre",
        female = "Mujer",
        firstname = "Nombre",
        lastname = "Apellido",
        nationality = "Nacionalidad",
        gender = "Género",
        birthdate = "Fecha de nacimiento",
        cash= "Dinero",

        chardel_header = "Registro de personajes",
        deletechar_description = "¿Seguro que quieres borrar tu personaje?",
        cancel = "Cancelar",
        confirm = "Confirmar",
        retrieving_characters = "Recuperando personajes",
        ran_into_issue = "Nos encontramos con un problema",
        profanity = "¡Parece que está intentando utilizar algún tipo de blasfemia / malas palabras en su nombre o nacionalidad!",
        forgotten_field = "¡Parece que ha olvidado introducir uno o varios campos!"
    }
}

if GetConvar('qb_locale', 'en') == 'es' then
    Lang = Locale:new({
        phrases = Translations,
        warnOnMissing = true,
        fallbackLang = Lang,
    })
end
