# Guia de ícones

Ícones do Lucide (lucide.dev), versão 0.400.0, com a cor trocada para branco.

## Como trocar um ícone
1. Baixe o SVG em lucide.dev/icons e salve nesta pasta.
2. Abra no Bloco de Notas, troque `currentColor` por `#ffffff` e salve.
3. Troque no lugar indicado na tabela abaixo.

- **Inspetor:** selecione o nó e arraste o arquivo para `Icon` (botões), `Texture` (TextureRect) ou `Icone` (telas provisórias).
- **Script:** mude o caminho dentro de `preload("res://assets/Icons/nome.svg")`.

## Onde cada ícone está

| Ícone | Onde aparece | Onde trocar |
|---|---|---|
| pencil | Botão do lápis (editar o nome) | teste_interface.tscn > Nome/Linha/BotaoEditar |
| moon | Menu: Meditação e Descanso | teste_interface.tscn > Acoes/LinkMeditação |
| swords | Menu: Treinar Artes Marciais | teste_interface.tscn > Acoes/LinkFísico |
| compass | Menu e tela: Estudo e Exploração | teste_interface.tscn > Acoes/LinkEstudo e ViewEstudo |
| messages-square | Menu e tela: Conversar e Interagir | teste_interface.tscn > Acoes/LinkConversar e ViewConversa |
| sparkles | Menu: Habilidades | teste_interface.tscn > Habilidades/LinkUpgrades |
| person-standing | Menu e tela: Corpo e Saúde | teste_interface.tscn > Habilidades/LinkCorpo e ViewCorpo |
| zap | Recurso: Energia Interna | teste_interface.tscn > Recursos/Lista/Energia/Icone |
| flame | Recurso: Energia Inata | teste_interface.tscn > Recursos/Lista/Inata/Icone |
| heart-pulse | Recurso: Condicionamento Físico | teste_interface.tscn > Recursos/Lista/Condicionamento/Icone |
| target | Recurso: Concentração | teste_interface.tscn > Recursos/Lista/Concentracao/Icone |
| settings | Menu: Configurações | teste_interface.tscn > BotaoConfiguracoes |
| dumbbell | Botão TREINAR | teste_clicker.tscn > Button |
| flower-2 | Botão MEDITAR (parado) | teste_gerador.tscn > Button E teste_gerador.gd (ICONE_MEDITAR) |
| pause | Botão MEDITAR (ativo) | teste_gerador.gd (ICONE_PARAR) |
| brain | Upgrade Fortalecer Concentração | up_clicker_01.gd (icon) |
| turtle | Upgrade Respiração da Tartaruga | up_gerador_01.gd (icon) |
| wind | Upgrade Circulação dos Meridianos | up_gerador_02.gd (icon) |
| arrow-up | Botão Adquirir | teste_upgrades.gd (ICONE_ADQUIRIR) |
| check | Botão Máximo | teste_upgrades.gd (ICONE_MAXIMO) |
| x | Fechar Configurações | menu_configuracoes.tscn > BotaoFechar |
| music | Aba Áudio: Música | menu_configuracoes.tscn > Musica/Icone |
| volume-2 | Aba Áudio: Efeitos sonoros | menu_configuracoes.tscn > Efeitos/Icone |
| save | Botão Salvar | menu_configuracoes.tscn > Salvar |
| folder-open | Botão Carregar | menu_configuracoes.tscn > Carregar |

## Resolução (padrão do projeto: 64 px)
Todo SVG, atual ou futuro, deve ter `width="64" height="64"`.
- Nos botões, o tamanho em tela é limitado por `Button/constants/icon_max_width` (24) no tema.
- Nos TextureRect, use `Custom Minimum Size` e `Expand Mode = Ignore Size`.
- Para reduzir sem serrilhado: selecione os SVGs, aba Importar, ligue
  `Mipmaps > Generate` e clique em Reimportar.

## Distância entre ícone e texto
- O espaço mínimo é `Button/constants/h_separation`, no `tema_cultivo.tres`.
- Em botões largos e centralizados, o ícone fica na borda esquerda e o texto no meio.
  Por isso TREINAR e MEDITAR têm 176 de largura: diminua a largura para aproximar.
