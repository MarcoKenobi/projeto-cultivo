class_name LabelInterna
extends Label
## Mostra a quantidade atual de Energia Interna

## Conexão com os Signals do handler_interna
func _ready() -> void:
	update_text()
	HandlerInterna.ref.interna_cultivada.connect(update_text)
	HandlerInterna.ref.interna_consumida.connect(update_text)

## Atualiza o texto para a quantidade atual de Energia interna
func update_text(_quantity : int = -1) -> void:
	text = "Energia Interna : %s" %HandlerInterna.ref.interna()

## Mostra a dica no padrão do jogo (veja dica.gd)
func _make_custom_tooltip(for_text : String) -> Object:
	return Dica.criar(for_text)
