local Translations = {
    notifications = {
        ["deleted_other_char"] = "Você excluiu com sucesso o personagem com o ID do cidadão %{citizenid}.",
        ["forgot_citizenid"] = "Você esqueceu de inserir um ID de cidadão!",
    },

    commands = {
        ["deletechar_description"] = "Exclui o personagem de outro jogador",
        ["citizenid"] = "ID do Cidadão",
        ["citizenid_help"] = "O ID do cidadão do personagem que você deseja excluir",
        ["logout_description"] = "Sair do Personagem (Apenas para Administradores)",
        ["closeNUI_description"] = "Fechar Multi NUI"
    },

    ui = {
        -- Principal
        play_button = "Jogar",
        create_button = "Criar Personagem",
        delete_button = "Excluir Personagem",

        -- Informações do Personagem
        male = "Masculino",
        female = "Feminino",
        firstname = "Primeiro Nome",
        lastname = "Sobrenome",
        nationality = "Nacionalidade",
        gender = "Gênero",
        birthdate = "Data de Nascimento",

        chardel_header = "Registro de Personagem",

        -- Excluir personagem
        deletechar_description = "Você tem certeza de que deseja excluir o seu personagem?",

        -- Botões
        cancel = "Cancelar",
        confirm = "Confirmar",

        -- Texto de Carregamento
        retrieving_characters = "Recuperando personagens",

        -- Notificações
        ran_into_issue = "Encontramos um problema",
        profanity = "Parece que você está tentando usar algum tipo de palavrão ou palavra inadequada em seu nome ou nacionalidade!",
        forgotten_field = "Parece que você esqueceu de inserir um ou vários campos!"
    }
}

if GetConvar('qb_locale', 'en') == 'pt-br' then
    Lang = Locale:new({
        phrases = Translations,
        warnOnMissing = true,
        fallbackLang = Lang,
    })
end
