# Portfólio — Diego Silva

[Abrir portfólio](https://diegomoreira0997-ops.github.io/dms-portfolio/)

Experiência profissional em **Microsoft 365, agentes de IA e automação administrativa**, conectada a projetos pessoais de **Dados e Business Intelligence**.

## Posicionamento

Administrador de Redes Júnior na Advant Tecnologia desde outubro de 2026, em trabalho remoto. O site apresenta atividades profissionais sem expor materiais corporativos e diferencia projetos próprios, laboratórios demonstrativos e conhecimentos em desenvolvimento.

## Seções

- Apresentação e trajetória.
- Experiência na Advant: Microsoft 365, SharePoint Online, PowerShell, Copilot e agentes.
- **[Storage Insight](projects/storage-insight/README.md):** projeto pessoal de PowerShell com dados fictícios, relatório HTML, CSV e JSON, testes e download.
- Inteligência artificial: escopo da experiência e evolução futura do laboratório pessoal.
- Projetos preservados: DMS Dashboard, TheLook E-commerce, desafios SQL, Contador de Calorias, O Mundo Planejado e nove dashboards Power BI.
- Competências, formação e linha do tempo. Certificações planejadas não são apresentadas como obtidas.

## Executar o projeto PowerShell

Na pasta `projects/storage-insight`, execute:

```powershell
.\Start-Demo.ps1
```

Não requer conta Microsoft, licença, serviços cloud ou dados reais. Consulte o [guia completo](projects/storage-insight/README.md) para políticas de execução, parâmetros, limitações e testes.

## Visualizar o site localmente

Abra `index.html` no navegador. O relatório de exemplo está em `projects/storage-insight/demo/relatorio.html`. HTML, CSS e JavaScript sem frameworks, dependências de build ou backend. As fontes do portfólio vêm do Google Fonts; o relatório é independente de recursos externos.

## Estrutura

```text
index.html
css/style.css
js/script.js
assets/images/
assets/icons/
projects/storage-insight/
  New-DemoData.ps1
  Get-StorageReport.ps1
  Start-Demo.ps1
  Test-StorageReport.ps1
  README.md
  CASE-STUDY.md
  VALIDATION.md
  demo/
  storage-insight.zip
```

`dados-demo`, `relatorios` e `test-output` são gerados localmente e ignorados pelo Git. Somente o exemplo fictício em `demo` é publicado.

## Publicação

O site utiliza GitHub Pages no repositório existente. A atualização mantém a hospedagem e os links dos projetos anteriores. O projeto Storage Insight foi desenvolvido com apoio de IA; não contém código, credenciais ou dados de clientes.
