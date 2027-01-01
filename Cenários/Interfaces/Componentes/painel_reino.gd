class_name PainelReino
extends VBoxContainer
## Painel do menu lateral: Reino, camada, Progresso de Cultivo e o botão de
## "Avançar" / "Superar uma Barreira"
## As regras ficam no HandlerReinos, e os números em progressao.gd
## A camada e a barra de progresso são criadas aqui por código

## Texto com tooltip no padrão do jogo
class RotuloDica extends Label:
	func _make_custom_tooltip(for_text : String) -> Object:
		return Dica.criar(for_text)

## Partes do painel que vêm da cena
@onready var nome_reino : Label = $NomeReino
@onready var botao : Button = $BotaoRomper

var _camada : RotuloDica
var _progresso : RotuloDica
var _barra : ProgressBar

## Monta o painel, liga o botão e passa a ouvir as mudanças
func _ready() -> void:
	_camada = _criar_rotulo(15, Color(0.9, 0.9, 0.9))
	_progresso = _criar_rotulo(13, Color(0.68, 0.68, 0.68))
	_progresso.tooltip_text = "Toda Energia Interna que você gera conta como Progresso de Cultivo. Gastá-la depois não o desfaz.\n\"O rio passa, mas o leito que ele cavou fica.\""
	
	_barra = ProgressBar.new()
	_barra.custom_minimum_size = Vector2(0, 6)
	_barra.show_percentage = false
	_barra.step = 0.0
	add_child(_barra)
	move_child(_barra, botao.get_index())
	
	botao.pressed.connect(_on_avancar)
	HandlerInterna.ref.interna_cultivada.connect(atualizar.unbind(1))
	HandlerInterna.ref.interna_consumida.connect(atualizar.unbind(1))
	HandlerInterna.ref.interna_vazou.connect(atualizar)
	HandlerReinos.ref.progresso_alterado.connect(atualizar)
	HandlerReinos.ref.estagio_alterado.connect(atualizar.unbind(1))
	atualizar()

## Rótulo novo, colocado antes do botão
func _criar_rotulo(tamanho : int, cor : Color) -> RotuloDica:
	var rotulo : RotuloDica = RotuloDica.new()
	rotulo.mouse_filter = Control.MOUSE_FILTER_STOP
	rotulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rotulo.add_theme_font_size_override("font_size", tamanho)
	rotulo.add_theme_color_override("font_color", cor)
	add_child(rotulo)
	move_child(rotulo, botao.get_index())
	return rotulo

## Atualiza textos, barra e botão
## O botão fica desabilitado enquanto não dá para avançar, e some na última camada
func atualizar() -> void:
	var reinos : HandlerReinos = HandlerReinos.ref
	nome_reino.text = reinos.nome()
	_camada.text = reinos.nome_camada()
	_camada.tooltip_text = reinos.dica_camada()
	_progresso.text = "Progresso de Cultivo: %s / %s" % [floori(reinos.pc() + HandlerReinos.FOLGA), reinos.pc_necessario()]
	_barra.max_value = reinos.pc_necessario()
	_barra.value = reinos.pc()
	
	botao.visible = not reinos.no_ultimo_estagio()
	botao.disabled = not reinos.pode_avancar()
	## Dica: explicação + frase entre aspas (padrão de dica.gd)
	if reinos.barreira():
		botao.text = "Superar uma Barreira"
		botao.tooltip_text = "Exige o Progresso de Cultivo completo e o corpo repleto de Energia Interna, que será gasta na passagem.\n\"Quem força a porta antes da hora costuma quebrar a própria mão.\""
	else:
		botao.text = "Avançar"
		botao.tooltip_text = "Com o Progresso de Cultivo completo, passe para a próxima camada. Não custa nada.\n\"Um degrau de cada vez também leva ao céu.\""

## Tenta subir de camada
func _on_avancar() -> void:
	HandlerReinos.ref.avancar()
