---
title: "TriaChamados: passo a passo no OutSystems"
---

**Meta: app publicado até 21h30.** Siga na ordem e clique em **1-Click Publish (F5)** ao fim de cada etapa. Se algo falhar, mande o print do erro no chat antes de tentar contornar.

Os nomes de menus podem variar um pouco conforme a versão. Este guia não foi executado no OutSystems; só a lógica da triagem foi testada, em Python.

# 0. Antes de tudo (15 min)

1. Entre em outsystems.com com a conta que você usou no "Fale Conosco".
2. Veja o que você tem:
    - **Service Studio / OutSystems 11:** siga este guia normalmente.
    - **ODC (OutSystems Developer Cloud) ou Personal Edition nova:** vá primeiro à seção 9.
3. Instale o programa, entre no seu ambiente e baixe os arquivos `RegraTriagem.xlsx` e `Chamado.xlsx`.

# 1. Aplicação e módulos (10 min)

Crie **New Application > From Scratch > Reactive Web App**, com o nome **TriaChamados**. Dentro dela, crie três módulos:

| Módulo | Tipo | Camada | Conteúdo |
|---|---|---|---|
| `TriaChamados` | Reactive Web App | Interface | Telas |
| `Chamados_CS` | Service | Core | Entidades e regras |
| `Texto_Lib` | Library | Foundation | Função de texto reutilizável |

**Regra:** Interface usa Core, e Core usa Foundation. Nunca o contrário.

# 2. Foundation: `Texto_Lib` (10 min)

Aba **Logic > Server Actions > Add Server Action**: `NormalizarTexto`, com **Public = Yes** e **Function = Yes**.

- Input: `Texto` (Text)
- Output: `Resultado` (Text)

No fluxo, um **Assign** com estas linhas, na ordem:

```
Resultado = ToLower(Texto)
Resultado = Replace(Replace(Replace(Replace(Resultado,"á","a"),"à","a"),"ã","a"),"â","a")
Resultado = Replace(Replace(Replace(Resultado,"é","e"),"ê","e"),"í","i")
Resultado = Replace(Replace(Replace(Resultado,"ó","o"),"ô","o"),"õ","o")
Resultado = Replace(Replace(Resultado,"ú","u"),"ç","c")
Resultado = Replace(Replace(Replace(Resultado,"."," "),","," "),";"," ")
Resultado = Replace(Replace(Replace(Resultado,":"," "),"!"," "),"?"," ")
Resultado = Replace(Replace(Replace(Resultado,"-"," "),"/"," "),NewLine()," ")
Resultado = " " + Resultado + " "
```

O espaço no começo e no fim faz a busca achar só a palavra inteira. Sem ele, "parede" seria classificada como "rede". Publique.

# 3. Core: dados em `Chamados_CS` (30 min)

## 3.1 Entidades estáticas

Aba **Data > Entities > Database > Add Static Entity**. Em cada uma, **Public = Yes** e, no atributo `Id`, **Is AutoNumber = No**, para digitar os números abaixo. Se já houver atributos como `Order` e `Is_Active`, preencha-os ou apague-os.

| Entidade | Registros (Id = Identifier, Label) |
|---|---|
| `Categoria` | 1 = Hardware; 2 = Rede; 3 = Sistema; 4 = Acesso; 5 = Outros |
| `Status` | 1 = Aberto; 2 = EmAtendimento ("Em atendimento"); 3 = Resolvido; 4 = Cancelado |
| `Prioridade` | 1 = Critica ("Crítica"); 2 = Alta; 3 = Media ("Média"); 4 = Baixa |

Em `Prioridade`, crie também o atributo `PrazoHoras` (Integer): **4, 8, 24 e 72**, nessa ordem.

## 3.2 Entidades

Todas com **Public = Yes** e **Expose Read Only = Yes**: só o Core pode gravar.

**`RegraTriagem`**

| Atributo | Tipo |
|---|---|
| Termo | Text (50) |
| CategoriaId | Categoria Identifier, não obrigatório |
| PontosCategoria | Integer |
| PontosUrgencia | Integer |
| IsAtivo | Boolean |

