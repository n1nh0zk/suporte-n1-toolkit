<#
.SYNOPSIS
    Automacao de triagem de conectividade e diagnostico de rede para Suporte N1.
.DESCRIPTION
    Verifica adaptadores ativos, enderecamento IPv4, gateway padrao, servidores DNS,
    latencia media e resolucao de nomes, com suporte opcional a exportacao de log.
.PARAMETER ExportLog
    Salva o relatorio completo em um arquivo .txt no diretorio do script.
.EXAMPLE
    .\n1-netprobe.ps1
    .\n1-netprobe.ps1 -ExportLog
.NOTES
    Autor:   Gemerson Simoes (github.com/n1nh0zk)
    Versao:  1.0.0
    Licenca: MIT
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
        [ConsoleColor]$Color = "Gray"
    )
    Write-Host $Text -ForegroundColor $Color
    $LogBuffer.Add($Text)
}

Clear-Host
Write-Out ""
Write-Out "  N1-NETPROBE v1.0  .  Suporte N1 & Field Service" Cyan
Write-Out "  Data/Hora : $Timestamp" DarkGray
Write-Out "  Host      : $env:COMPUTERNAME  |  Usuario: $env:USERNAME`n" DarkGray

# [01] Adaptadores Ativos
Write-Out "  [01] ADAPTADORES ATIVOS" Yellow
$adapters = Get-NetAdapter | Where-Object { $_.Status -eq 'Up' }
if ($adapters) {
    foreach ($adp in $adapters) {
        Write-Out ("    {0,-16} /  Link: {1,-10} /  MAC: {2}" -f $adp.Name, $adp.LinkSpeed, $adp.MacAddress) White
    }
} else {
    Write-Out "    [ALERTA] Nenhum adaptador de rede ativo." Red
}
Write-Out ""

# [02] Configuracao IP
Write-Out "  [02] CONFIGURACAO IPv4 E DNS" Yellow
$ipConfigs = Get-NetIPConfiguration | Where-Object { $_.IPv4Address -ne $null }
$defaultGateway = $null

foreach ($cfg in $ipConfigs) {
    $ip  = $cfg.IPv4Address.IPAddress
    $gw  = if ($cfg.IPv4DefaultGateway) { $cfg.IPv4DefaultGateway.NextHop } else { "Nao definido" }
    $dns = ($cfg.DNSServer | Where-Object { $_.AddressFamily -eq 2 }).ServerAddresses -join ", "
    if (-not $defaultGateway -and $cfg.IPv4DefaultGateway) {
        $defaultGateway = $cfg.IPv4DefaultGateway.NextHop
    }
    Write-Out "    Interface    : $($cfg.InterfaceAlias)" White
    Write-Out "    IPv4         : $ip" White
    Write-Out "    Gateway      : $gw" White
    Write-Out "    DNS          : $dns`n" White
}

# [03] Testes de Conectividade
Write-Out "  [03] TESTES DE CONECTIVIDADE" Yellow
if ($defaultGateway) {
    $gwPing = Test-Connection -ComputerName $defaultGateway -Count 3
    if ($gwPing) {
        $avgGw = [math]::Round(($gwPing | Measure-Object -Property ResponseTime -Average).Average, 1)
        Write-Out "    [OK]    Gateway ($defaultGateway)    /  Media: ${avgGw}ms" Green
    } else {
        Write-Out "    [FALHA] Gateway ($defaultGateway)    /  Sem resposta ICMP" Red
    }
} else {
    Write-Out "    [AVISO] Gateway Padrao         /  Nao configurado" Red
}

$extPing = Test-Connection -ComputerName "8.8.8.8" -Count 3
if ($extPing) {
    $avgExt = [math]::Round(($extPing | Measure-Object -Property ResponseTime -Average).Average, 1)
    Write-Out "    [OK]    Internet (8.8.8.8)     /  Media: ${avgExt}ms" Green
} else {
    Write-Out "    [FALHA] Internet (8.8.8.8)     /  Sem acesso externo" Red
}

$dnsCheck = Resolve-DnsName -Name "google.com" -Type A
if ($dnsCheck) {
    Write-Out "    [OK]    DNS (google.com)       /  Operacional" Green
} else {
    Write-Out "    [FALHA] DNS (google.com)       /  Falha na resolucao" Red
}

Write-Out ""

if ($ExportLog) {
    $logPath = Join-Path -Path $PSScriptRoot -ChildPath "NetProbe_${env:COMPUTERNAME}_${FileStamp}.txt"
    $LogBuffer | Out-File -FilePath $logPath -Encoding UTF8
    Write-Host "  [OK] Log salvo em: $logPath`n" -ForegroundColor Green
}

Read-Host "  Pressione ENTER para sair"
