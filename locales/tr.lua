local Translations = {
    notifications = {
        ["deleted_other_char"] = "Başarıyla vatandaş kimliği %{citizenid} olan karakteri sildiniz.",
        ["forgot_citizenid"] = "Vatandaş kimliği girmeyi unuttunuz gibi görünüyor!",
    },

    commands = {
        ["deletechar_description"] = "Başka bir oyuncunun karakterini siler",
        ["citizenid"] = "Vatandaş Kimliği",
        ["citizenid_help"] = "Silmek istediğiniz karakterin vatandaş kimliği",
        ["logout_description"] = "Karakterden çıkış yap (Yalnızca Admin)",
        ["closeNUI_description"] = "Çoklu NUI'yi Kapat"
    },

    ui = {
        -- Ana
        play_button = "Oyna",
        create_button = "Karakter Oluştur",
        delete_button = "Karakteri Sil",

        -- Karakter Bilgileri
        male = "Erkek",
        female = "Kadın",
        firstname = "İsim",
        lastname = "Soyadı",
        nationality = "Uyruk",
        gender = "Cinsiyet",
        birthdate = "Doğum Tarihi",

        chardel_header = "Karakter Kaydı",

        -- Karakteri Sil
        deletechar_description = "Karakterinizi silmek istediğinizden emin misiniz?",

        -- Düğmeler
        cancel = "İptal",
        confirm = "Onayla",

        -- Yükleniyor Metni
        retrieving_characters = "Karakterler alınıyor",

        -- Bildirimler
        ran_into_issue = "Bir sorunla karşılaştık",
        profanity = "Adınızda veya uyruğunuzda küfürlü veya kötü kelimeler kullanmaya çalışıyormuş gibi görünüyor!",
        forgotten_field = "Bir veya daha fazla alanı girmeyi unuttuğunuz gibi görünüyor!"
    }
}

if GetConvar('qb_locale', 'en') == 'tr' then
    Lang = Locale:new({
        phrases = Translations,
        warnOnMissing = true,
        fallbackLang = Lang,
    })
end
