---
title: "TriaChamados: gestão de chamados internos com triagem automática"
subtitle: "Desenvolvimento de Aplicações Web Low Code – Análise e Discussão"
author: "[SEU NOME] – [RA] – UniFECAF"
date: "31 de dezembro de 2026"
---

# 1. Problema, público e solução

Em muitas empresas, os pedidos de suporte interno chegam por mensagem, planilha e conversa de corredor. Isso traz três problemas. Alguém precisa ler e distribuir cada pedido, os casos urgentes se misturam aos demais, e o gestor só descobre um atraso quando alguém reclama.

[PREENCHER: 2 ou 3 frases com uma situação real que você viveu ou observou. Não cite nomes nem dados da empresa.]

O projeto atende a três públicos:

- **Solicitante:** quer abrir o pedido rápido e saber o andamento.
- **Técnico:** precisa saber o que atender primeiro.
- **Gestor:** precisa enxergar volume, atrasos e tipos de problema.

O **TriaChamados** reúne os pedidos em um só lugar. Ao abrir um chamado, o usuário só descreve o problema. O sistema define categoria, prioridade e prazo, e mostra o motivo da escolha.

Decidi não pedir a prioridade ao solicitante, porque quem abre um chamado tende a considerar o próprio caso urgente. A prioridade vem de um critério igual para todos, e a equipe pode corrigir a categoria.

# 2. Arquitetura

A aplicação segue as três camadas do Architecture Canvas, com um módulo em cada uma.

![Arquitetura em três camadas](img/arquitetura.png)

| Camada | Módulo | O que contém | Por que está aqui |
|---|---|---|---|
| Interface | `TriaChamados` | Quatro telas | Só apresenta dados e chama ações |
| Core | `Chamados_CS` | Entidades, regras, workflow e Timer | Concentra tudo o que é do negócio |
| Foundation | `Texto_Lib` | Normalização de texto | Não conhece chamados; serve a outros sistemas |

As dependências seguem um só sentido, da Interface para a Foundation. As entidades são expostas como somente leitura, de modo que a tela não consegue gravar direto no banco. Toda alteração passa por uma ação do Core, que valida as regras e registra o histórico.

Três módulos são mais do que um app deste tamanho exigiria. Aceitei esse custo porque a separação permite criar depois uma versão para celular, por exemplo, sem reescrever as regras.

# 3. Modelagem dos dados

![Modelo de dados](img/modelo.png)

| Entidade | Tipo | Função |
|---|---|---|
| `Chamado` | Dinâmica | Registro principal |
| `HistoricoChamado` | Dinâmica | Eventos de cada chamado (1 chamado para N eventos) |
| `RegraTriagem` | Dinâmica | Termos e pontos usados na classificação |
| `Categoria`, `Prioridade`, `Status` | Estáticas | Listas fixas, usadas também na lógica |

As principais decisões foram:

- **Guardar duas categorias.** `CategoriaSugeridaId` registra o que o sistema propôs, e `CategoriaId`, a categoria atual. A comparação mostra com que frequência a sugestão foi mantida.
- **Deixar as regras em uma tabela.** Um termo novo entra como dado, sem mudança na lógica.
- **Colocar o prazo na prioridade.** O número de horas fica em `Prioridade.PrazoHoras`, e não espalhado pelo código.
- **Separar o histórico.** Assim, uma mudança de status não apaga o que aconteceu antes.

# 4. Regras de negócio e workflow

| De | Para | Exigência |
|---|---|---|
| Aberto | Em atendimento | Nome do técnico |
| Em atendimento | Resolvido | Descrição da solução |
| Aberto ou Em atendimento | Cancelado | Justificativa |
| Resolvido | Em atendimento | Motivo da reabertura |

Qualquer outra mudança é recusada com uma mensagem. Um chamado não pode, por exemplo, ir de Aberto para Resolvido sem que alguém assuma o atendimento. A regra fica no Core, então vale mesmo que uma tela nova esqueça de escondê-la.

O prazo é calculado na abertura: 4 horas para Crítica, 8 para Alta, 24 para Média e 72 para Baixa. São horas corridas. Considerar expediente e feriados exigiria um calendário, que ficou fora desta versão.

# 5. Automação

O enunciado permite IA ou automação. Escolhi uma **automação por regras**, usada em dois momentos.

**Triagem na abertura.** O sistema junta título e descrição, retira acentos e pontuação e procura os termos cadastrados. Cada termo soma pontos para uma categoria e para a urgência. Vence a categoria com mais pontos. Se nenhum termo aparece, o chamado vai para "Outros", com um aviso de revisão manual.

Por exemplo, "Internet caiu no setor. Ninguém consegue trabalhar, está tudo parado" soma 7 pontos de urgência: 1 de "internet", 3 de "ninguém" e 3 de "parado". O resultado é categoria Rede e prioridade Crítica.

A busca considera a palavra inteira. Se procurasse qualquer trecho, "parede" seria classificada como problema de "rede".

**Escalonamento por atraso.** Um Timer diário procura chamados vencidos e eleva a prioridade em um nível, uma única vez por chamado. O painel tem um botão que executa a mesma ação na hora.

**Por que não um modelo de IA?**

| Critério | Regras (escolhida) | Modelo de linguagem |
|---|---|---|
| Explicação do resultado | Mostra os termos que pesaram | Mais difícil de verificar |
| Dados enviados a terceiros | Nenhum | Texto do chamado |
| Custo por chamado | Sem cobrança por chamada | Em geral, cobrado por uso |
| Linguagem livre | Limitada aos termos cadastrados | Muito melhor |

A perda é clara: a regra não entende contexto. "A impressora **não** está mais com erro" ainda soma pontos para "erro". Se a equipe corrigir muitas sugestões, esse é o sinal de que vale testar um modelo de IA, trocando apenas a ação `ClassificarChamado`.

# 6. Acessibilidade, dados e uso responsável

**Acessibilidade.** Os campos têm rótulo associado, e o atraso aparece como texto, não só como cor, para quem não distingue as cores ou usa leitor de tela. [CONFERIR no app]

**Dados pessoais.** O formulário pede apenas nome e setor, e um aviso orienta a não informar senhas. Os dados de demonstração são fictícios.

**Controle humano.** O sistema sugere e explica, e a equipe pode corrigir a categoria. O histórico diferencia o que foi feito pela automação e o que foi feito por uma pessoa.

**Desempenho e sustentabilidade.** A triagem é uma única passagem por uma lista curta de regras, sem chamada externa, e a verificação de atrasos roda uma vez por dia, em vez de consultar o banco a todo momento.

**Limitação assumida.** A demonstração é aberta, sem login, para facilitar a avaliação. Por isso, o nome do técnico é apenas digitado. Um uso real exigiria autenticação e perfis de acesso.

# 7. O que aprendi durante o desenvolvimento

[PREENCHER depois de montar o app, com as suas palavras. Sugestões: o que deu mais trabalho; o que você mudou ou cortou por causa do tempo; o que faria diferente.]

# 8. Uso de IA na elaboração

O Claude foi usado como apoio no planejamento, na definição e na simulação das regras de triagem e na redação deste documento. A montagem no OutSystems, os testes e a revisão final foram feitos por mim. [CONFIRME OU AJUSTE]

# Referências

OUTSYSTEMS. *OutSystems Documentation*. Disponível em: https://success.outsystems.com/documentation/.

OUTSYSTEMS. *OutSystems Forge*. Disponível em: https://www.outsystems.com/forge.

OUTSYSTEMS. *OutSystems UI*. Disponível em: https://outsystemsui.outsystems.com.