**`Chamado`**

| Atributo | Tipo |
|---|---|
| Titulo | Text (100), obrigatório |
| Descricao | Text (2000), obrigatório |
| SolicitanteNome | Text (100), obrigatório |
| Setor | Text (50), obrigatório |
| CategoriaId | Categoria Identifier |
| CategoriaSugeridaId | Categoria Identifier |
| PrioridadeId | Prioridade Identifier |
| StatusId | Status Identifier |
| ResponsavelNome | Text (100) |
| CriadoEm, PrazoEm, ResolvidoEm | Date Time (3 atributos) |
| ExplicacaoTriagem | Text (500) |
| Solucao | Text (2000) |
| IsEscalado | Boolean |

**`HistoricoChamado`**

| Atributo | Tipo |
|---|---|
| ChamadoId | Chamado Identifier, obrigatório, Delete Rule = Delete |
| Evento | Text (500) |
| AutorNome | Text (100) |
| CriadoEm | Date Time |

## 3.3 Carga dos dados

Em `RegraTriagem` e depois em `Chamado`: botão direito > **Advanced > Create Action to Bootstrap Data from Excel**, e escolha o arquivo de mesmo nome. Publique e confira com botão direito > **View Data**: devem aparecer **28 regras** e **8 chamados**.

- Se reclamar de tipo nos campos `...Id`, use `IntegerToIdentifier(valor)` no Assign.
- Se não der certo em 10 minutos, **não insista**: crie as regras principais num Assign e cadastre os chamados pela tela.

# 4. Core: regras em `Chamados_CS` (60 min)

Em **Manage Dependencies (Ctrl+Q)**, marque `NormalizarTexto` do `Texto_Lib`. Todas as ações abaixo são **Server Actions**. As quatro das seções 4.3 a 4.6 têm **Public = Yes**.

## 4.1 `RegistrarHistorico`

Inputs: `ChamadoId`, `Evento` (Text), `AutorNome` (Text). Fluxo: `CreateHistoricoChamado`, com `CriadoEm = CurrDateTime()`.

## 4.2 `ClassificarChamado` (a automação)

- Inputs: `Titulo`, `Descricao` (Text)
- Outputs: `CategoriaId`, `PrioridadeId`, `Explicacao` (Text)
- Locais: `TextoNorm` (Text), `CategoriaAtual` (Categoria Identifier), `PontosAtual`, `MelhorPontos`, `Urgencia` (Integer), `Termos` (Text)

Fluxo:

1. **Assign:** `TextoNorm = NormalizarTexto(Titulo + " " + Descricao)` e `CategoriaId = Entities.Categoria.Outros`
2. **Aggregate** `GetRegras`: fonte `RegraTriagem`, filtro `RegraTriagem.IsAtivo`, ordenação por **`CategoriaId` crescente** (essencial). Se o Aggregate aplicar limite, deixe **Max. Records** vazio.
3. **For Each** em `GetRegras.List`. Dentro do laço:
    - **If** `GetRegras.List.Current.RegraTriagem.CategoriaId <> CategoriaAtual`. Se verdadeiro: `CategoriaAtual = GetRegras.List.Current.RegraTriagem.CategoriaId` e `PontosAtual = 0`.
    - **If** `Index(TextoNorm, " " + GetRegras.List.Current.RegraTriagem.Termo + " ") >= 0`. Se falso, volta ao laço. Se verdadeiro, **Assign**:

```
PontosAtual = PontosAtual + GetRegras.List.Current.RegraTriagem.PontosCategoria
Urgencia = Urgencia + GetRegras.List.Current.RegraTriagem.PontosUrgencia
Termos = Termos + If(Termos = "", "", ", ") + GetRegras.List.Current.RegraTriagem.Termo
```

Ainda dentro do laço, em seguida, **If** `CategoriaAtual <> NullIdentifier() and PontosAtual > MelhorPontos`. Se verdadeiro: `MelhorPontos = PontosAtual` e `CategoriaId = CategoriaAtual`. Volta ao laço.

