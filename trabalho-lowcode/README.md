# TriaChamados

Gestão de chamados internos de TI com triagem automática, feita em OutSystems Developer Cloud (ODC).

> **Antes de entregar:** complete os trechos entre `[ ]`, inclua os prints e apague este aviso.

- **Aplicação:** https://personal-o3bwdzzi-dev.outsystems.app/TriaChamados
- **Vídeo:** [LINK DO VÍDEO]
- **Autor:** Mauro Roberto da Cruz Cunha

## Problema

Quando os pedidos de suporte chegam por mensagem, planilha e conversa, alguém precisa ler e distribuir cada um. Os urgentes se misturam aos demais, e o gestor não sabe o que está atrasado.

## Funcionalidades

- Abertura de chamado com categoria, prioridade e prazo definidos automaticamente.
- Explicação de cada classificação, com os termos encontrados.
- Correção manual da categoria.
- Fluxo de status com regras: Aberto, Em atendimento, Resolvido e Cancelado.
- Login com três perfis: Admin, Técnico e Solicitante.
- Histórico de tudo o que aconteceu em cada chamado.
- Aumento automático da prioridade quando o prazo vence.
- Painel com chamados em aberto, atrasados, sugestões mantidas e gráfico por categoria.

## Arquitetura

![Arquitetura em três camadas](img/arquitetura.png)

| Camada | Onde está | Responsabilidade |
|---|---|---|
| Interface | Telas do app `TriaChamados` | Telas e navegação |
| Core | Entidades e Server Actions do mesmo app | Dados, regras, workflow e Timer |
| Foundation | Biblioteca `Texto_Lib` | Normalização de texto, sem regra de negócio |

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

- OutSystems Developer Cloud, com ODC Studio e Mentor
- OutSystems UI
- OutSystems Charts 3.13.1, componente do [Forge](https://www.outsystems.com/forge/component-overview/4141/outsystems-charts)
- Texto_Lib 1.0.0, biblioteca própria

## Prints

![Painel](img/painel.png)

![Lista de chamados](img/lista.png)

![Novo chamado](img/novo.png)

![Detalhe com a explicação da triagem](img/detalhe.png)

![Fluxo da ação ClassificarChamado](img/workflow.png)


## Como testar

1. Abra o link e escolha **Matthew Shelton (Admin)**, um dos usuários de exemplo da tela de login.
2. No **Painel**, clique em **Carregar demonstração**. Isso apaga os chamados atuais e cria 8 fictícios.
3. Em **Chamados > Novo chamado**, use o título "Internet caiu no setor" e a descrição "Ninguém consegue trabalhar, está tudo parado."
4. Confira o resultado esperado: categoria **Rede**, prioridade **Crítica** e a explicação com os termos.
5. Tente resolver sem iniciar o atendimento, com qualquer observação. O app deve recusar.
6. Inicie o atendimento, descreva a solução, resolva e veja o histórico.
7. No **Painel**, clique em **Verificar atrasos agora**. Logo após a carga, 3 chamados são escalados.

O ambiente é gratuito e pode ficar pausado depois de um período sem uso. O vídeo mostra o app funcionando.

## Limitações

- A tela de login oferece usuários de exemplo, que precisariam ser retirados em um uso real.
- A triagem só reconhece termos cadastrados e não entende negações nem contexto.
- O prazo conta horas corridas, sem considerar expediente ou feriados.
- Todos os dados de exemplo são fictícios.

## Uso de IA na elaboração

- **Claude:** planejamento, regras de triagem e sua simulação, instruções de montagem e redação dos documentos.
- **Mentor (OutSystems):** geração da base do app e das ações, a partir das especificações.
- **Autor:** condução da montagem, testes e revisão final. [CONFIRME OU AJUSTE]
