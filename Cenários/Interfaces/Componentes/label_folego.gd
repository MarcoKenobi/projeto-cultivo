class_name LabelFolego
extends Label
## Mostra o Fôlego no menu lateral, junto dos outros recursos

## Escreve o valor atual e passa a ouvir o HandlerFolego
func _ready() -> void:
	HandlerFolego.ref.folego_alterado.connect(atualizar)
	atualizar()

## Atualiza o texto
func atualizar() -> void:
	text = "Fôlego : %s / %s" % [HandlerFolego.ref.folego(), HandlerFolego.FOLEGO_MAXIMO]

## Mostra a dica no padrão do jogo (veja dica.gd)
func _make_custom_tooltip(for_text : String) -> Object:
	return Dica.criar(for_text)
