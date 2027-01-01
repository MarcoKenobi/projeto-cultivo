# Guia do projeto

Leia este arquivo antes de criar algo novo. Os detalhes de cada script estão nos comentários `##`
(no Godot, `Ctrl + clique` no nome de uma classe abre a documentação).

## Onde fica cada coisa

    Cenários/
      Jogo/              jogo.tscn (cena principal: Handlers + Interface)
      Interfaces/        interface.tscn/.gd (menu lateral e telas), tema_cultivo.tres
        Componentes/     peças reutilizáveis
      Telas/
        Clicker/         Treino
        Gerador/         Meditação
        Upgrades/        Habilidades
        Configuracoes/   janela de Configurações
        Corpo/           Corpo e Saúde
        Exploracao/      Estudo e Exploração
        Inventario/      itens carregados
        EmConstrucao/    tela provisória (Conversa)
    Scripts/
      calculos/          ganhos.gd: quanto cada ação rende, e por quê
      data/              data.gd: TUDO que será salvo
      handlers/          regras de cada sistema
      upgrades/          upgrade.gd (base) e um script por habilidade
    assets/Icons/        ícones (veja GUIA_ICONES.md)

## Como as peças conversam

    Botão na tela  ->  Handler (regra)  ->  Data (valor guardado)
                          |
                          +-> Signal -> textos e habilidades se atualizam

- **Data** só guarda valores. **Handlers** são os únicos que alteram recursos e saúde.
- Menu: o botão chama uma função em `interface.gd`, que emite `Pedido_Navegador`.
  Cada tela compara com o seu `view` e aparece ou se esconde.

## Padrão de nomes

| Tipo | Padrão | Exemplo |
|---|---|---|
| Pastas em Cenários | Maiúscula, sem acento | `Telas/Gerador` |
| Arquivos | minúsculas com `_` | `handler_interna.gd` |
| class_name | PascalCase | `TelaGerador`, `HandlerInterna` |
| Nós | PascalCase (botões do menu: `Link...`) | `LinhaUpgrade` |
| Variáveis e funções | minúsculas com `_` | `cultivar_interna()` |

Componentes e telas novas não levam o prefixo "teste".

## Receitas

### Nova habilidade
Passo a passo no topo de `Telas/Upgrades/upgrades.gd`.

### Nova tela
1. Em `interface.gd`, adicione um nome no **final** do `enum Views` e uma função `_on_link_..._pressed()`.
2. Crie a cena em `Telas/NomeDaTela/` (copie `em_construcao.gd` como ponto de partida).
3. Em `interface.tscn`, coloque a cena dentro de `Visão`; no Inspetor, escolha `User Interface` e `View`.
4. Duplique um botão `Link...` do menu e ligue o Signal `pressed` à nova função.

Para ativar Conversa, troque a cópia `Tela...` em `Visão` pela cena definitiva.

### Novo recurso
1. Campo `@export var nome : int = 0` em `data.gd`.
2. Em `interface.tscn`, duplique uma linha de `Recursos/Lista` (ex.: `Inata`) e preencha
   `Recurso` (igual ao campo) e `Nome Em Tela`.
3. Para gerar ou gastar: `HandlerRecursos.ref.cultivar("nome", 1)` ou `.consumir("nome", 5)`.

### Novo sistema
1. Valores em `data.gd`.
2. `Scripts/handlers/handler_nome.gd` (use `handler_recursos.gd` como modelo).
3. Em `jogo.tscn`, adicione um Node com esse script dentro de `Handlers`, antes da Interface.

### Nova ação (cartão)
As telas de Treino, Meditação e Exploração têm uma `Grade` de 4 lugares.
1. Coloque uma instância de `Componentes/cartao_acao.tscn` em um dos lugares.
2. Preencha no Inspetor: nome da ação, texto, ícone, dica, alternável, progresso e detalhes
   (`Compacto` serve para empilhar várias, como nos campos).
3. No script da tela, ligue o signal do `botao` do cartão.
4. Registre o cartão: `HandlerAtividade.ref.registrar("nome", cartao)`. A barra superior passa
   a mostrá-lo sozinha.
