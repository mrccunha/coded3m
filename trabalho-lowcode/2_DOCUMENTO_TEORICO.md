---
title: "TriaChamados: gestão de chamados internos com triagem automática"
subtitle: "Desenvolvimento de Aplicações Web Low Code – Análise e Discussão"
author: "Mauro Roberto da Cruz Cunha – RA [RA] – UniFECAF"
date: "31 de dezembro de 2026"
---

# 1. Problema, público e solução

Em muitas empresas, os pedidos de suporte interno chegam por mensagem, planilha e conversa de corredor. Isso traz três problemas. Alguém precisa ler e distribuir cada pedido, os casos urgentes se misturam aos demais, e o gestor só descobre um atraso quando alguém reclama.

Ao longo da minha trajetória profissional, vi isso acontecer diversas vezes. O pedido chegava por mensagem, ninguém anotava, e só se descobria quando a pessoa cobrava. É muito mais comum do que se imagina.

O projeto atende a três públicos:

- **Solicitante:** quer abrir o pedido rápido e saber o andamento.
- **Técnico:** precisa saber o que atender primeiro.
- **Gestor:** precisa enxergar volume, atrasos e tipos de problema.

O **TriaChamados** reúne os pedidos em um só lugar. Ao abrir um chamado, o usuário só descreve o problema. O sistema define categoria, prioridade e prazo, e mostra o motivo da escolha.

Decidi não pedir a prioridade ao solicitante, porque quem abre um chamado tende a considerar o próprio caso urgente. A prioridade vem de um critério igual para todos, e a equipe pode corrigir a categoria.

# 2. Arquitetura

A aplicação foi feita no OutSystems Developer Cloud (ODC) e segue as três camadas do Architecture Canvas.

![Arquitetura em três camadas](img/arquitetura.png)

| Camada | Onde está | O que contém | Por que está aqui |
|---|---|---|---|
| Interface | Telas do app `TriaChamados` | Painel, lista, detalhe, formulário e regras | Apresenta dados e chama ações |
| Core | Entidades e Server Actions do mesmo app | Triagem, workflow, histórico, prazos e Timer | Concentra tudo o que é do negócio |
| Foundation | Biblioteca `Texto_Lib` | `NormalizarTexto` | Não conhece chamados; serve a outros sistemas |

No ODC não existem os módulos do OutSystems 11. Por isso, só a Foundation ficou fisicamente separada, em uma biblioteca com versão própria. Interface e Core estão no mesmo app, e a divisão entre eles é lógica: as telas não decidem regras, apenas chamam ações como `AbrirChamado` e `AlterarStatus`.

Os gráficos do painel usam o **OutSystems Charts**, componente do Forge. Preferi um componente pronto e mantido pela OutSystems a construir gráficos do zero.

Separar também o Core em outro app traria mais isolamento, mas exigiria publicar e manter mais um app. Para um único processo e uma única interface, o custo não se justificava.

# 3. Modelagem dos dados

![Modelo de dados](img/modelo.png)

| Entidade | Tipo | Função |
|---|---|---|
| `Chamado` | Dinâmica | Registro principal, ligado ao usuário que abriu |
| `HistoricoChamado` | Dinâmica | Eventos de cada chamado (1 chamado para N eventos) |
| `RegraTriagem` | Dinâmica | Termos e pontos usados na classificação |
| `Categoria`, `Prioridade`, `Status` | Estáticas | Listas fixas, usadas também na lógica |

As principais decisões foram:

- **Guardar duas categorias.** `CategoriaSugeridaId` registra o que o sistema propôs, e `CategoriaId`, a categoria atual. A comparação mostra com que frequência a sugestão foi mantida.
- **Deixar as regras em uma tabela.** Um termo novo entra como dado, sem mudança na lógica.
- **Concentrar o prazo em uma ação.** `ObterPrazoHoras` devolve as horas de cada prioridade. Preferi isso a refazer a entidade `Prioridade`, que já estava ligada a telas e gráficos.
- **Separar o histórico.** Assim, uma mudança de status não apaga o que aconteceu antes.

