#Requires -RunAsAdministrator
# ============================================================
#   RNX Port Forwarder v1.0  -  by Ren0X1
#   Abre el puerto 3074 TCP/UDP en Firewall + Router (UPnP)
# ============================================================

function Write-Banner {
    Clear-Host
    Write-Host "  ==========================================" -ForegroundColor DarkYellow
    Write-Host "   RNX PORT FORWARDER v1.0  //  Ren0X1" -ForegroundColor Yellow
    Write-Host "   Puerto 3074  |  Firewall + Router UPnP" -ForegroundColor Yellow
    Write-Host "  ==========================================" -ForegroundColor DarkYellow
    Write-Host ""
}

function Write-Step  { param([string]$Msg); Write-Host "  [*] $Msg" -ForegroundColor Cyan }
function Write-OK    { param([string]$Msg); Write-Host "  [+] $Msg" -ForegroundColor Green }
function Write-Skip  { param([string]$Msg); Write-Host "  [~] $Msg" -ForegroundColor Yellow }
function Write-Fail  { param([string]$Msg); Write-Host "  [!] $Msg" -ForegroundColor Red }

function Write-Section {
    param([string]$Title)
    Write-Host ""
    Write-Host "  ------------------------------------------" -ForegroundColor Magenta
    Write-Host "   $Title" -ForegroundColor Magenta
    Write-Host "  ------------------------------------------" -ForegroundColor Magenta
    Write-Host ""
}

# ─── INICIO ───────────────────────────────────────────────
Write-Banner

$PORT     = 3074
$RULE_TCP = "RNX - Puerto $PORT TCP"
$RULE_UDP = "RNX - Puerto $PORT UDP"

$localIP = (Get-NetIPAddress -AddressFamily IPv4 |
    Where-Object { $_.IPAddress -notlike "127.*" -and $_.PrefixOrigin -ne "WellKnown" } |
    Select-Object -First 1).IPAddress

Write-Step "IP local detectada: $localIP"
Write-Step "Puerto objetivo   : $PORT (TCP + UDP)"
Start-Sleep -Milliseconds 600

# ─── SECCION 1: FIREWALL ──────────────────────────────────
Write-Section "FIREWALL DE WINDOWS"

$existsTCP = Get-NetFirewallRule -DisplayName $RULE_TCP -ErrorAction SilentlyContinue
if ($existsTCP) {
    Write-Skip "Regla TCP ya existe -> '$RULE_TCP'"
} else {
    Write-Step "Creando regla TCP..."
    try {
        New-NetFirewallRule -DisplayName $RULE_TCP `
            -Direction Inbound -Protocol TCP `
            -LocalPort $PORT -Action Allow `
            -Profile Any -Enabled True | Out-Null
        Write-OK "Regla TCP creada correctamente"
    } catch {
        Write-Fail "Error al crear regla TCP: $_"
    }
}

$existsUDP = Get-NetFirewallRule -DisplayName $RULE_UDP -ErrorAction SilentlyContinue
if ($existsUDP) {
    Write-Skip "Regla UDP ya existe -> '$RULE_UDP'"
} else {
    Write-Step "Creando regla UDP..."
    try {
        New-NetFirewallRule -DisplayName $RULE_UDP `
            -Direction Inbound -Protocol UDP `
            -LocalPort $PORT -Action Allow `
            -Profile Any -Enabled True | Out-Null
        Write-OK "Regla UDP creada correctamente"
    } catch {
        Write-Fail "Error al crear regla UDP: $_"
    }
}

# ─── SECCION 2: UPNP / ROUTER ─────────────────────────────
Write-Section "ROUTER VIA UPnP"

try {
    $natUPnP  = New-Object -ComObject HNetCfg.NATUPnP
    $mappings = $natUPnP.StaticPortMappingCollection

    if ($null -eq $mappings) {
        Write-Fail "El router no soporta UPnP o UPnP esta desactivado."
        Write-Host "  >>> Activa UPnP en la configuracion de tu router." -ForegroundColor Red
    } else {

        Write-Step "Anyadiendo mapeo TCP al router..."
        $existingTCP = $false
        try { if ($mappings.Item($PORT, "TCP")) { $existingTCP = $true } } catch {}

        if ($existingTCP) {
            Write-Skip "Mapeo TCP ya existe en el router (puerto $PORT)"
        } else {
            try {
                $mappings.Add($PORT, "TCP", $PORT, $localIP, $true, "RNX Port $PORT TCP") | Out-Null
                Write-OK "Mapeo TCP anyadido al router -> ${localIP}:${PORT}"
            } catch {
                Write-Fail "No se pudo anyadir TCP al router: $_"
            }
        }

        Write-Step "Anyadiendo mapeo UDP al router..."
        $existingUDP = $false
        try { if ($mappings.Item($PORT, "UDP")) { $existingUDP = $true } } catch {}

        if ($existingUDP) {
            Write-Skip "Mapeo UDP ya existe en el router (puerto $PORT)"
        } else {
            try {
                $mappings.Add($PORT, "UDP", $PORT, $localIP, $true, "RNX Port $PORT UDP") | Out-Null
                Write-OK "Mapeo UDP anyadido al router -> ${localIP}:${PORT}"
            } catch {
                Write-Fail "No se pudo anyadir UDP al router: $_"
            }
        }
    }
} catch {
    Write-Fail "No se pudo inicializar UPnP: $_"
}

# ─── RESUMEN ──────────────────────────────────────────────
Write-Section "RESUMEN FINAL"
Write-Host "  Puerto  : $PORT" -ForegroundColor White
Write-Host "  Protoc. : TCP + UDP" -ForegroundColor White
Write-Host "  IP local: $localIP" -ForegroundColor White
Write-Host ""
Write-Host "  Firewall y router configurados." -ForegroundColor Green
Write-Host ""
Write-Host "  Presiona cualquier tecla para salir..." -ForegroundColor DarkGray
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
