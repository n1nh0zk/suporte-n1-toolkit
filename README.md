#  Suporte N1 & Field Service Toolkit

Colecção de scripts leves e portáteis desenvolvidos para agilizar o diagnóstico inicial, coleta de inventário de hardware/sistema e testes de conectividade durante atendimentos técnicos presenciais (Serviço de Campo) e remotos (Suporte N1).

##  Objetivo

Reduzir o tempo de triagem em chamados técnicos e auxiliares na coleta de informações essenciais para o pré-enchimento de Relatórios de Atendimento Técnico e escalonamento de incidentes.

##  Scripts Disponíveis

### Windows
* **`windows/hw-collector.bat`**: Coleta informações de hardware, número de série da BIOS, modelo da placa-mãe, sistema operacional e configuração básica de rede, exposição na tela ou salvando em ```.texto` sem pendrive.
* **`windows/n1-netprobe.ps1`**: Executar testes automatizados de gateway padrão, resolução DNS, conectividade externa e experiência de adaptadores ativos.

### Linux
* **`linux/n1-hostcheck.sh`**: Verifica uso de memória, espaço em disco, interfaces de rede, endereço IP local/externo e serviços essenciais.

##  Como Usar

1. Baixe o repositório ou copie a massa desejada para um pendrive de ferramentas.
 
2. Não **Windows**, execute os arquivos `.bastão` com duplo clique (ou como Administrador para dados completos de hardware).

3. Não **Linux**, conceder permissão de execução e rode no terminal:
   ```batedor
   chmod +x check_sistema.sh
   ./check_sistema.sh
