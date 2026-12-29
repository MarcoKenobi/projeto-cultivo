class_name Interface
extends Control
## Controle principal das Interfaces
##
## Como o visual funciona (minimalista: preto, cinza e branco):
## - "tema_cultivo.tres" (nesta pasta) define cores e bordas de botões, painéis,
##   linhas, barra de progresso, abas, campo de texto e caixas de dica
## - O tema está no nó Interface (propriedade "Theme"), e todos os filhos herdam
## - "Fundo" (ColorRect) é a cor de fundo; "Menu/Fundo" (Panel) é a caixa do menu
## - Tamanhos de fonte específicos ficam em "Theme Overrides" de cada nó
## - Dicas: escritas no "Tooltip Text" de cada nó, no padrão explicado em Componentes/dica.gd
## - Os itens do menu (nomes "Link...") são Buttons com "Flat" ligado, pois
##   LinkButton não aceita ícone
## - Ícones ficam em res://assets/Icons/ (veja GUIA_ICONES.md nessa pasta)
##
## Menu lateral (Menu/Margem/Lista), de cima para baixo:
## - "Nome": nome do personagem (Componentes/campo_nome.gd)
## - "Acoes": Meditação, Treino, Estudo e Conversa
## - "Habilidades": Habilidades, Corpo e Saúde e Inventário, separados das ações
## - "Recursos": uma linha (ícone + texto) para cada recurso, incluindo o Fôlego
## - "BotaoConfiguracoes": abre o nó MenuConfiguracoes
##
## Barra superior (BarraAcoes): à esquerda a ação mais recente, à direita o LOG
## (Componentes/barra_acoes.gd). "Visão" é um MarginContainer: a margem de cima
## reserva o espaço da barra, e as telas não precisam de título no topo
##
## Para criar uma tela nova, veja res://Cenários/GUIA_DO_PROJETO.md
## (nomes novos em "Views" sempre no FINAL, pois as cenas guardam o número)

## Lista de Views
enum Views {
	GERADOR,
	CLICKER,
	UPGRADES,
	ESTUDO,
	CONVERSA,
	CORPO,
	INVENTARIO,
	LOG,
}

## Sinal quando algo pede Navegação (Inclui a "view alvo")
signal Pedido_Navegador (view : Views)

## Ativa quando se clica no link do Clicker/Treino Físico
func _on_link_físico_pressed() -> void:
	Pedido_Navegador.emit(Views.CLICKER)

## Ativa quando se clica no link do Gerador/Meditação
func _on_link_meditação_pressed() -> void:
	Pedido_Navegador.emit(Views.GERADOR)

## Ativa quando se clica no link das Habilidades/Upgrades
func _on_link_upgrades_pressed() -> void:
	Pedido_Navegador.emit(Views.UPGRADES)

## Ativa quando se clica em Estudo e Exploração
func _on_link_estudo_pressed() -> void:
	Pedido_Navegador.emit(Views.ESTUDO)

## Ativa quando se clica em Conversar e Interagir
func _on_link_conversar_pressed() -> void:
	Pedido_Navegador.emit(Views.CONVERSA)

## Ativa quando se clica em Corpo e Saúde
func _on_link_corpo_pressed() -> void:
	Pedido_Navegador.emit(Views.CORPO)

## Ativa quando se clica em Inventário
func _on_link_inventario_pressed() -> void:
	Pedido_Navegador.emit(Views.INVENTARIO)

## Ativa quando se clica em Configurações (abre por cima, sem trocar de tela)
func _on_botao_configuracoes_pressed() -> void:
	$MenuConfiguracoes.abrir()