5. Ações se excluem: chame `HandlerAtividade.ref.iniciar("nome")` ao começar, e pare a sua
   quando `atividade_iniciada` trouxer outro nome.

### Barra superior, detalhes e textos flutuantes
- Barra superior (ação de outra tela + Diário): `Componentes/barra_acoes.gd`.
  Só mostra ações de outras telas; ativada pela barra, a ação continua nela.
- Janela de detalhes (passar o mouse na barra de andamento ou na frase): `cartao_acao.gd`.
- Números e avisos que somem: `Flutuante.mostrar(...)`, em `Componentes/flutuante.gd`.

### Exploração, itens e estudo
- Etapas, liberações e chances da coleta: `handlers/handler_exploracao.gd`.
- Itens e suas dicas: `handlers/handler_inventario.gd` (passo a passo no topo).
- Estudo (níveis): `handlers/handler_estudo.gd`; tela em `Telas/Exploracao/cartao_estudo.gd`.

### Diário (LOG) e Buggos
**Em tela o LOG se chama "Diário".** No código continua "log" (`HandlerLog`, `Telas/Log/`,
`Views.LOG`). Todo texto novo para o jogador deve dizer "Diário".
- Frases, limite de dano e tempo de soma: `handlers/handler_log.gd`; tela em `Telas/Log/`.
- Dicas dos termos destacados: `calculos/glossario.gd` e `_destaque(texto, chave)`.
- Chances e dano dos ataques na coleta: `handlers/handler_buggos.gd`.
- Evento novo: escreva a frase em `FRASES` e chame `HandlerLog.ref.registrar(...)`.
- "Buggo" é o apelido popular; os mais sábios usam "Besouro-Couraça" ("Besouros-Couraça").

### Produzir e tratamentos
- "Produzir" em tela; no código continua "preparo".
- Receitas: `RECEITAS` em `handlers/handler_preparo.gd` ("requer" = item a analisar antes).
- Nada vem pré-selecionado, e só aparece o que foi descoberto.
- Compressa e chás (cura, duração, chance): `TRATAMENTOS` em `handlers/handler_cura.gd`;
  menus em `Telas/Corpo/`.
- Tratar é uma ação: liga `HandlerAtividade.ref.pausada`. **Toda ação nova deve parar de
  avançar enquanto ela estiver ligada** (veja o `_process` de `cartao_estudo.gd`).
- Partes e recursos só mudam durante uma ação ou como resultado dela.

### Troféus e durabilidade
Item com `"durabilidade"` gasta usos (`HandlerInventario.ref.usar`), e só some no último.
Tags e descrições: `TAG_...` e `DESCRICAO_TAGS` em `handler_inventario.gd`.

### Caçar
`Telas/Exploracao/cartao_caca.gd`; chances em `handlers/handler_buggos.gd`.

### Opções do jogador
`Scripts/data/opcoes.gd` (salvas em `user://opcoes.cfg`, separadas do jogo salvo).

### Estudar e Analisar
- "Estudar" (`cartao_estudo.gd`): temas em `HandlerEstudo.TEMAS`, sem gastar itens.
- "Analisar" (`cartao_analise.gd`): o antigo estudo de itens; liberado com "Princípios Básicos" 10/10.

### Rótulos nos tooltips
Linha começada por `Dica.MARCA_ROTULO`, no fim do texto, aparece pequena e azul no canto.

### Consumíveis e toxicidade
Todo item usado no corpo leva `"tags": [TAG_CONSUMIVEL]` e `"toxicidade"` (em %, até 100).
Toxicidade 0 não aparece em tela. Com 25% ou mais: "Impurezas no Sangue", -10% de Energia Interna
(`handlers/handler_toxicidade.gd`). Ainda falta mostrar o estado e uma forma de expurgar.

### Concentração e Condicionamento Físico
Ganhos e limites: `handlers/handler_recursos.gd`. Aceleração: `calculos/impulso.gd`.
Vigor máximo (e do Condicionamento): 20% da Energia Inata, em `handler_folego.gd`.

### Durabilidade do corpo
Limite de cada parte = Energia Inata (nascimento) x `teto_corpo` (%) em `data.gd`.
Para melhorar uma parte no futuro, aumente o teto dela (até 100).

