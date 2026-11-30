# ⚙️ Suporte N1 & Field Service Toolkit

Coleção de scripts leves e portáteis desenvolvidos para agilizar o diagnóstico inicial, coleta de inventário de hardware/sistema e testes de conectividade durante atendimentos técnicos presenciais (Field Service) e remotos (Suporte N1).

## 🧠 Objetivo

Reduzir o tempo de triagem em chamados técnicos e auxiliar na coleta de informações essenciais para preenchimento de Relatórios de Atendimento Técnico e escalonamento de incidentes.

## 🤖 Scripts Disponíveis

### Windows
* **`hw-collector.bat`**: Coleta informações de hardware, número de série da BIOS, modelo da placa-mãe, sistema operacional e configuração básica de rede, exibindo na tela ou salvando em `.txt` no pendrive.
* **`windows/n1-netprobe.ps1`**: Executa testes automatizados de gateway padrão, resolução DNS, conectividade externa e exibe os adaptadores ativos.

### Linux
* **`linux/n1-hostcheck.sh`**: Verifica uso de memória, espaço em disco, interfaces de rede, endereço IP local/externo e serviços essenciais.

## 💻 Como Usar

1. Baixe o repositório ou copie a pasta desejada para um pendrive de ferramentas.
 
2. No **Windows**, execute os arquivos `.bat` com duplo clique (ou como Administrador para dados completos de hardware).

3. No **Linux**, conceda permissão de execução e rode no terminal:
   ```bash
   chmod +x check_sistema.sh
   ./check_sistema.sh