4. Depois do laço, **Assign**:

```
PrioridadeId = If(Urgencia >= 5, Entities.Prioridade.Critica, If(Urgencia >= 3, Entities.Prioridade.Alta, If(Urgencia >= 1, Entities.Prioridade.Media, Entities.Prioridade.Baixa)))
Explicacao = If(Termos = "", "Nenhum termo reconhecido: revisar manualmente.", "Termos: " + Termos + ". Pontos de urgência: " + Urgencia)
```

## 4.3 `AbrirChamado`

Inputs: `Titulo`, `Descricao`, `SolicitanteNome`, `Setor`. Output: `ChamadoId`.

1. Chame `ClassificarChamado`.
2. **Aggregate** `GetPrioridade`, com filtro `Prioridade.Id = ClassificarChamado.PrioridadeId`.
3. `CreateChamado` com os inputs e:
    - `CategoriaId` e `CategoriaSugeridaId` = `ClassificarChamado.CategoriaId`
    - `PrioridadeId`, `ExplicacaoTriagem` = resultados da classificação
    - `StatusId = Entities.Status.Aberto`, `CriadoEm = CurrDateTime()`
    - `PrazoEm = AddHours(CurrDateTime(), GetPrioridade.List.Current.Prioridade.PrazoHoras)`
4. **Assign** `ChamadoId = CreateChamado.Id`.
5. `RegistrarHistorico`: "Chamado aberto e triado automaticamente. " + `ClassificarChamado.Explicacao`, autor "Triagem automática".

## 4.4 `AlterarStatus` (o workflow)

Inputs: `ChamadoId`, `NovoStatusId`, `AutorNome`, `Observacao` (Text). Outputs: `Sucesso` (Boolean), `Mensagem` (Text). Local: `Registro` (tipo Chamado).

Transições permitidas:

| De | Para | Exigência |
|---|---|---|
| Aberto | Em atendimento | Nome do técnico |
| Em atendimento | Resolvido | Solução com pelo menos 10 caracteres |
| Aberto ou Em atendimento | Cancelado | Justificativa com pelo menos 10 caracteres |
| Resolvido | Em atendimento | Motivo da reabertura, com pelo menos 10 caracteres |

1. **Aggregate** `GetChamado`, filtro `Chamado.Id = ChamadoId`. **Assign** `Registro = GetChamado.List.Current.Chamado`.
2. **If** `Trim(AutorNome) = ""` → `Mensagem = "Informe seu nome."` e **End**.
3. **If** com a condição abaixo. Se falso → `Mensagem = "Mudança de status não permitida."` e **End**.

```
(Registro.StatusId = Entities.Status.Aberto and (NovoStatusId = Entities.Status.EmAtendimento or NovoStatusId = Entities.Status.Cancelado))
or (Registro.StatusId = Entities.Status.EmAtendimento and (NovoStatusId = Entities.Status.Resolvido or NovoStatusId = Entities.Status.Cancelado))
or (Registro.StatusId = Entities.Status.Resolvido and NovoStatusId = Entities.Status.EmAtendimento)
```

4. **If** `Registro.StatusId <> Entities.Status.Aberto or NovoStatusId = Entities.Status.Cancelado` (precisa de texto). Se verdadeiro, outro **If** `Length(Trim(Observacao)) < 10` → `Mensagem = "Descreva com pelo menos 10 caracteres."` e **End**.
5. **Assign**:

```
Registro.ResponsavelNome = If(NovoStatusId = Entities.Status.EmAtendimento, AutorNome, Registro.ResponsavelNome)
Registro.Solucao = If(NovoStatusId = Entities.Status.Resolvido, Observacao, Registro.Solucao)
Registro.ResolvidoEm = If(NovoStatusId = Entities.Status.Resolvido, CurrDateTime(), NullDate())
Registro.StatusId = NovoStatusId
```

