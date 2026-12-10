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
}

local function write(x, y, value, style)
    screen.setcursor(x, y)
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
        write(7, 8 + index * 2, line, active and "active" or nil)
    end
    write(7, 20, items[selected][2])
    write(5, 22, string.rep("-", 70), "accent")
    write(5, 23, "[J/K] Mover   [Enter] Confirmar   [1-5] Atalho   [Esc] Prompt")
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
local text_fragments = {
    { spin = -1, color = color.RED, rows = { {38,8,5}, {40,9,5}, {42,10,4}, {44,11,2} } },
    { spin = 1, color = color.MAGENTA, rows = { {33,10,3}, {32,11,4}, {32,12,3}, {33,13,2} } },
    { spin = 0, color = color.BLUE, rows = { {43,12,3}, {40,13,5}, {38,14,5}, {36,15,4} } },
}

local function draw_text_mark(frame)
    local gap = frame < 19 and (19 - frame) // 3 or 0
    for row = 6, 16 do write(24, row, string.rep(" ", 32)) end
    for _, fragment in ipairs(text_fragments) do
        for _, segment in ipairs(fragment.rows) do
            screen.setcursor(segment[1] + fragment.spin * gap, segment[2])
            if color.isEnabled() then
                printc(color.escape(color.BLACK, fragment.color))
                printc(string.rep(" ", segment[3]) .. core.KEYSTR_CSI .. "0m")
            else
                printc(string.rep("*", segment[3]))
            end
        end
    end
    if frame >= 14 then write(37, 18, "P P S 5") end
end

local function splash()
    if splash_shown then return end
    splash_shown = true
    local graphics_allowed = gfx and gfx.term_putimage
        and (loader.getenv("loader_gfx") or "yes"):lower() ~= "no"
    if graphics_allowed and core.isUEFIBoot() and not core.isFramebufferConsole()
        and loader.getenv("efi_max_resolution") == "1x1" then
        loader.setenv("efi_max_resolution", "1024x768")
        loader.perform("efi-autoresizecons")
    end
    screen.clear()
    local framebuffer = graphics_allowed and (core.isUEFIBoot() or core.isFramebufferConsole())
    local skipped = false
    for frame = 1, 24 do
        if framebuffer then
            framebuffer = gfx.term_putimage(
                string.format("/boot/pps5-logo/logo-%02d.png", frame), 20, 7, 60, 17, 2)
            if not framebuffer then screen.clear() end
        end
        if not framebuffer then draw_text_mark(frame) end
        screen.defcursor()
        for _ = 1, (frame == 24 and 23 or 3) do
            if io.ischar() then
                read_key()
                skipped = true
                break
            end
            loader.delay(20000)
        end
        if skipped then break end
    end
    if framebuffer then
        gfx.term_putimage("/boot/pps5-logo/logo-01.png", 20, 7, 60, 17, 2)
    else
        for row = 6, 18 do write(24, row, string.rep(" ", 32)) end
    end
end

local function choose(index)
    screen.defcursor()
    if index == 1 or index == 2 then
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
            elseif type(key) == "number" and key >= 49 and key <= 53 then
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

