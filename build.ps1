param([string]$Xorriso = 'xorriso', [string]$Output = 'dist/PPS5-0.5.2-amd64.iso')
$ErrorActionPreference = 'Stop'
Push-Location $PSScriptRoot
try {
    function Invoke-IsoTool {
        & $Xorriso @args
        if ($LASTEXITCODE -ne 0) { throw "xorriso falhou ($LASTEXITCODE)." }
    }
    $base = 'cache/freebsd-disc1.iso'
    $baseUrl = 'https://download.freebsd.org/releases/amd64/amd64/ISO-IMAGES/14.4/FreeBSD-14.4-RELEASE-amd64-disc1.iso'
    $checksum = '0f7ffc75be1b9393b255ea7ee08dd071029d8d76626c16bf730441b683c4d58b44b3b407bff9d3a6daf1dc6ac636ae0c74c65f8e0d96f5bd6ea36f269d0420d0'
    if (Test-Path -LiteralPath $Output) { throw 'Escolha um arquivo de saída que ainda não existe.' }
    New-Item -ItemType Directory -Force 'cache/payload' | Out-Null
    $outputParent = Split-Path -Parent $Output
    if ($outputParent) { New-Item -ItemType Directory -Force $outputParent | Out-Null }
    if (-not (Test-Path -LiteralPath $base)) {
        curl.exe -fLsS --retry 2 -o "$base.part" $baseUrl
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
        Move-Item -LiteralPath "$base.part" -Destination $base
    }
    if ((Get-FileHash $base -Algorithm SHA512).Hash -ine $checksum) { throw 'A ISO base não corresponde ao SHA-512 do FreeBSD.' }
    node tools/fetch-packages.cjs cache/packages
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

    $ui = 'cache/console-ui.html'
    $uiUrl = 'https://raw.githubusercontent.com/gabrieloliveira2022go-cell/PPS5/v0.5.1/app/PPS5.html'
    $uiHash = 'a5a5968b076f4d7d714a075265c720194cc603d54832165d5a3710ccea0e5415'
    if (-not (Test-Path -LiteralPath $ui) -or (Get-FileHash -LiteralPath $ui).Hash -ine $uiHash) {
        curl.exe -fLsS --retry 2 -o "$ui.part" $uiUrl
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
        if ((Get-FileHash -LiteralPath "$ui.part").Hash -ine $uiHash) { throw 'A interface não corresponde ao SHA-256 da versão publicada.' }
        Move-Item -LiteralPath "$ui.part" -Destination $ui -Force
    }

    $payload = 'cache/payload'
    $page = [IO.File]::ReadAllText((Resolve-Path $ui))
    $displayStyle = [IO.File]::ReadAllText((Resolve-Path 'app/display.css'))
    $page = $page.Replace('</head>', "<style>`n$displayStyle`n</style>`n</head>")
    $page = $page.Replace('PPS5 · 0.5.1', 'PPS5 · 0.5.2')
    [IO.File]::WriteAllText((Join-Path (Resolve-Path $payload) 'PPS5.html'), $page)
    Copy-Item -LiteralPath app/server.py -Destination $payload -Force
    foreach ($name in @('configure-login.sh','console-login.sh','deploy-console.sh','deploy-video.sh','install-offline.sh','install.sh','live-console.sh','LEIA-ME.md','pps5','pps5-setup','pps5-steam','pps5-steam-setup','pps5-video','pps5_video','pps5-safe-efi.conf','pps5-safe-bios.conf','pps5-nvidia.conf')) {
        Copy-Item -LiteralPath "installer/$name" -Destination $payload -Force
    }
    if (-not (Test-Path -LiteralPath 'cache/startbsdinstall.original')) {
        Invoke-IsoTool -osirrox on -indev $base -extract /usr/libexec/bsdinstall/startbsdinstall cache/startbsdinstall.original
    }
    if (-not (Test-Path -LiteralPath 'cache/bsdinstall-auto.original')) {
        Invoke-IsoTool -osirrox on -indev $base -extract /usr/libexec/bsdinstall/auto cache/bsdinstall-auto.original
    }
    $menu = [IO.File]::ReadAllText((Resolve-Path 'cache/startbsdinstall.original'))
    $menu = $menu.Replace('FreeBSD Installer','PPS5 0.5.2 - FreeBSD 14.4').Replace('Welcome to FreeBSD!','Welcome to PPS5!')
    $menu = $menu.Replace('Installation of FreeBSD complete! Would you like to reboot into the installed system now?', 'Installation complete. Remove the ISO and reboot to open the PPS5 console. Reboot now?')
    $resize = 'resizewin -z'
    $liveChoice = '(?m)^(?<indent>[\t ]*)\$BSDDIALOG_CANCEL\)[\t ]*# Live System\r?\n[\t ]*exit 0'
    $terminalChoice = '(?m)^\s*echo -n "Console type \[vt100\]: "\r?\n[\t ]*read TERM'
    if (-not $menu.Contains($resize) -or [regex]::Matches($menu, $liveChoice).Count -ne 2 -or
        [regex]::Matches($menu, $terminalChoice).Count -ne 1) { throw 'A opção Live do instalador diverge da versão esperada.' }
    $liveFunctions = @'
resizewin -z

pps5_live() {
    /bin/sh /pps5/live-console.sh
    exec /bin/sh "$0" "$@"
}

if [ "$(kenv -q pps5.live)" = YES ]; then
    kenv -u pps5.live
    pps5_live "$@"
fi
'@
    $menu = $menu.Replace($resize, $liveFunctions.Replace("`r`n", "`n"))
    $menu = $menu.Replace('EXTERNAL_VTY_STARTED=1', 'export EXTERNAL_VTY_STARTED=1')
    $menu = [regex]::Replace($menu, $terminalChoice, (@(
        '\tif [ "$(kenv -q pps5.live)" != YES ]; then',
        '\t\techo -n "Console type [vt100]: "',
        '\t\tread TERM',
        '\tfi'
    ) -join "`n").Replace('\t', "`t"))
    $menu = [regex]::Replace($menu, $liveChoice, ('${indent}$BSDDIALOG_CANCEL) # Live System' + "`n" + '${indent}    pps5_live "$@"'))
    [IO.File]::WriteAllText((Join-Path $PWD 'cache/startbsdinstall.pps5'), $menu)

    $auto = [IO.File]::ReadAllText((Resolve-Path 'cache/bsdinstall-auto.original'))
    $passwordPrompt = 'bsdinstall rootpass || error "Could not set root password"'
    $baseSets = 'DISTRIBUTIONS:-base.txz kernel.txz'
    if (-not $auto.Contains($passwordPrompt) -or -not $auto.Contains($baseSets)) { throw 'O instalador FreeBSD ficou diferente da versão esperada.' }
    $auto = $auto.Replace($passwordPrompt, '# PPS5 uses a locked root account and a local console user.')
    $auto = $auto.Replace($baseSets, 'DISTRIBUTIONS:-base.txz kernel.txz lib32.txz')
    $auto = $auto.Replace('kernel\.txz|base\.txz)', 'kernel\.txz|base\.txz|lib32\.txz)')
    $auto = $auto.Replace('BSDCFG_SHARE="/usr/share/bsdconfig"', (@('BSDINSTALL_SKIP_USERS=yes','BSDINSTALL_SKIP_SERVICES=yes','BSDINSTALL_SKIP_FIRMWARE=yes','BSDCFG_SHARE="/usr/share/bsdconfig"') -join [char]10))
    $auto = [regex]::Replace($auto,'(?m)^[ \t]*"(Add User|Root Password|Services)" [^\n]*\n','')
    [IO.File]::WriteAllText((Join-Path $PWD 'cache/bsdinstall-auto.pps5'), $auto)

    Invoke-IsoTool -indev $base -outdev $Output -follow param -map $payload /pps5 -map cache/packages /pps5/packages -map boot/local.lua /boot/lua/local.lua -map boot/frames/text.lua /boot/pps5-logo/text.lua -map cache/startbsdinstall.pps5 /usr/libexec/bsdinstall/startbsdinstall -map cache/bsdinstall-auto.pps5 /usr/libexec/bsdinstall/auto -map installer/local.post-configure /usr/libexec/bsdinstall/local.post-configure -chmod 0755 /usr/libexec/bsdinstall/startbsdinstall /usr/libexec/bsdinstall/auto /usr/libexec/bsdinstall/local.post-configure /pps5 /pps5/packages /boot/pps5-logo '--' -chmod 0644 /boot/lua/local.lua /boot/pps5-logo/text.lua '--' -chown_r 0 /pps5 /boot/pps5-logo '--' -chgrp_r 0 /pps5 /boot/pps5-logo '--' -boot_image any replay -commit
    Invoke-IsoTool -indev $Output  -report_el_torito plain -ls /pps5/packages/install-order '--'
    Get-FileHash $Output -Algorithm SHA256
} finally {
    Pop-Location
}

