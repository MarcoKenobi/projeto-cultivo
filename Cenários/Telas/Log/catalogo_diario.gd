class_name CatalogoDiario
extends HBoxContainer
## Catálogo do Diário: lista à esquerda, ficha do escolhido à direita
## Usado pelas abas Itens e Bestiário; serve para Locais e outras no futuro
##
## Quem usa só entrega as entradas em atualizar(). Cada uma é um Dictionary:
## "chave", "nome", "icone" (Texture2D), "cor" (Color), "situacao",
## "cor_situacao" (Color) e "texto" (aceita BBCode)

const LARGURA_LISTA : int = 230

## Chave da entrada aberta na ficha
var _escolhida : String = ""
var _entradas : Array = []

var _rolagem_lista : ScrollContainer
var _lista : VBoxContainer
var _ficha : PanelContainer
var _icone : TextureRect
var _nome : Label
var _situacao : Label
var _texto : RichTextLabel
var _vazio : Label

func _ready() -> void:
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 12)
	
	_rolagem_lista = ScrollContainer.new()
	_rolagem_lista.custom_minimum_size = Vector2(LARGURA_LISTA, 0)
	_rolagem_lista.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_rolagem_lista)
	
	_lista = VBoxContainer.new()
	_lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lista.add_theme_constant_override("separation", 4)
	_rolagem_lista.add_child(_lista)
	
	_ficha = PanelContainer.new()
	_ficha.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(_ficha)
	
	var rolagem : ScrollContainer = ScrollContainer.new()
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_ficha.add_child(rolagem)
	
	var margem : MarginContainer = MarginContainer.new()
	margem.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for lado in ["margin_left", "margin_top", "margin_right", "margin_bottom"]:
		margem.add_theme_constant_override(lado, 14)
	rolagem.add_child(margem)
	
	var conteudo : VBoxContainer = VBoxContainer.new()
	conteudo.add_theme_constant_override("separation", 8)
	margem.add_child(conteudo)
	
	_icone = TextureRect.new()
	_icone.custom_minimum_size = Vector2(48, 48)
	_icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icone.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	conteudo.add_child(_icone)
	
	_nome = _criar_rotulo(conteudo, 20)
	_situacao = _criar_rotulo(conteudo, 13)
	conteudo.add_child(HSeparator.new())
	
	_texto = RichTextLabel.new()
	_texto.bbcode_enabled = true
	_texto.fit_content = true
	_texto.scroll_active = false
	_texto.add_theme_font_size_override("normal_font_size", 14)
	_texto.add_theme_font_size_override("italics_font_size", 14)
	conteudo.add_child(_texto)
	
	_vazio = Label.new()
	_vazio.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_vazio.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_vazio.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_vazio)

func _criar_rotulo(pai : Control, tamanho : int) -> Label:
	var rotulo : Label = Label.new()
	rotulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rotulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rotulo.add_theme_font_size_override("font_size", tamanho)
	pai.add_child(rotulo)
	return rotulo

## Refaz a lista e a ficha, mantendo a entrada que estava aberta
func atualizar(entradas : Array, aviso_vazio : String) -> void:
	_entradas = entradas
	_vazio.text = aviso_vazio
	_vazio.visible = entradas.is_empty()
	_rolagem_lista.visible = not entradas.is_empty()
	_ficha.visible = not entradas.is_empty()
	
	for botao in _lista.get_children():
		_lista.remove_child(botao)
		botao.queue_free()
	
	if entradas.is_empty():
		return
	
	var chaves : Array = []
	for entrada in entradas:
		chaves.append(entrada["chave"])
	if not _escolhida in chaves:
		_escolhida = chaves[0]
	
	var grupo : ButtonGroup = ButtonGroup.new()
	for entrada in entradas:
		var botao : Button = Button.new()
		botao.text = entrada["nome"]
		botao.icon = entrada["icone"]
		botao.toggle_mode = true
		botao.button_group = grupo
		botao.button_pressed = entrada["chave"] == _escolhida
		botao.alignment = HORIZONTAL_ALIGNMENT_LEFT
		botao.clip_text = true
		botao.focus_mode = Control.FOCUS_NONE
		botao.custom_minimum_size = Vector2(0, 34)
		botao.add_theme_font_size_override("font_size", 13)
		botao.add_theme_constant_override("icon_max_width", 18)
		for estado in ["icon_normal_color", "icon_hover_color", "icon_pressed_color", "icon_hover_pressed_color"]:
			botao.add_theme_color_override(estado, entrada["cor"])
		botao.pressed.connect(_abrir.bind(entrada["chave"]))
		_lista.add_child(botao)
	
	_abrir(_escolhida)

## Mostra a ficha de uma entrada
func _abrir(chave : String) -> void:
	_escolhida = chave
	for entrada in _entradas:
		if entrada["chave"] != chave:
			continue
		_icone.texture = entrada["icone"]
		_icone.self_modulate = entrada["cor"]
		_icone.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_nome.text = entrada["nome"]
		_situacao.text = entrada["situacao"]
		_situacao.add_theme_color_override("font_color", entrada["cor_situacao"])
		_texto.text = entrada["texto"]
