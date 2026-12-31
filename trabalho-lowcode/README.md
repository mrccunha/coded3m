# TriaChamados

Gestão de chamados internos de TI com triagem automática, feita em OutSystems.

> **Antes de entregar:** complete os trechos entre `[ ]`, retire o que não foi implementado e apague este aviso.

- **Aplicação:** [LINK DO APP]
- **Vídeo:** [LINK DO VÍDEO]
- **Autor:** [SEU NOME]

## Problema

Quando os pedidos de suporte chegam por mensagem, planilha e conversa, alguém precisa ler e distribuir cada um. Os urgentes se misturam aos demais, e o gestor não sabe o que está atrasado.

## Funcionalidades

- Abertura de chamado com categoria, prioridade e prazo definidos automaticamente.
- Explicação de cada classificação, com os termos encontrados.
- Correção manual da categoria.
- Fluxo de status com regras: Aberto, Em atendimento, Resolvido e Cancelado.
- Histórico de tudo o que aconteceu em cada chamado.
- Aumento automático da prioridade quando o prazo vence.
- Painel com chamados em aberto, atrasados, sugestões mantidas e gráfico por categoria.

## Arquitetura

![Arquitetura em três camadas](img/arquitetura.png)

| Camada | Módulo | Responsabilidade |
|---|---|---|
| Interface | `TriaChamados` | Telas e navegação |
| Core | `Chamados_CS` | Entidades, regras, workflow e Timer |
| Foundation | `Texto_Lib` | Normalização de texto, sem regra de negócio |

![Modelo de dados](img/modelo.png)

## Automação

A triagem procura no texto os termos cadastrados em `RegraTriagem`. Cada termo soma pontos para uma categoria e para a urgência. Vence a categoria com mais pontos, e a urgência define a prioridade:

| Pontos de urgência | Prioridade | Prazo |
|---|---|---|
| 5 ou mais | Crítica | 4 horas |
| 3 ou 4 | Alta | 8 horas |
| 1 ou 2 | Média | 24 horas |
| 0 | Baixa | 72 horas |

É uma automação por regras, e não um modelo de IA.

## Tecnologias

- OutSystems [VERSÃO: 11 ou ODC], Reactive Web
- OutSystems UI
- OutSystems Charts (componente do Forge)

## Prints

[INSERIR: lista, novo chamado, detalhe, painel e fluxo da triagem]

## Como testar

1. Abra o link da aplicação. Não é preciso login.
2. Em **Novo chamado**, use o título "Internet caiu no setor" e a descrição "Ninguém consegue trabalhar, está tudo parado."
3. Confira o resultado esperado: categoria **Rede**, prioridade **Crítica** e a explicação com os termos.
4. Tente resolver sem iniciar o atendimento. O app deve recusar.
5. Inicie o atendimento, resolva e veja o histórico.
6. No **Painel**, clique em **Verificar atrasos agora**.

## Limitações

- Não há login. O nome de quem atende é digitado, o que serve para demonstração, mas não para produção.
- A triagem só reconhece termos cadastrados e não entende negações nem contexto.
- O prazo conta horas corridas, sem considerar expediente ou feriados.
- Todos os dados de exemplo são fictícios.

## Uso de IA na elaboração

O Claude foi usado para apoiar o planejamento, a definição e a simulação das regras de triagem, o guia de montagem e a redação dos documentos. A montagem no OutSystems, os testes e a revisão foram feitos pelo autor. [CONFIRME OU AJUSTE]
