class_name TelaCorpo
extends Control
## Tela de Corpo e Saúde: mostra a durabilidade de cada parte do corpo
##
## As linhas são criadas sozinhas a partir de "NOMES_PARTES" (handler_corpo.gd),
## então uma parte nova aparece aqui sem editar a cena
## As regras de dano e cura ficam no HandlerCorpo

##Referência para Interface do Usuário
@export var user_interface : Interface
## Referência para Visão/Views na navegação
@export var view: Interface.Views

## Lista onde as linhas entram
@onready var lista : VBoxContainer = $Centro/Layout/Partes
## Texto com os efeitos dos ferimentos
@onready var efeitos : RichTextLabel = $Centro/Layout/Efeitos

## Barra e número de cada parte, guardados pelo nome da parte
var _barras : Dictionary = {}
var _valores : Dictionary = {}
## Preenchimento vermelho usado nas partes feridas
var _barra_ferida : StyleBoxFlat

## Cria as linhas, ouve o corpo e Faz pedido da Navegação
func _ready() -> void:
	visible = false
	
	_barra_ferida = StyleBoxFlat.new()
	_barra_ferida.bg_color = Color(Ganhos.COR_PENALIDADE)
	
	for parte in HandlerCorpo.NOMES_PARTES:
		_criar_linha(parte)
	
	HandlerCorpo.ref.saude_alterada.connect(atualizar.unbind(2))
	user_interface.Pedido_Navegador.connect(_on_Pedido_Navegador)
	atualizar()

## Uma linha: nome da parte, barra e "vida / máximo"
func _criar_linha(parte : String) -> void:
	var linha : HBoxContainer = HBoxContainer.new()
	linha.add_theme_constant_override("separation", 12)
	
	var nome : Label = Label.new()
	nome.text = HandlerCorpo.NOMES_PARTES[parte]
	nome.custom_minimum_size = Vector2(150, 0)
	linha.add_child(nome)
	
	var barra : ProgressBar = ProgressBar.new()
	barra.custom_minimum_size = Vector2(220, 10)
	barra.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	barra.max_value = HandlerCorpo.VIDA_MAXIMA
	barra.show_percentage = false
	linha.add_child(barra)
	
	var valor : Label = Label.new()
	valor.custom_minimum_size = Vector2(90, 0)
	valor.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	linha.add_child(valor)
	
	lista.add_child(linha)
	_barras[parte] = barra
	_valores[parte] = valor

## Atualiza barras, números e o resumo dos efeitos
## Partes feridas ficam em vermelho
func atualizar() -> void:
	for parte in _barras:
		var vida : int = HandlerCorpo.ref.vida(parte)
		var barra : ProgressBar = _barras[parte]
		var valor : Label = _valores[parte]
		barra.value = vida
		valor.text = "%s / %s" % [vida, HandlerCorpo.VIDA_MAXIMA]
		
		if vida < HandlerCorpo.VIDA_MAXIMA:
			barra.add_theme_stylebox_override("fill", _barra_ferida)
			valor.add_theme_color_override("font_color", Color(Ganhos.COR_PENALIDADE))
		else:
			barra.remove_theme_stylebox_override("fill")
			valor.remove_theme_color_override("font_color")
	
	var texto : String = "Nenhuma desvantagem ativa."
	if Ganhos.perda_bracos() > 0.0:
		texto = Ganhos.penalidade("Braços feridos: -%s%% de Energia Interna no Treino" % Ganhos.numero(Ganhos.perda_bracos()))
		for parte in HandlerCorpo.ref.bracos_inutilizados():
			texto += "\n" + Ganhos.penalidade("%s inutilizado" % HandlerCorpo.NOMES_PARTES[parte])
	
	efeitos.text = "[center]%s[/center]" % texto

## Funcão que Ativa a visão dessa Cena na Navegação
func _on_Pedido_Navegador(requested_view : Interface.Views) -> void:
	visible = requested_view == view
