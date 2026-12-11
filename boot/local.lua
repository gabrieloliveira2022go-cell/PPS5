-- PPS5 boot interface. The FreeBSD menu remains available for advanced options.
local color = require("color")
local core = require("core")
local menu = require("menu")
local screen = require("screen")

local standard_run = menu.run
local installer = lfs.attributes("/pps5/install-offline.sh", "mode") == "file"
local firmware = core.isUEFIBoot() and "UEFI" or "BIOS"
local items = {
    { installer and "Iniciar instalador" or "Iniciar PPS5", installer
        and "Abre a instalacao e o ambiente de manutencao da ISO."
        or "Inicia o sistema e o console PPS5." },
    { "Modo de manutencao", "Inicia o FreeBSD em modo de usuario unico." },
    { "Opcoes avancadas", "Abre o menu FreeBSD com opcoes de kernel e boot." },
    { "Prompt do carregador", "Abre a linha de comando do bootloader." },
    { "Reiniciar", "Reinicia o computador." },
    { "Video de emergencia", "Inicia o PPS5 com o driver de video basico." },
}
if installer then
    items[#items + 1] = { "Experimentar modo Live", "Abre uma sessao temporaria sem login ou senha." }
end

-- FreeBSD's video console reports its text dimensions even on a framebuffer.
local columns = tonumber(loader.getenv("COLUMNS")) or 80
local rows = tonumber(loader.getenv("LINES")) or 25
local function centered_offset(available, occupied)
    if available <= occupied then return 0 end
    return (available - occupied) // 2
end

local menu_x = centered_offset(columns, 80)
local menu_y = centered_offset(rows, 25)

local function write(x, y, value, style)
    screen.setcursor(menu_x + x, menu_y + y)
    if style == "accent" then
        printc(color.escape(color.YELLOW, color.DEFAULT, color.BRIGHT))
    elseif style == "active" then
        printc(color.escape(color.BLACK, color.YELLOW, color.BRIGHT))
    end
    printc(value)
    if style and color.isEnabled() then printc(core.KEYSTR_CSI .. "0m") end
end

local function draw(selected)
    if color.isEnabled() then printc(core.KEYSTR_CSI .. "0m") end
    screen.clear()
    write(5, 3, "  //     PPS5", "accent")
    write(5, 4, " //      CARREGADOR DO SISTEMA")
    write(57, 3, firmware .. "   x86-64")
    write(57, 4, installer and "MIDIA DE INSTALACAO" or "SISTEMA INSTALADO")
    write(5, 6, string.rep("-", 70), "accent")
    for index, item in ipairs(items) do
        local active = index == selected
        local line = string.format(" %s  %02d   %-54s", active and ">" or " ", index, item[1])
        write(7, (installer and 6 or 8) + index * 2, line, active and "active" or nil)
    end
    write(7, 21, items[selected][2])
    write(5, 22, string.rep("-", 70), "accent")
    write(5, 23, string.format("[J/K] Mover   [Enter] Confirmar   [1-%d] Atalho   [Esc] Prompt", #items))
end

local function read_key()
    local key = io.getchar()
    if key ~= 27 then return key end
    -- Interpret cursor sequences as one key while retaining a standalone Esc.
    for _ = 1, 6 do
        if io.ischar() then
            local prefix = io.getchar()
            if prefix ~= 91 and prefix ~= 79 then return 0 end
            for _ = 1, 6 do
                if io.ischar() then
                    local code = io.getchar()
                    if code == 65 then return "up" end
                    if code == 66 then return "down" end
                    return 0
                end
                loader.delay(10000)
            end
            return 0
        end
        loader.delay(10000)
    end
    return 27
end

local splash_shown = false
local palette = { r = color.RED, v = color.MAGENTA, b = color.BLUE }
local text_frames = try_include("/boot/pps5-logo/text.lua")
local mark_x = centered_offset(columns, 30) + 1
local mark_y = centered_offset(rows, 11) + 1

local function draw_text_mark(frame)
    for row, pixels in ipairs(text_frames[frame]) do
        screen.setcursor(mark_x, mark_y + row - 1)
        local column = 1
        while column <= #pixels do
            local tone = pixels:sub(column, column)
            local stop = column + 1
            while pixels:sub(stop, stop) == tone do stop = stop + 1 end
            local background = palette[tone]
            if color.isEnabled() and background then
                printc(color.escape(color.BLACK, background))
            end
            local ink = background and not color.isEnabled() and "#" or " "
            printc(string.rep(ink, stop - column))
            if color.isEnabled() and background then printc(core.KEYSTR_CSI .. "0m") end
            column = stop
        end
    end
    if frame >= 14 then
        screen.setcursor(mark_x + 11, mark_y + 10)
        printc("P P S 5")
    end
end

local function splash()
    if splash_shown or not text_frames then return end
    splash_shown = true
    screen.clear()
    local skipped = false
    for frame = 1, #text_frames do
        draw_text_mark(frame)
        screen.defcursor()
        for _ = 1, (frame == #text_frames and 23 or 3) do
            if io.ischar() then
                read_key()
                skipped = true
                break
            end
            loader.delay(20000)
        end
        if skipped then break end
    end
end

local function choose(index)
    screen.defcursor()
    if index == 1 or index == 2 or index == 6 or (index == 7 and installer) then
        if index == 6 then loader.setenv("pps5.safe_video", "YES") end
        if index == 7 then loader.setenv("pps5.live", "YES") end
        core.setSingleUser(index == 2)
        core.boot()
    elseif index == 3 then
        local previous = loader.getenv("autoboot_delay")
        loader.setenv("autoboot_delay", "NO")
        standard_run()
        if previous then loader.setenv("autoboot_delay", previous)
        else loader.unsetenv("autoboot_delay") end
    elseif index == 5 then
        loader.perform("reboot")
    end
    loader.setenv("autoboot_delay", "NO")
end

local function pps5_run()
    local value = loader.getenv("autoboot_delay")
    local delay = value and value:lower() == "no" and -2 or tonumber(value) or 10
    local selected = core.isSingleUserBoot() and 2 or 1
    if delay == -1 then
        core.boot()
        return
    end

    splash()
    local deadline = delay >= 0 and loader.time() + delay or nil
    local remaining
    draw(selected)
    while true do
        if io.ischar() then
            local key = read_key()
            if deadline then
                deadline = nil
                write(5, 24, string.rep(" ", 70))
            end
            if key == core.KEY_ENTER or key == 10 then
                return choose(selected)
            elseif key == 27 then
                return choose(4)
            elseif type(key) == "number" and key >= 49 and key <= 48 + #items then
                return choose(key - 48)
            elseif key == "up" or key == "down" or key == 107 or key == 106 then
                local movement = (key == "up" or key == 107) and -1 or 1
                selected = (selected - 1 + movement) % #items + 1
                draw(selected)
            end
        elseif deadline then
            local seconds = deadline - loader.time()
            if seconds < 0 then seconds = 0 end
            if remaining ~= seconds then
                write(5, 24, string.format("Inicio automatico em %2d s   [Espaco] Pausar", seconds), "accent")
                remaining = seconds
            end
            if seconds == 0 then
                screen.defcursor()
                local command = loader.getenv("menu_timeout_command")
                if command then cli_execute_unparsed(command) else choose(selected) end
                return
            end
        else
            loader.delay(50000)
        end
        if deadline then loader.delay(50000) end
    end
end

function menu.run()
    local ok, detail = pcall(pps5_run)
    if not ok then
        screen.defcursor()
        print("PPS5 boot menu: " .. tostring(detail))
        standard_run()
    end
end

