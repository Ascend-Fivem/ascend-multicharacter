local Translations = {
    notifications = {
        ["deleted_other_char"] = "市民ID%{citizenid}のキャラクターを削除しました!",
        ["forgot_citizenid"] = "市民IDの記入を忘れています!",
    },

    commands = {
        ["deletechar_description"] = "他のプレイヤーのキャラクターを削除",
        ["citizenid"] = "市民ID",
        ["citizenid_help"] = "削除する市民のID",
        ["logout_description"] = "キャラクターからログアウト (管理者専用)",
        ["closeNUI_description"] = "マルチUIを閉じる"
    },

    ui = {
        play_button = "遊ぶ",
        create_button = "キャラクターを作成",
        delete_button = "キャラクターを削除",
        male = "男性",
        female = "女性",
        firstname = "苗字",
        lastname = "名前",
        nationality = "出身国",
        gender = "性別",
        birthdate = "誕生日",

        chardel_header = "キャラクター登録",
        deletechar_description = "あなたのキャラクターを削除します。よろしいですか?",
        cancel = "キャンセル",
        confirm = "続行",
        retrieving_characters = "キャラクターの取得",
        ran_into_issue = "問題が発生しました。",
        profanity = "名前、出身国に不謹慎な言葉が使用されているようです。",
        forgotten_field = "何らかの入力欄が空白のようです。"
    }
}

if GetConvar('qb_locale', 'en') == 'ja' then
    Lang = Locale:new({
        phrases = Translations,
        warnOnMissing = true,
        fallbackLang = Lang,
    })
end