### Reinos de Cultivo, camadas e Progresso de Cultivo
**Todos os números ficam em `Scripts/calculos/progressao.gd`**: estágios (nome, dica, Capacidade, ganho,
PC), vazamento e `RITMO` (use 5.0 para testar depressa, e volte para 1.0).
Regras em `handlers/handler_reinos.gd` e `handler_interna.gd`; painel em `Componentes/painel_reino.gd`.
- Em tela sempre "Progresso de Cultivo"; no código, `pc`.
- Entre camadas: "Avançar". Entre reinos: "Superar uma Barreira" (gasta uma Capacidade de Energia Interna).
- Acima da Capacidade a energia vaza; a Meditação rende metade. A Capacidade não é mostrada ao jogador.
- O estágio 0 (Mortal) está reservado para o tutorial (fase 2); o jogo começa no estágio 1.
Ganho do Treino = base da camada x habilidade x saúde dos braços x impurezas.
Meditação = base da camada x habilidade x impurezas.
- Habilidades por camada (Fortalecer, Respiração): um nível por camada, até 8; custo em fração da Capacidade.

### Menu de recursos e termos
`Componentes/painel_recursos.gd`: cada recurso aparece quando surge, na ordem de `ORDEM`; depois de
`LINHAS_INTEIRAS` eles dividem a linha em duas colunas. `caixa_pensamento.gd`: aviso central.
- Termo padrão em tela: "No inventário:" (não usar "Em mãos").

### Ganhos, bônus e penalidades
As contas e a análise colorida ficam só em `Scripts/calculos/ganhos.gd`.
Um bônus ou penalidade novo entra na função do ganho E na função de análise.

### Vigor, ferimentos e cura
**Em tela é "Vigor"; no código continua "folego"** (`HandlerFolego`, `data.folego`).
- Vigor (máximo, custo, recuperação natural e meditando): `handlers/handler_folego.gd`.
- Ferimentos (chance, dano, cura no descanso, braço inutilizado): `handlers/handler_corpo.gd`.
- Telas: `Telas/Corpo/` (durabilidade) e `Telas/Inventario/`.

### Dicas (tooltips)
No `Tooltip Text`: a explicação e, em outra linha, a frase entre aspas. O nó precisa usar
`botao_com_dica.gd` ou ter a função `_make_custom_tooltip` (veja `dica.gd`).

## Créditos
Ficam em `Telas/Configuracoes/menu_configuracoes.tscn`, no nó `Equipe`.


## Diário com abas, chá incerto e layout em blocos (31/12/2026)

- **Diário** (`Telas/Log/log.gd`): abas Histórico (padrão), Itens e Bestiário. Itens e Bestiário usam `catalogo_diario.gd`; uma aba nova (ex: Locais) só precisa montar as entradas.
- **Dados novos** (`data.gd`): `itens_vistos`, `bestiario`, `efeitos_vistos`.
- **Chá medicinal (?)**: um efeito sorteado por uso (pesos em `HandlerCura.EFEITOS`): cura 30, toxina 30, Concentração 10, Vigor 10, cólica 8, Energia Interna 6, expurgo 6.
- **Tag oculta "Tóxico"**: marca que o item pode intoxicar; aparece no Diário depois de sentida. Chance e valor ficam na tabela de efeitos, não na tag.
- **Toxicidade**: aparece em Corpo e Saúde quando maior que 0. Meditar expurga 1% a cada 6 ciclos (`CICLOS_POR_EXPURGO`; 0 desliga).
- **Estudo e Exploração**: grade de 4 lugares; Estudar e Analisar lado a lado embaixo.
- **Habilidades**: cartões compactos em 2 colunas, agrupados pela `categoria` de cada Upgrade.

## REGRAS DE LAYOUT (conferir antes de mexer em qualquer tela)

- A barra superior tem **altura fixa** (`barra_acoes.gd`, nó "caixa"). Ela flutua sobre um espaço
  reservado (margem de cima de `Visão`): se crescer, corta o topo de todas as telas. Não remover a caixa.
- Telas de ação usam a **mesma grade de 4 lugares**, com cartões de largura contida e centralizados.
  Não esticar botões na largura toda.
