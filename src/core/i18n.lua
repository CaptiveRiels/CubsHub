-- Mavoryn · core/i18n.lua
-- Semua string UI lewat T(key). Menambah bahasa = menambah satu tabel.
return function(CTX)
    local cfg = CTX.Config

    local strings = {
        en = {
            title_key = "ACCESS KEY",
            title_games = "SUPPORTED GAMES",
            label_get_key = "GET A KEY",
            label_playing = "PLAYING",

            badge_free = "FREE",
            badge_key = "KEY",
            badge_free_until = "Free until %s",

            key_placeholder = "MVN-XXXX-XXXX-XXXX-XXXX",
            btn_check = "Check Key",
            btn_checking = "Checking...",
            btn_paste = "Paste",
            btn_launch = "Launch",
            btn_teleport = "Teleport",
            btn_cancel = "Cancel",

            status_ready = "Paste your key, or get one through a link below.",
            status_validating = "Validating key...",
            status_valid = "Key accepted. Launching...",
            status_free_launching = "This game is free. Launching...",
            status_preparing = "Preparing link...",
            status_link_copied = "Link copied. Open it in your browser, finish, then come back.",
            status_link_manual = "Open manually: %s",
            status_unsupported = "This game is not supported. Pick one from the list.",
            status_no_key_needed = "No key needed for this game.",

            err_network = "Could not reach the key service.",
            err_link = "Could not prepare the link: %s",
            err_executor = "This executor is not supported (missing critical functions).",
            err_games = "Could not load the game list.",
            err_mode = "Script mode '%s' was not found.",
            err_compile = "Compile error: %s",
            err_launch = "Could not launch the script: %s",

            confirm_title = "Teleport to %s?",
            confirm_body = "You will leave the current server.",

            env_line = "Executor: %s   •   Place: %s",
            env_check = "Environment %d/%d",
            env_check_ok = "Environment ready",
        },

        id = {
            title_key = "ACCESS KEY",
            title_games = "DAFTAR GAME",
            label_get_key = "AMBIL KEY",
            label_playing = "SEDANG DIMAINKAN",

            badge_free = "FREE",
            badge_key = "KEY",
            badge_free_until = "Free sampai %s",

            key_placeholder = "MVN-XXXX-XXXX-XXXX-XXXX",
            btn_check = "Cek Key",
            btn_checking = "Mengecek...",
            btn_paste = "Tempel",
            btn_launch = "Jalankan",
            btn_teleport = "Teleport",
            btn_cancel = "Batal",

            status_ready = "Tempel key kamu, atau ambil lewat link di bawah.",
            status_validating = "Memvalidasi key...",
            status_valid = "Key diterima. Menjalankan script...",
            status_free_launching = "Game ini free. Menjalankan...",
            status_preparing = "Menyiapkan link...",
            status_link_copied = "Link tersalin. Buka di browser, selesaikan, lalu kembali.",
            status_link_manual = "Buka manual: %s",
            status_unsupported = "Game ini tidak didukung. Pilih dari daftar.",
            status_no_key_needed = "Game ini tidak butuh key.",

            err_network = "Gagal terhubung ke server key.",
            err_link = "Gagal menyiapkan link: %s",
            err_executor = "Executor tidak didukung (fungsi penting hilang).",
            err_games = "Gagal memuat daftar game.",
            err_mode = "Mode script '%s' tidak ditemukan.",
            err_compile = "Compile error: %s",
            err_launch = "Gagal menjalankan script: %s",

            confirm_title = "Teleport ke %s?",
            confirm_body = "Kamu akan meninggalkan server ini.",

            env_line = "Executor: %s   •   Place: %s",
            env_check = "Lingkungan %d/%d",
            env_check_ok = "Lingkungan siap",
        },
    }

    local locale = (cfg.Locale and strings[cfg.Locale]) and cfg.Locale or "en"

    local function T(key, ...)
        local value = strings[locale][key]
        if value == nil then value = strings.en[key] end
        if value == nil then return key end
        if select("#", ...) > 0 then
            local ok, formatted = pcall(string.format, value, ...)
            return ok and formatted or value
        end
        return value
    end

    return { T = T, Locale = locale }
end
