# Storage Insight: do inventario a leitura do armazenamento

**Natureza:** projeto pessoal demonstrativo com dados ficticios. **Autor:** Diego Silva, com apoio de IA na implementacao e revisao. **Contexto:** laboratorio local, independente de ambientes corporativos.

## Pergunta

Como transformar os metadados de uma pasta em informacoes uteis para revisar seu armazenamento, sem modificar ou excluir arquivos?

## Fluxo

Geracao ficticia -> leitura de metadados -> normalizacao de caminhos e extensoes -> agregacoes -> CSV/JSON -> relatorio HTML.

## Entregas e evidencias

- Gerador reproduzivel de 16 arquivos com tamanhos e idades definidos.
- Inventario de 13.910.000 bytes; o total por pasta e extensao reconcilia com o total geral.
- Destaque para os maiores arquivos e para os que nao foram modificados ha 180 dias.
- Relatorio publico `demo/relatorio.html`, com CSV e JSON correspondentes.
- Testes de pasta vazia, caracteres especiais, preservacao de conteudo e separacao de origem/saida.

Esses numeros descrevem o laboratorio; nao representam economia de armazenamento, ganhos de produtividade ou resultados de clientes.

## Competencias demonstradas

PowerShell, sistema de arquivos, tratamento de erros, agregacao de dados, exportacao estruturada, HTML responsivo e documentacao tecnica. A relacao com minha atuacao em TI esta no metodo de diagnostico e automacao; este codigo nao administra SharePoint ou Microsoft 365.

## Proximos passos

Executar pessoalmente, explicar cada funcao e adicionar uma gravacao do uso. Depois, explorar comparacao entre execucoes e consumo do CSV por uma ferramenta de BI.