6. `UpdateChamado(Registro)`.
7. **Aggregate** `GetStatus`, filtro `Status.Id = NovoStatusId`. `RegistrarHistorico`: `"Status alterado para " + GetStatus.List.Current.Status.Label + ". " + Observacao`.
8. **Assign** `Sucesso = True` e `Mensagem = "Status atualizado."`.

## 4.5 `CorrigirCategoria`

Inputs: `ChamadoId`, `NovaCategoriaId`, `AutorNome`. Busque o chamado, altere só `CategoriaId`, atualize e registre no histórico "Categoria corrigida pela equipe". **Não altere `CategoriaSugeridaId`:** é a comparação entre as duas que mede o acerto da triagem.

## 4.6 `EscalarAtrasados` e o Timer

1. **Aggregate** `GetAtrasados`, filtros: `Chamado.PrazoEm < CurrDateTime()`, `not Chamado.IsEscalado` e `Chamado.StatusId = Entities.Status.Aberto or Chamado.StatusId = Entities.Status.EmAtendimento`.
2. **For Each**, com uma local `Registro` (Chamado):
    - `Registro = GetAtrasados.List.Current.Chamado`
    - `Registro.PrioridadeId = If(Registro.PrioridadeId = Entities.Prioridade.Baixa, Entities.Prioridade.Media, If(Registro.PrioridadeId = Entities.Prioridade.Media, Entities.Prioridade.Alta, Entities.Prioridade.Critica))`
    - `Registro.IsEscalado = True`
    - `UpdateChamado` e `RegistrarHistorico` ("Prazo vencido: prioridade elevada.", autor "Automação de prazos")
3. Output `Quantidade` (Integer) = `GetAtrasados.List.Length`.
4. Aba **Processes > Timers > Add Timer**: `TimerEscalarAtrasados`, Action = `EscalarAtrasados`, com horário diário às 07:00.

Publique.

# 5. Interface: `TriaChamados` (60 min)

Em **Manage Dependencies**, marque todas as entidades e as ações `AbrirChamado`, `AlterarStatus`, `CorrigirCategoria` e `EscalarAtrasados`. Em cada tela, marque o papel **Anonymous**, para o professor testar sem login.

## 5.1 `NovoChamado`

**Form** com 4 campos: título, descrição (Text Area), solicitante e setor. Todos com **Label** ligado ao campo e **Mandatory = True**. Botão "Abrir chamado": **If** `Form1.Valid` → `AbrirChamado` → **Destination** `ChamadoDetalhe(ChamadoId)`.

Acima do formulário, coloque o aviso: *"Ambiente de demonstração. Não informe senhas nem dados pessoais reais."*

## 5.2 `Chamados` (tela inicial)

- Aggregate com `Chamado`, `Categoria`, `Prioridade` e `Status`, ordenado por `PrioridadeId` e depois por `PrazoEm`.
- Dropdown de status ligado a `StatusFiltro`. Filtro: `StatusFiltro = NullIdentifier() or Chamado.StatusId = StatusFiltro`. No **OnChange**, atualize o Aggregate.
- **Table** com título (link para o detalhe), categoria, prioridade, status e prazo.
- Na coluna do prazo, um **If** que mostra o **texto** "Atrasado", e não só uma cor:

```
Chamado.PrazoEm < CurrDateTime() and (Chamado.StatusId = Entities.Status.Aberto or Chamado.StatusId = Entities.Status.EmAtendimento)
```

## 5.3 `ChamadoDetalhe` (input `ChamadoId`)

- Dados do chamado e a caixa **"Por que esta classificação?"**, com `ExplicacaoTriagem`.
- Campos `NomeAutor` e `Observacao` e quatro botões: **Iniciar atendimento / reabrir**, **Resolver**, **Cancelar** e **Corrigir categoria** (com um Dropdown).
- Os três primeiros chamam `AlterarStatus`. Depois, **Message** com `AlterarStatus.Mensagem` e atualização dos Aggregates.
- Lista do histórico, do mais novo para o mais antigo.

## 5.4 `Painel`

