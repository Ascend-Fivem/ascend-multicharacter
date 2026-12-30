local Translations = {
    notifications = {
        ["deleted_other_char"] = "Apagou com successo, a personagem com Identificação: %{citizenid}.",
        ["forgot_citizenid"] = "Esqueceu-se de inserir a identificação do cidadão!",
        },

    commands = {
        ["deletechar_description"] = "Apaga o personagem de outro jogador",
        ["citizenid"] = "Identificação do cidadão",
        ["citizenid_help"] = "O ID do cidadão do personagem que deseja remover",
        ["logout_description"] = "Logout à personagem (Admin Only)",
        ["closeNUI_description"] = "Fechar Multiplos NUIs"
    },

    ui = {
        play_button = "Acordar",
        create_button = "Criar Personagem",
        delete_button = "Apagar Personagem",
        male = "Homem",
        female = "Mulher",
        firstname = "Nome",
        lastname = "Sobrenome",
        nationality = "Nationalidade",
        gender = "Genero",
        birthdate = "Aniversário",

        chardel_header = "Registo de personagem",
        deletechar_description = "Tem a certeza, que quer apagar a sua personagem?",
        cancel = "Cancelar",
        confirm = "Confirmar",
        retrieving_characters = "Carregando personagens",
        ran_into_issue = "Encontramos um problema",
        profanity = "Parece que está tentando usar algum tipo de palavrão / palavrões no seu nome ou nacionalidade!",
        forgotten_field = "Parece que se esqueceu de inserir um ou vários dos campos!"
        }
}

if GetConvar('qb_locale', 'en') == 'pt' then
    Lang = Locale:new({
        phrases = Translations,
        warnOnMissing = true,
        fallbackLang = Lang,
    })
end
