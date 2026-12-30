class_name TelaCorpo
extends Control
## Tela de Corpo e Saúde: mostra a durabilidade de cada parte do corpo
##
## As linhas são criadas sozinhas a partir de "NOMES_PARTES" (handler_corpo.gd),
## então uma parte nova aparece aqui sem editar a cena
## As regras de dano e cura ficam no HandlerCorpo e no HandlerCura
##
## Cada linha tem um botão para aplicar um emplasto naquela parte, e abaixo
## das linhas fica o botão do chá

##Referência para Interface do Usuário
@export var user_interface : Interface
## Referência para Visão/Views na navegação
@export var view: Interface.Views

## Lista onde as linhas entram
@onready var lista : VBoxContainer = $Centro/Layout/Partes
## Texto com os efeitos dos ferimentos
@onready var efeitos : RichTextLabel = $Centro/Layout/Efeitos

## Barra, trecho bloqueado e número de cada parte, guardados pelo nome da parte
var _barras : Dictionary = {}
var _bloqueios : Dictionary = {}
var _valores : Dictionary = {}
## Botão de emplasto de cada parte, e o botão do chá
var _emplastos : Dictionary = {}
var _botao_cha : Button
## Preenchimento vermelho usado nas partes feridas
var _barra_ferida : StyleBoxFlat

## Cria as linhas, ouve o corpo e Faz pedido da Navegação
func _ready() -> void:
	visible = false
	
	_barra_ferida = StyleBoxFlat.new()
	_barra_ferida.bg_color = Color(Ganhos.COR_PENALIDADE)
	
	for parte in HandlerCorpo.NOMES_PARTES:
		_criar_linha(parte)
	
	_botao_cha = _criar_botao(260)
	_botao_cha.icon = HandlerInventario.ITENS["cha"]["icone"]
	_botao_cha.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_botao_cha.pressed.connect(HandlerCura.ref.beber)
	lista.add_child(_botao_cha)
	
	HandlerCorpo.ref.saude_alterada.connect(atualizar.unbind(2))
	HandlerInventario.ref.inventario_alterado.connect(atualizar.unbind(1))
	HandlerCura.ref.cura_alterada.connect(atualizar)
	user_interface.Pedido_Navegador.connect(_on_Pedido_Navegador)
	atualizar()

## Uma linha: nome da parte, barra e "vida / limite"
## A barra inteira vale o potencial: o limite atual fica à esquerda, e o resto,
## escuro, é o trecho que ainda precisa ser conquistado
func _criar_linha(parte : String) -> void:
	var linha : HBoxContainer = HBoxContainer.new()
	linha.add_theme_constant_override("separation", 12)
	
	var nome : Label = Label.new()
	nome.text = HandlerCorpo.NOMES_PARTES[parte]
	nome.custom_minimum_size = Vector2(150, 0)
	linha.add_child(nome)
	
	var faixa : HBoxContainer = HBoxContainer.new()
	faixa.custom_minimum_size = Vector2(220, 10)
	faixa.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	faixa.add_theme_constant_override("separation", 0)
	linha.add_child(faixa)
	
	var barra : ProgressBar = ProgressBar.new()
	barra.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	## A ProgressBar não estica na vertical sozinha: sem isto vira uma linha fina
	barra.size_flags_vertical = Control.SIZE_FILL
	barra.custom_minimum_size = Vector2(0, 10)
	barra.show_percentage = false
	faixa.add_child(barra)
	
	var bloqueio : ColorRect = ColorRect.new()
	bloqueio.color = Color(0.17, 0.17, 0.17)
	bloqueio.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	faixa.add_child(bloqueio)
	
	var valor : Label = Label.new()
	valor.custom_minimum_size = Vector2(90, 0)
	valor.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	linha.add_child(valor)
	
	var emplasto : Button = _criar_botao(130)
	emplasto.icon = HandlerInventario.ITENS["emplasto"]["icone"]
	emplasto.pressed.connect(HandlerCura.ref.aplicar.bind(parte))
	linha.add_child(emplasto)
	_emplastos[parte] = emplasto
	
	lista.add_child(linha)
	_barras[parte] = barra
	_bloqueios[parte] = bloqueio
	_valores[parte] = valor

## Botão pequeno com a dica no padrão do jogo
func _criar_botao(largura : int) -> Button:
	var botao : Button = BotaoComDica.new()
	botao.custom_minimum_size = Vector2(largura, 30)
	botao.focus_mode = Control.FOCUS_NONE
	botao.add_theme_font_size_override("font_size", 13)
	botao.add_theme_constant_override("icon_max_width", 16)
	return botao

## Textos e travas dos botões de cura
func _atualizar_botoes() -> void:
	var quantos : int = HandlerInventario.ref.quantidade("emplasto")
	for parte in _emplastos:
		var botao : Button = _emplastos[parte]
		botao.text = "Agindo..." if HandlerCura.ref.aplicando(parte) else "Emplasto (%s)" % quantos
		botao.disabled = not HandlerCura.ref.pode_aplicar(parte)
		botao.tooltip_text = HandlerInventario.ref.dica("emplasto")
	
	if HandlerCura.ref.tomando_cha():
		_botao_cha.text = "O chá está agindo..."
	else:
		_botao_cha.text = "Beber chá (%s)" % HandlerInventario.ref.quantidade("cha")
	_botao_cha.disabled = not HandlerCura.ref.pode_beber()
	_botao_cha.tooltip_text = HandlerInventario.ref.dica("cha")

## Atualiza barras, números e o resumo dos efeitos
## Partes feridas ficam em vermelho
func atualizar() -> void:
	_atualizar_botoes()
	
	for parte in _barras:
		var vida : int = HandlerCorpo.ref.vida(parte)
		var limite : int = HandlerCorpo.ref.limite(parte)
		var barra : ProgressBar = _barras[parte]
		var bloqueio : ColorRect = _bloqueios[parte]
		var valor : Label = _valores[parte]
		
		## A largura de cada trecho segue a proporção limite / potencial
		var resto : int = HandlerCorpo.ref.potencial() - limite
		barra.max_value = limite
		barra.value = vida
		barra.size_flags_stretch_ratio = maxi(1, limite)
		bloqueio.visible = resto > 0
		bloqueio.size_flags_stretch_ratio = maxi(1, resto)
		valor.text = "%s / %s" % [vida, limite]
		
		if HandlerCorpo.ref.ferida(parte):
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
	
	texto += "\n\nPotencial de nascença (Energia Inata): %s. O trecho escuro ainda não foi alcançado." % HandlerCorpo.ref.potencial()
	efeitos.text = "[center]%s[/center]" % texto

## Funcão que Ativa a visão dessa Cena na Navegação
func _on_Pedido_Navegador(requested_view : Interface.Views) -> void:
	visible = requested_view == view
