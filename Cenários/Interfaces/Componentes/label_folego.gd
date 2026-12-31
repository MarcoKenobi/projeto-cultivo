class_name LabelFolego
extends Label
## Mostra o Vigor no menu lateral, junto dos outros recursos ("folego" no código)

## Escreve o valor atual e passa a ouvir o HandlerFolego
func _ready() -> void:
	HandlerFolego.ref.folego_alterado.connect(atualizar)
	## O máximo acompanha a Energia Inata
	HandlerRecursos.ref.recurso_alterado.connect(atualizar.unbind(1))
	atualizar()

## Atualiza o texto
func atualizar() -> void:
	text = "Vigor : %s / %s" % [HandlerFolego.ref.folego(), HandlerFolego.ref.maximo()]

## Mostra a dica no padrão do jogo (veja dica.gd)
func _make_custom_tooltip(for_text : String) -> Object:
	return Dica.criar(for_text)
