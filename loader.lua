-- Maysu Loader — ACX
-- loadstring(game:HttpGet("https://raw.githubusercontent.com/Pusat331/maysu-loader/main/loader.lua"))()

local url = "https://raw.githubusercontent.com/Pusat331/maysu-loader/main/Maysu_ACX_v3.lua"

local ok, err = pcall(function()
    loadstring(game:HttpGet(url, true))()
end)

if not ok then
    warn("[Maysu] Yüklenemedi: " .. tostring(err))
    -- Fallback bildirim
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "Maysu Loader",
            Text = "Hata! Discord'a bildir.",
            Duration = 5,
        })
    end)
end
