class_name TesteInterface
extends Control
## Controle principal das Interfaces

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
