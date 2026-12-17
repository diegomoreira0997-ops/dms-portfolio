# Storage Insight

Projeto pessoal demonstrativo de **Diego Silva**: inventario de arquivos locais com PowerShell e relatorio de armazenamento em HTML, CSV e JSON. Criado do zero com apoio de IA, utilizando arquivos ficticios. Nao reutiliza scripts, dados ou materiais da Advant ou de seus clientes.

## Problema e solucao

Antes de decidir como organizar arquivos, e preciso entender onde esta o volume. O script percorre uma pasta, consolida tamanhos e extensoes e entrega um relatorio navegavel. Nao exclui, move ou modifica os arquivos analisados. Nao se conecta ao SharePoint, Microsoft 365 ou a internet.

## Executar no Windows

Nao e preciso conta Microsoft, Azure, Power BI, licenca ou perfil de administrador. Use Windows PowerShell 5.1 (incluido no Windows) ou PowerShell 7.

1. Baixe o ZIP do repositorio e extraia os arquivos.
2. Abra esta pasta no Explorador. Clique na barra de endereco, digite `powershell` e pressione Enter para abrir o terminal nesta pasta.
3. Execute:

```powershell
.\Start-Demo.ps1
```

Se o Windows bloquear scripts baixados, primeiro leia os tres arquivos `.ps1`. Depois desbloqueie somente esses arquivos:

```powershell
Unblock-File -LiteralPath .\New-DemoData.ps1, .\Get-StorageReport.ps1, .\Start-Demo.ps1
```

Se a politica de execucao ainda bloquear, permita scripts apenas nessa sessao:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy RemoteSigned
.\Start-Demo.ps1
```

Isso termina quando a janela e fechada. Politicas definidas pela organizacao podem prevalecer; use seu computador pessoal.

O comando cria `dados-demo`, gera os relatorios em `relatorios` e abre o HTML no navegador. Para executar sem abrir navegador:

```powershell
.\Start-Demo.ps1 -NoOpen
```

## Usar uma pasta pessoal

```powershell
.\Get-StorageReport.ps1 -Path 'C:\MinhaPastaDeTeste' -OutputPath '.\relatorios-pessoais' -StaleDays 180 -Top 15 -OpenReport
```

Escolha inicialmente uma pasta pequena. A pasta de saida precisa ficar fora da pasta analisada. Relatorios de execucoes repetidas na mesma pasta de saida sao substituidos. Os arquivos analisados permanecem intactos. Nao publique relatorios pessoais sem revisar seus nomes e caminhos.

## O que e entregue

- HTML responsivo sem dependencias externas; pode ser impresso em PDF pelo navegador.
- CSV com caminho relativo, pasta, extensao, bytes, ultima modificacao UTC e idade.
- JSON com totais e agregacoes para futuras integracoes.
- `avisos.csv` com as pastas que nao puderam ser lidas (somente cabecalho quando nao ha avisos).
- Demonstracao publica em `demo/relatorio.html`, produzida com dados ficticios.

## Cenario de demonstracao

16 arquivos, 5 pastas principais e uma subpasta, totalizando **13.910.000 bytes**. Os arquivos `.bin` e `.dat` sao preenchimentos de texto, nao videos ou backups reais. A geracao nao substitui arquivos ja existentes. Datas de modificacao sao simuladas e relativas ao momento da criacao.

## Decisoes e limites

- Compatibilidade de sintaxe com PowerShell 5.1; sem modulos adicionais.
- Percurso explicito de diretorios, sem seguir links simbolicos ou junctions. Arquivos de nuvem sao medidos por metadados; o relatorio nao indica disponibilidade offline.
- Analise de metadados: o inventario nao abre o conteudo dos arquivos.
- HTML escapa nomes para evitar interpretar nomes de arquivo como marcacao.
- Arquivos antigos sao candidatos a revisao, nunca recomendacoes automaticas de exclusao.
- Tamanho logico e diferente de espaco fisico; compressao, deduplicacao e arquivos esparsos nao sao medidos.
- Grandes diretorios consomem mais memoria: o inventario fica em memoria para agregacoes.
- Nao identifica duplicados, versoes do SharePoint, quotas ou consumo de tenant.

## Validacao

```powershell
.\Test-StorageReport.ps1
```

Verifica contagem e soma do cenario ficticio, pasta vazia, caminhos com espacos, escape de HTML, rejeicao de saida dentro da origem, idempotencia e preservacao do conteudo. Veja tambem `VALIDATION.md` para os resultados da execucao registrada.

## Como explicar em uma entrevista

"Criei um laboratorio pessoal de inventario e analise de armazenamento com PowerShell. O script le metadados, agrupa consumo por pasta e extensao e exporta HTML, CSV e JSON. Separei a geracao de dados ficticios da analise, tratei pastas inacessiveis e links e validei os totais. Foi desenvolvido com apoio de IA e e independente do meu trabalho corporativo."

## Evolucoes possiveis

Comparar execucoes ao longo do tempo, criar um painel Power BI sobre o CSV e adicionar testes de desempenho. Integracao com Microsoft 365 seria outro projeto, com laboratorio e permissoes proprios.
