# Validacao registrada

Execucao em 16/12/2026 no computador pessoal, em pasta sincronizada pelo OneDrive.

- Windows PowerShell 5.1: testes passaram.
- PowerShell 7.7: testes passaram.
- 16 arquivos ficticios e soma exata de 13.910.000 bytes.
- 6 arquivos com ultima modificacao ha pelo menos 180 dias.
- CSV com 16 registros, JSON reconciliado por pasta e extensao.
- Nomes com espacos preservados; caracteres especiais escapados no HTML.
- Pasta vazia gera relatorio com zero arquivos e zero bytes.
- Hashes SHA-256 dos arquivos de demonstracao preservados antes/depois.
- Gerador repetido nao substitui os arquivos existentes.
- Saida dentro da origem rejeitada antes da criacao de arquivos.

O script de testes pode ser executado novamente. A validacao nao mede desempenho em grandes volumes nem equivale a homologacao em ambientes corporativos. Falhas de acesso sao tratadas no codigo; o cenario local de demonstracao nao reproduziu uma pasta sem permissoes.
