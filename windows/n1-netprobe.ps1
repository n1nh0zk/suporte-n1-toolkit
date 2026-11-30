<#
.SYNOPSIS
    Triagem automatizada de conectividade e diagnostico de rede para Suporte N1.
.DESCRIPTION
    Executa verificacao de adaptadores fisicos/logicos, enderecamento IPv4, gateway padrao,
    resolucao DNS e testes de latencia/conectividade, com opcao de exportacao de log.
.PARAMETER ExportLog
    Salva o resultado completo da triagem em um arquivo .txt no diretorio atual.
.EXAMPLE
    .\n1-netprobe.ps1
    .\n1-netprobe.ps1 -ExportLog
.NOTES
    Autor:   Gemerson Simoes (github.com/n1nh0zk)
    Versao:  1.0.0
#>

[CmdletBinding()]
param (
    [switch]$ExportLog
)

$ErrorActionPreference = 'SilentlyContinue'
$Timestamp = Get-Date -Format "dd/MM/yyyy HH:mm:ss"
$FileStamp = Get-Date -Format "yyyyMMdd_HHmm"
$LogBuffer = [System.Collections.Generic.List[string]]::new()

function Write-Out {
    param(
        [string]$Text = "",
        [ConsoleColor]$Color = "White"
    )
    Write-Host $Text -ForegroundColor $Color
    $LogBuffer.Add($Text)
}

Clear-Host
Write-Out "============================================================================" Cyan
Write-Out "  N1-NETPROBE v1.0 - TRIAGEM DE REDE E CONECTIVIDADE (FIELD SERVICE)" Cyan
Write-Out "============================================================================" Cyan
Write-Out "  Data/Hora : $Timestamp" Gray
Write-Out "  Host      : $env:COMPUTERNAME | Usuario: $env:USERNAME" Gray
Write-Out "============================================================================`n" Cyan

# 1. Adaptadores Ativos
Write-Out "[1] ADAPTADORES DE REDE ATIVOS" Yellow
Write-Out "----------------------------------------------------------------------------" DarkGray
$adapters = Get-NetAdapter | Where-Object { $_.Status -eq 'Up' }
if ($adapters) {
    foreach ($adp in $adapters) {
        Write-Out ("  {0,-18} | Velocidade: {1,-10} | MAC: {2}" -f $adp.Name, $adp.LinkSpeed, $adp.MacAddress)
    }
} else {
    Write-Out "  [ALERTA] Nenhum adaptador de rede ativo detectado." Red
}
Write-Out ""

# 2. Configuracao IP e Gateway
Write-Out "[2] ENDERECAMENTO IPv4, GATEWAY E DNS" Yellow
Write-Out "----------------------------------------------------------------------------" DarkGray
$ipConfigs = Get-NetIPConfiguration | Where-Object { $_.IPv4Address -ne $null }
$defaultGateway = $null

foreach ($cfg in $ipConfigs) {
    $ip  = $cfg.IPv4Address.IPAddress
    $gw  = if ($cfg.IPv4DefaultGateway) { $cfg.IPv4DefaultGateway.NextHop } else { "Nao definido" }
    $dns = ($cfg.DNSServer | Where-Object { $_.AddressFamily -eq 2 }).ServerAddresses -join ", "
    if (-not $defaultGateway -and $cfg.IPv4DefaultGateway) {
        $defaultGateway = $cfg.IPv4DefaultGateway.NextHop
    }
    Write-Out "  Interface : $($cfg.InterfaceAlias)"
    Write-Out "  IPv4      : $ip"
    Write-Out "  Gateway   : $gw"
    Write-Out "  DNS       : $dns`n"
}

# 3. Testes de Conectividade e Latencia
Write-Out "[3] TESTES DE CONECTIVIDADE E RESOLUCAO DE NOMES" Yellow
Write-Out "----------------------------------------------------------------------------" DarkGray

if ($defaultGateway) {
    $gwPing = Test-Connection -ComputerName $defaultGateway -Count 3
    if ($gwPing) {
        $avgGw = [math]::Round(($gwPing | Measure-Object -Property ResponseTime -Average).Average, 1)
        Write-Out "  [OK]    Gateway Padrao ($defaultGateway) -> Latencia media: ${avgGw}ms" Green
    } else {
        Write-Out "  [FALHA] Gateway Padrao ($defaultGateway) -> Sem resposta ICMP" Red
    }
} else {
    Write-Out "  [AVISO] Nenhum Gateway Padrao configurado na interface." Red
}

$extPing = Test-Connection -ComputerName "8.8.8.8" -Count 3
if ($extPing) {
    $avgExt = [math]::Round(($extPing | Measure-Object -Property ResponseTime -Average).Average, 1)
    Write-Out "  [OK]    Internet / WAN (8.8.8.8)      -> Latencia media: ${avgExt}ms" Green
} else {
    Write-Out "  [FALHA] Internet / WAN (8.8.8.8)      -> Sem acesso externo" Red
}

$dnsCheck = Resolve-DnsName -Name "google.com" -Type A
if ($dnsCheck) {
    Write-Out "  [OK]    Resolucao DNS (google.com)    -> Operacional" Green
} else {
    Write-Out "  [FALHA] Resolucao DNS (google.com)    -> Falha ao resolver dominio" Red
}

Write-Out "`n============================================================================" Cyan

if ($ExportLog) {
    $logPath = Join-Path -Path $PSScriptRoot -ChildPath "NetProbe_${env:COMPUTERNAME}_${FileStamp}.txt"
    $LogBuffer | Out-File -FilePath $logPath -Encoding UTF8
    Write-Host "[INFO] Log exportado para: $logPath" -ForegroundColor Green
}

Read-Host "`nPressione ENTER para encerrar"
