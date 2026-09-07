class_name LabelInterna
extends Label
## Mostra a quantidade atual de Energia Interna

#TODO Gambiarra TEMPORÁRIA para atualizar o texto sempre
func _process(delta: float) -> void:
	update_text()

## Atualiza o texto para a quantidade atual de Energia interna
func update_text() -> void:
	text = "Energia Interna : %s" %Jogo.ref.data.interna