- Três cartões: chamados em aberto, atrasados e **sugestões mantidas**. O último é a parcela de chamados em que `CategoriaId = CategoriaSugeridaId`.
- Gráfico de colunas por categoria: Aggregate agrupado por `Categoria.Label`, com **Count** de `Chamado.Id`. Arraste o **Column Chart** e mapeie a lista de pontos: Label = categoria, Value = contagem.
- Botão **"Verificar atrasos agora"**, que chama `EscalarAtrasados`, mostra a quantidade e atualiza a tela.

**Componente do Forge:** o gráfico vem do **OutSystems Charts**, publicado no Forge. Se ele não aparecer na caixa de ferramentas, instale pelo Forge e adicione em Manage Dependencies. Tire um print da dependência.

# 6. Teste (15 min)

Abra estes chamados pela tela e compare. Os resultados vieram da simulação da mesma regra em Python.

| Título | Descrição | Categoria | Prioridade |
|---|---|---|---|
| Internet caiu no setor | Ninguém consegue trabalhar, está tudo parado. | Rede | Crítica |
| Impressora não imprime | A impressora do financeiro não puxa o papel. | Hardware | Baixa |
| Esqueci minha senha | Meu login foi bloqueado depois de três tentativas. | Acesso | Alta |
| Sistema fora do ar | Todos sem emitir nota, cliente esperando. | Sistema | Crítica |
| Notebook não liga | Preciso dele hoje para uma apresentação. | Hardware | Alta |
| Pintura da parede | A parede da sala está descascando. | Outros | Baixa |

Teste também:

- Resolver um chamado aberto sem iniciar o atendimento: deve ser **recusado**.
- Resolver com a observação vazia: deve ser **recusado**.
- "Verificar atrasos agora": deve elevar **3** chamados da carga, se você testar ainda no dia 31/12 à noite. Na segunda vez, deve elevar **0**.

O servidor pode usar outro fuso horário (UTC), então os horários podem aparecer 3 horas adiantados.

# 7. Prints para o README (5 min)

Salve na pasta `img`: `lista.png`, `novo.png`, `detalhe.png`, `painel.png`, `workflow.png` (fluxo de `ClassificarChamado`) e `modulos.png` (os três módulos).

# 8. Se o tempo apertar

**Às 20h30, corte nesta ordem:** Dropdown de filtro, `CorrigirCategoria` (e o cartão "sugestões mantidas"), botão Cancelar.

**Não corte:** triagem automática, três módulos, `AlterarStatus`, histórico e gráfico. São exigências do enunciado. Me avise do que cortou para eu tirar dos textos.

# 9. Se a sua conta for ODC

No ODC não há módulos como no OutSystems 11. A divisão fica assim:

- **Foundation:** uma **Library** `Texto_Lib`, com `NormalizarTexto`.
- **Core:** no app, pastas `Core` para entidades e Server Actions.
- **Interface:** as telas do mesmo app, chamando só as ações do `Core`.

As lógicas das seções 2 a 5 continuam valendo. Se o **Mentor** estiver disponível, cole o texto abaixo para gerar a base e depois confira cada regra com este guia:

```
Crie um app web em português chamado TriaChamados, para gestão de chamados internos de TI.
Entidades: Chamado (Titulo, Descricao, SolicitanteNome, Setor, Categoria, CategoriaSugerida, Prioridade, Status, ResponsavelNome, CriadoEm, PrazoEm, ResolvidoEm, ExplicacaoTriagem, Solucao, IsEscalado), HistoricoChamado (Chamado, Evento, AutorNome, CriadoEm) e RegraTriagem (Termo, Categoria, PontosCategoria, PontosUrgencia, IsAtivo).
Entidades estáticas: Categoria (Hardware, Rede, Sistema, Acesso, Outros), Status (Aberto, Em atendimento, Resolvido, Cancelado) e Prioridade com PrazoHoras (Crítica 4, Alta 8, Média 24, Baixa 72).
Telas: lista de chamados com filtro por status, formulário de novo chamado, detalhe com histórico e botões de mudança de status, e painel com chamados em aberto, atrasados e gráfico de colunas por categoria.
```

Me avise se for esse o caso, porque o documento e o README precisam mudar.
