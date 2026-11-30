#!/usr/bin/env bash
# ----------------------------------------------------------------------------
# Script:    n1-hostcheck.sh
# Descricao: Automacao de auditoria de sistema e rede (Suporte N1)
# Uso:       ./n1-hostcheck.sh [-o relatorio.txt]
# Autor:     Gemerson Simoes (github.com/n1nh0zk)
# Versao:    1.0.0
# ----------------------------------------------------------------------------

set -u

if [[ -t 1 ]]; then
    C_CYAN='\033[1;36m'
    C_YELLOW='\033[1;33m'
    C_GREEN='\033[1;32m'
    C_RED='\033[1;31m'
    C_DIM='\033[0;37m'
    C_RESET='\033[0m'
else
    C_CYAN='' C_YELLOW='' C_GREEN='' C_RED='' C_DIM='' C_RESET=''
fi

OUTPUT_FILE=""
while getopts "o:h" opt; do
    case "$opt" in
        o) OUTPUT_FILE="$OPTARG" ;;
        h)
            echo "Uso: $0 [-o caminho_do_relatorio.txt]"
            exit 0
            ;;
        *) exit 1 ;;
    esac
done

run_audit() {
    local os_name
    os_name=$(grep -s '^PRETTY_NAME=' /etc/os-release | cut -d'"' -f2)

    echo ""
    echo -e "  ${C_CYAN}N1-HOSTCHECK v1.0  .  Suporte N1 & Field Service${C_RESET}"
    echo -e "  ${C_DIM}Data/Hora : $(date '+%d/%m/%Y %H:%M:%S')${C_RESET}"
    echo -e "  ${C_DIM}Host      : $(hostname)  |  Kernel: $(uname -r)${C_RESET}"
    echo -e "  ${C_DIM}Sistema   : ${os_name:-Linux}  |  Uptime: $(uptime -p 2>/dev/null || uptime)${C_RESET}"
    echo ""

    echo -e "  ${C_YELLOW}[01] PROCESSAMENTO E MEMORIA${C_RESET}"
    echo "    Load Average : $(cut -d' ' -f1-3 /proc/loadavg)"
    free -h | sed 's/^/    /'
    echo ""

    echo -e "  ${C_YELLOW}[02] ARMAZENAMENTO${C_RESET}"
    df -h --output=source,fstype,size,used,avail,pcent -x tmpfs -x devtmpfs -x squashfs 2>/dev/null | sed 's/^/    /'
    echo ""

    echo -e "  ${C_YELLOW}[03] INTERFACES E ROTEAMENTO${C_RESET}"
    ip -br addr 2>/dev/null | sed 's/^/    /'
    echo ""
    echo "    Gateway Padrao:"
    ip route 2>/dev/null | grep '^default' | sed 's/^/      /' || echo "      Nao configurado"
    echo ""

    echo -e "  ${C_YELLOW}[04] CONECTIVIDADE E DNS${C_RESET}"
    if ping -c 2 -W 2 8.8.8.8 >/dev/null 2>&1; then
        echo -e "    ${C_GREEN}[OK]${C_RESET}    Internet (8.8.8.8)"
    else
        echo -e "    ${C_RED}[FALHA]${C_RESET} Internet (8.8.8.8)"
    fi

    if getent hosts google.com >/dev/null 2>&1; then
        echo -e "    ${C_GREEN}[OK]${C_RESET}    DNS (google.com)"
    else
        echo -e "    ${C_RED}[FALHA]${C_RESET} DNS (google.com)"
    fi
    echo ""
}

if [[ -n "$OUTPUT_FILE" ]]; then
    run_audit | sed -r 's/\x1B\[[0-9;]*[mK]//g' > "$OUTPUT_FILE"
    echo "  [OK] Relatorio salvo em: $OUTPUT_FILE"
else
    run_audit
fi