# 4. Regras de negócio e workflow

| De | Para | Exigência |
|---|---|---|
| Aberto | Em atendimento | O técnico logado vira o responsável |
| Em atendimento | Resolvido | Descrição da solução |
| Aberto ou Em atendimento | Cancelado | Justificativa |
| Resolvido | Em atendimento | Motivo da reabertura |

Os textos exigidos precisam ter pelo menos 10 caracteres, e só os perfis Admin e Técnico podem mudar o status. Qualquer outra mudança é recusada com uma mensagem. Um chamado não pode, por exemplo, ir de Aberto para Resolvido sem que alguém assuma o atendimento. A regra fica no Core, então vale mesmo que uma tela nova esqueça de escondê-la.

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

**Testes.** Conferi no app o resultado previsto para quatro chamados:

| Chamado | Resultado obtido |
|---|---|
| Internet caiu no setor | Rede, Crítica |
| Sistema fora do ar | Sistema, Crítica |
| Notebook não liga | Hardware, Alta |
| Pintura de parede | Outros, Baixa |

Testei também o fluxo e os prazos. O app recusou resolver um chamado ainda aberto e resolver sem descrever a solução. Na verificação de atrasos, 3 chamados subiram de prioridade na primeira execução e nenhum na segunda, o que confirma que cada um é escalado uma única vez.

# 6. Acessibilidade, dados e uso responsável

**Acessibilidade.** Os campos têm rótulo visível, e status, prioridade e categoria aparecem sempre por escrito, não só como cor, para quem não distingue as cores ou usa leitor de tela.

**Dados pessoais.** O formulário pede apenas nome e setor, e um aviso orienta a não informar senhas nem dados pessoais reais. Os dados de demonstração são fictícios.

**Controle humano.** O sistema sugere e explica, e a equipe pode corrigir a categoria. O histórico diferencia o que foi feito pela automação e o que foi feito por uma pessoa.

**Desempenho e sustentabilidade.** A triagem é uma única passagem por uma lista curta de regras, sem chamada externa, e a verificação de atrasos roda uma vez por dia, em vez de consultar o banco a todo momento.

**Acesso.** O app tem login e três perfis: Admin, Técnico e Solicitante. A permissão é verificada dentro da ação, no servidor, e não só pela presença do botão na tela.

**Limitação assumida.** A tela de login oferece usuários de exemplo, para facilitar a avaliação. Em um uso real, eles precisariam ser retirados.

# 7. O que aprendi durante o desenvolvimento

O que deu mais trabalho foi entender o ODC. O plano inicial previa os módulos do OutSystems 11, e precisei adaptar a arquitetura: a Foundation virou uma biblioteca, e o Core ficou no mesmo app das telas.

Também aprendi a não aceitar toda sugestão da ferramenta. Para incluir o prazo na prioridade, o Mentor propôs remover a entidade `Prioridade` e refazer as ligações com as telas. Recusei e resolvi com a ação `ObterPrazoHoras`, sem desmontar o que já funcionava.

Com mais tempo, eu testaria o app com usuários reais, para descobrir quais termos faltam na triagem. Também testaria um modelo de IA na classificação, comparando os resultados com os das regras atuais.

# 8. Uso de IA na elaboração

Usei duas ferramentas de IA como apoio. O **Claude** ajudou no planejamento, na definição e simulação das regras de triagem, nas instruções de montagem e na redação deste documento. O **Mentor**, do OutSystems, gerou a base do app e as ações a partir dessas especificações.

Coube a mim conduzir a montagem, testar o app, conferir os resultados e fazer a revisão final. A IA apoiou a construção; a triagem em si funciona por regras, sem modelo de IA.

# Referências

OUTSYSTEMS. *OutSystems Documentation*. Disponível em: https://success.outsystems.com/documentation/.

OUTSYSTEMS. *OutSystems Forge*. Disponível em: https://www.outsystems.com/forge.

OUTSYSTEMS. *OutSystems UI*. Disponível em: https://outsystemsui.outsystems.com.
