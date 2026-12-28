class_name BarraFolego
extends VBoxContainer
## Texto e barra de Fôlego, usados nas telas de Treino e Meditação

## Partes do componente
@onready var texto : Label = $Texto
@onready var barra : ProgressBar = $Barra

## Passa a ouvir o HandlerFolego
func _ready() -> void:
	HandlerFolego.ref.folego_alterado.connect(atualizar)
	barra.max_value = HandlerFolego.FOLEGO_MAXIMO
	atualizar()

## Atualiza o texto e o preenchimento
func atualizar() -> void:
	texto.text = "Fôlego: %s / %s" % [HandlerFolego.ref.folego(), HandlerFolego.FOLEGO_MAXIMO]
	barra.value = HandlerFolego.ref.folego()

## Mostra a dica no padrão do jogo (veja dica.gd)
func _make_custom_tooltip(for_text : String) -> Object:
	return Dica.criar(for_text)
