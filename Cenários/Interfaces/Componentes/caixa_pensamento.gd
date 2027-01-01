class_name CaixaPensamento
extends Control
## Caixa central para um momento que o jogador não deve perder: um pensamento do
## personagem e uma explicação curta. O jogo continua por trás
## Uso: CaixaPensamento.mostrar(no_da_interface, "pensamento", "explicação")

## Segundos até o botão valer, para um clique apressado não fechar sem querer
const ESPERA : float = 1.0
const LARGURA : float = 420.0

## Cria a caixa por cima de tudo
static func mostrar(pai : Node, pensamento : String, explicacao : String) -> CaixaPensamento:
	var caixa : CaixaPensamento = CaixaPensamento.new()
	pai.add_child(caixa)
	caixa._montar(pensamento, explicacao)
	return caixa

func _montar(pensamento : String, explicacao : String) -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	
	var sombra : ColorRect = ColorRect.new()
	sombra.color = Color(0, 0, 0, 0.6)
	add_child(sombra)
	sombra.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	
	var centro : CenterContainer = CenterContainer.new()
	add_child(centro)
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	
	var painel : PanelContainer = PanelContainer.new()
	centro.add_child(painel)
	var margem : MarginContainer = MarginContainer.new()
	for lado in ["left", "right", "top", "bottom"]:
		margem.add_theme_constant_override("margin_" + lado, 22)
	painel.add_child(margem)
	var lista : VBoxContainer = VBoxContainer.new()
	lista.add_theme_constant_override("separation", 14)
	margem.add_child(lista)
	
	lista.add_child(_texto(pensamento, 19, Color(Ganhos.COR_AVISO)))
	lista.add_child(_texto(explicacao, 15, Color(0.8, 0.8, 0.8)))
	
	var botao : Button = Button.new()
	botao.text = "Entendi"
	botao.focus_mode = Control.FOCUS_NONE
	botao.disabled = true
	botao.custom_minimum_size = Vector2(140, 34)
	botao.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	botao.pressed.connect(queue_free)
	lista.add_child(botao)
	get_tree().create_timer(ESPERA).timeout.connect(botao.set.bind("disabled", false))

func _texto(texto : String, tamanho : int, cor : Color) -> Label:
	var rotulo : Label = Label.new()
	rotulo.text = texto
	rotulo.custom_minimum_size = Vector2(LARGURA, 0)
	rotulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rotulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rotulo.add_theme_font_size_override("font_size", tamanho)
	rotulo.add_theme_color_override("font_color", cor)
	return rotulo
