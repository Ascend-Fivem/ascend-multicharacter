local Translations = {
    notifications = {
        ["deleted_other_char"] = "Bạn đã xóa thành công nhân vật có số căn cước công dân %{citizenid}.",
        ["forgot_citizenid"] = "Bạn quên nhập số căn cước công dân!",
    },

    commands = {
        ["deletechar_description"] = "Xóa nhân vật của người chơi khác",
        ["citizenid"] = "Số căn cước",
        ["citizenid_help"] = "Số căn cước của công dân muốn xóa",
        ["logout_description"] = "Đăng xuất nhân vật (Admin Only)",
        ["closeNUI_description"] = "Close Multi NUI"
    },

    ui = {
        play_button = "Vào game",
        create_button = "Tạo nhân vật",
        delete_button = "Xóa nhân vật",
        male = "Nam",
        female = "Nữ",
        firstname = "Tên",
        lastname = "Họ",
        nationality = "Quốc gia",
        gender = "Giới tính",
        birthdate = "Ngày sinh",

        chardel_header = "Đăng ký nhân vật",
        deletechar_description = "Bạn có chắc chắn muốn xóa nhân vật của mình?",
        cancel = "Hủy bỏ",
        confirm = "Xác nhận",
        retrieving_characters = "Đang lấy thông tin",
        ran_into_issue = "Chúng tôi gặp sự cố",
        profanity = "Có vẻ như bạn đang cố gắng sử dụng một số từ ngữ tục tĩu/xấu xa trong tên hoặc quốc tịch của bạn!",
        forgotten_field = "Có vẻ như bạn đã quên nhập một hoặc nhiều trường!"
    }
}

if GetConvar('qb_locale', 'en') == 'vi' then
    Lang = Locale:new({
        phrases = Translations,
        warnOnMissing = true,
        fallbackLang = Lang,
    })
end
