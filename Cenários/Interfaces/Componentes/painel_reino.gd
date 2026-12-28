class_name PainelReino
extends VBoxContainer
## Painel do menu lateral: mostra o Reino de Cultivo e o botão de Rompimento
## As regras e os valores ficam em res://Scripts/handlers/handler_reinos.gd

## Partes do painel
@onready var nome_reino : Label = $NomeReino
@onready var botao : Button = $BotaoRomper

## Liga o botão e passa a ouvir as mudanças de energia e de reino
func _ready() -> void:
	botao.pressed.connect(_on_romper)
	HandlerInterna.ref.interna_cultivada.connect(atualizar.unbind(1))
	HandlerInterna.ref.interna_consumida.connect(atualizar.unbind(1))
	HandlerReinos.ref.reino_rompido.connect(atualizar.unbind(1))
	atualizar()

## Atualiza o nome, o botão e a dica
## O botão fica desabilitado enquanto falta energia, e some no último reino
func atualizar() -> void:
	var reinos : HandlerReinos = HandlerReinos.ref
	nome_reino.text = "%s (x%s)" % [reinos.nome(), reinos.multiplicador()]
	botao.visible = not reinos.no_ultimo_reino()
	botao.text = "Romper (%s)" % reinos.custo_rompimento()
	botao.disabled = not reinos.pode_romper()
	## Dica: explicação + frase entre aspas (padrão de dica.gd)
	botao.tooltip_text = "Gaste Energia Interna para alcançar o próximo reino e multiplicar o ganho de Treino e Meditação.\n\"Quem força a porta antes da hora costuma quebrar a própria mão.\""

## Tenta o Rompimento
func _on_romper() -> void:
	HandlerReinos.ref.romper()
