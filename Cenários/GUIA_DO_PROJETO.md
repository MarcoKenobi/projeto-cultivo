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
1. Troque um `Espaco...` por uma instância de `Componentes/cartao_acao.tscn`.
2. Preencha no Inspetor: texto, ícone, dica, alternável, progresso e detalhes.
3. No script da tela, ligue o signal do `botao` do cartão.
4. Ações se excluem: chame `HandlerAtividade.ref.iniciar("nome")` ao começar, e pare a sua
   quando `atividade_iniciada` trouxer outro nome.

### Novo item de inventário
Passo a passo no topo de `handlers/handler_inventario.gd`.

### Reinos de Cultivo
Nomes, custos e multiplicadores ficam na lista `REINOS` em `Scripts/handlers/handler_reinos.gd`.
O painel do menu lateral é `Componentes/painel_reino.gd`.
Ganho do Treino = habilidade x reino x saúde dos braços. Meditação = habilidade x reino.

### Ganhos, bônus e penalidades
As contas e a análise colorida ficam só em `Scripts/calculos/ganhos.gd`.
Um bônus ou penalidade novo entra na função do ganho E na função de análise.

### Fôlego, ferimentos e cura
- Fôlego (máximo, custo, recuperação): `handlers/handler_folego.gd`; aparece no menu lateral.
- Ferimentos (chance, dano, cura no descanso, braço inutilizado): `handlers/handler_corpo.gd`.
- Exploração (quantas até achar ervas): `handlers/handler_exploracao.gd`; durações em
  `Telas/Exploracao/exploracao.gd`.
- Telas: `Telas/Corpo/` (durabilidade) e `Telas/Inventario/`.

### Dicas (tooltips)
No `Tooltip Text`: a explicação e, em outra linha, a frase entre aspas. O nó precisa usar
`botao_com_dica.gd` ou ter a função `_make_custom_tooltip` (veja `dica.gd`).

## Créditos
Ficam em `Telas/Configuracoes/menu_configuracoes.tscn`, no nó `Equipe`.
