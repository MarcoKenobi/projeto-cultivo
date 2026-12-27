class_name TesteInterface
extends Control
## Controle principal das Interfaces
##
## Como o visual funciona (minimalista: preto, cinza e branco):
## - "tema_cultivo.tres" (nesta pasta) define cores e bordas de botões, painéis,
##   linhas, barra de progresso e caixas de dica
## - O tema está no nó TesteInterface (propriedade "Theme"), e todos os filhos herdam
## - "Fundo" (ColorRect) é a cor de fundo; "Menu/Fundo" (Panel) é a caixa do menu
## - Tamanhos de fonte específicos ficam em "Theme Overrides" de cada nó
## - Textos ao passar o mouse ficam em "Tooltip Text" de cada botão
## - Os itens do menu (nomes "Link...") agora são Buttons com "Flat" ligado, pois
##   LinkButton não aceita ícone. Os nomes e Signals "pressed" continuam os mesmos
## - Ícones ficam em res://assets/Icons/ (Lucide) e são postos na propriedade "Icon"

## Lista de Views
enum Views {
	GERADOR,
	CLICKER,
	UPGRADES,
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
