# Guia de ícones

Ícones do Lucide (lucide.dev), versão 0.400.0, com a cor trocada para branco.

## Como trocar um ícone
1. Baixe o SVG em lucide.dev/icons e salve nesta pasta.
2. Abra no Bloco de Notas, troque `currentColor` por `#ffffff` e ajuste `width` e `height` para 64.
3. Troque no lugar indicado na tabela abaixo.

- **Inspetor:** selecione o nó e arraste o arquivo para `Icon` (botões), `Texture` (TextureRect) ou `Icone` (telas provisórias).
- **Script:** mude o caminho dentro de `preload("res://assets/Icons/nome.svg")`.

## Onde cada ícone está

| Ícone | Onde aparece | Onde trocar |
|---|---|---|
| pencil | Botão do lápis (editar o nome) | interface.tscn > Nome/Linha/BotaoEditar |
| moon | Menu: Meditação e Descanso | interface.tscn > Acoes/LinkMeditação |
| swords | Menu: Treinar Artes Marciais | interface.tscn > Acoes/LinkFísico |
| compass | Menu e ação Explorar os campos | interface.tscn > Acoes/LinkEstudo, exploracao.tscn > Grade/Acao1 e exploracao.gd |
| messages-square | Menu e tela: Conversar e Interagir | interface.tscn > Acoes/LinkConversar e TelaConversa |
| sparkles | Menu: Habilidades | interface.tscn > Habilidades/LinkUpgrades |
| person-standing | Menu e tela: Corpo e Saúde | interface.tscn > Habilidades/LinkCorpo e TelaCorpo |
| zap | Recurso: Energia Interna | interface.tscn > Recursos/Lista/Energia/Icone |
| flame | Recurso: Energia Inata | interface.tscn > Recursos/Lista/Inata/Icone |
| heart-pulse | Recurso: Condicionamento Físico | interface.tscn > Recursos/Lista/Condicionamento/Icone |
| target | Recurso: Concentração | interface.tscn > Recursos/Lista/Concentracao/Icone |
| settings | Menu: Configurações | interface.tscn > BotaoConfiguracoes |
| dumbbell | Botão TREINAR | clicker.tscn > Grade/Acao1 (Icone Botao) |
| flower-2 | Botão MEDITAR (parado) | gerador.tscn > Grade/Acao1 E gerador.gd (ICONE_MEDITAR) |
| pause | Ação em andamento | gerador.gd e exploracao.gd (ICONE_PARAR) |
| backpack | Menu: Inventário | interface.tscn > Habilidades/LinkInventario |
| sprout | Itens de ervas e ação Coletar ervas | handler_inventario.gd, exploracao.tscn e exploracao.gd |
| glass-water | Ação Tomar água fresca | exploracao.tscn e exploracao.gd |
| book-open | Ação Estudar | exploracao.tscn > Grade/Estudo e cartao_estudo.gd |
| bug | Item Carcaça de Buggo | handler_inventario.gd |
| scroll-text | Botão LOG da barra superior | barra_acoes.gd |
| brain | Habilidade Fortalecer Concentração | up_clicker_01.gd (icon) |
| turtle | Habilidade Respiração da Tartaruga | up_gerador_01.gd (icon) |
| wind | Recurso: Fôlego e habilidade Circulação dos Meridianos | interface.tscn > Recursos/Lista/Folego/Icone e up_gerador_02.gd |
| arrow-up | Botão Adquirir | linha_upgrade.gd (ICONE_ADQUIRIR) |
| check | Botão Máximo | linha_upgrade.gd (ICONE_MAXIMO) |
| x | Fechar Configurações | menu_configuracoes.tscn > BotaoFechar |
| music | Aba Áudio: Música | menu_configuracoes.tscn > Musica/Icone |
| volume-2 | Aba Áudio: Efeitos sonoros | menu_configuracoes.tscn > Efeitos/Icone |
| save | Botão Salvar | menu_configuracoes.tscn > Salvar |
| folder-open | Botão Carregar | menu_configuracoes.tscn > Carregar |

## Resolução (padrão do projeto: 64 px)
**Todo ícone novo precisa de `Mipmaps > Generate` ligado** (aba Importar > Reimportar).
Sem isso ele fica serrilhado e destoa dos outros.

Todo SVG, atual ou futuro, deve ter `width="64" height="64"`.
- Nos botões, o tamanho em tela é limitado por `Button/constants/icon_max_width` (24) no tema.
- Nos TextureRect, use `Custom Minimum Size` e `Expand Mode = Ignore Size`.
- Para reduzir sem serrilhado: selecione os SVGs, aba Importar, ligue
  `Mipmaps > Generate` e clique em Reimportar.

## Distância entre ícone e texto
- O espaço mínimo é `Button/constants/h_separation`, no `tema_cultivo.tres`.
- Em botões largos e centralizados, o ícone fica na borda esquerda e o texto no meio.
  Por isso TREINAR e MEDITAR têm 176 de largura: diminua a largura para aproximar.
