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

## Largura de cada lado da barra, e largura da barra por ponto de limite
const LARGURA_LADO : int = 200
const PIXELS_POR_PONTO : float = 2.4

## Lista onde as linhas entram
@onready var lista : VBoxContainer = $Centro/Layout/Partes
## Texto com os efeitos dos ferimentos
@onready var efeitos : RichTextLabel = $Centro/Layout/Efeitos

## Barra e número de cada parte, guardados pelo nome da parte
var _barras : Dictionary = {}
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
## Os dois lados da barra têm a mesma largura, então ela fica no centro da tela
## e cresce para os dois lados quando o limite aumentar
func _criar_linha(parte : String) -> void:
	var linha : HBoxContainer = HBoxContainer.new()
	linha.add_theme_constant_override("separation", 12)
	linha.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	## Altura fixa: a linha não muda quando o botão aparece ou some
	linha.custom_minimum_size = Vector2(0, 30)
	
	var nome : Label = Label.new()
	nome.text = HandlerCorpo.NOMES_PARTES[parte]
	nome.custom_minimum_size = Vector2(LARGURA_LADO, 0)
	nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	linha.add_child(nome)
	
	var barra : ProgressBar = ProgressBar.new()
	barra.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	barra.show_percentage = false
	linha.add_child(barra)
	
	var lado : HBoxContainer = HBoxContainer.new()
	lado.custom_minimum_size = Vector2(LARGURA_LADO, 0)
	lado.add_theme_constant_override("separation", 10)
	linha.add_child(lado)
	
	var valor : Label = Label.new()
	valor.custom_minimum_size = Vector2(60, 0)
	lado.add_child(valor)
	
	var emplasto : Button = _criar_botao(130)
	emplasto.icon = HandlerInventario.ITENS["emplasto"]["icone"]
	emplasto.pressed.connect(HandlerCura.ref.aplicar.bind(parte))
	lado.add_child(emplasto)
	_emplastos[parte] = emplasto
	
	lista.add_child(linha)
	_barras[parte] = barra
	_valores[parte] = valor

## Botão pequeno com a dica no padrão do jogo
func _criar_botao(largura : int) -> Button:
	var botao : Button = BotaoComDica.new()
	botao.custom_minimum_size = Vector2(largura, 30)
	botao.focus_mode = Control.FOCUS_NONE
	botao.add_theme_font_size_override("font_size", 13)
	botao.add_theme_constant_override("icon_max_width", 16)
	return botao

## Textos, travas e quem aparece
## Os botões só aparecem com o item em mãos (ou agindo) e com ferimento
func _atualizar_botoes() -> void:
	var quantos : int = HandlerInventario.ref.quantidade("emplasto")
	var ha_ferida : bool = false
	for parte in _emplastos:
		var botao : Button = _emplastos[parte]
		var ferida : bool = HandlerCorpo.ref.ferida(parte)
		ha_ferida = ha_ferida or ferida
		botao.visible = HandlerCura.ref.aplicando(parte) or (ferida and quantos > 0)
		botao.text = "Agindo..." if HandlerCura.ref.aplicando(parte) else "Emplasto (%s)" % quantos
		botao.disabled = not HandlerCura.ref.pode_aplicar(parte)
		botao.tooltip_text = HandlerInventario.ref.dica("emplasto")
	
	_botao_cha.visible = HandlerCura.ref.tomando_cha() or (ha_ferida and HandlerInventario.ref.quantidade("cha") > 0)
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
		var valor : Label = _valores[parte]
		
		## A largura da barra acompanha o limite da parte
		barra.custom_minimum_size = Vector2(limite * PIXELS_POR_PONTO, 10)
		barra.max_value = limite
		barra.value = vida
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
	
	efeitos.text = "[center]%s[/center]" % texto

## Funcão que Ativa a visão dessa Cena na Navegação
func _on_Pedido_Navegador(requested_view : Interface.Views) -> void:
	visible = requested_view == view
