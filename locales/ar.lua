local Translations = {
    notifications = {
        ["deleted_other_char"] = "لقد قمت بحذف الشخصية رقم الايدي  %{citizenid}.",
        ["forgot_citizenid"] = "لقد نسيت ادخال رقم الايدي الخاص بالشخصية citizenid!",
    },

    commands = {
        ["deletechar_description"] = "حذف شخصية لاعب آخر",
        ["citizenid"] = "ايدي الشخصية",
        ["citizenid_help"] = "ايدي الشخصية للاعب الذي تريد حذف شخصيته",
        ["logout_description"] = "تسجيل خروج الشخصية (Admin Only)",
        ["closeNUI_description"] = "إغلاق النوافذ المتعددة"
    },

    ui = {
        play_button = "إبدا",
        create_button = "إنشاء شخصية",
        delete_button = "حذف شخصية",
        male = "رجل",
        female = "إمرأة",
        firstname = "الإسم الأول",
        lastname = "اسم العائلة",
        nationality = "الجنسية",
        gender = "الجنس",
        birthdate = "الميلاد",

        chardel_header = "تسجيل سخصية",
        deletechar_description = "هل أنت متاكد من حذفك للشخصية?",
        cancel = "الغاء",
        confirm = "تاكيد",
        retrieving_characters = "جلب الشخصيات",
        ran_into_issue = "واجهتنا مشكلة",
        profanity = "يبدو انك تحاول استخدام اسم غير لائق في اسمك او جنسيتك حاول مرة اخرى!",
        forgotten_field = "يبدو أنك نسيت ادخال بعض المعلومات تحقق مرة اخرى!"
    }
}

if GetConvar('qb_locale', 'en') == 'ar' then
    Lang = Locale:new({
        phrases = Translations,
        warnOnMissing = true,
        fallbackLang = Lang,
    })
end
