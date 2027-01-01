class_name TelaLog
extends Control
## Tela do Diário, dividida em abas
## - "Histórico" (abre por padrão): os acontecimentos, do mais novo ao mais antigo
##   Quem escreve as frases é o HandlerLog (Scripts/handlers/handler_log.gd)
## - "Itens": tudo o que já passou pelas mãos do personagem, e o que ele sabe
## - "Bestiário": as criaturas encontradas
## As abas Itens e Bestiário usam o mesmo catálogo (catalogo_diario.gd)
##
## ABA NOVA (ex: Locais): acrescente em ABAS, crie o catálogo em _criar_abas()
## e escreva uma função que monte as entradas, como _entradas_itens()
## CRIATURA NOVA: registre em data.bestiario e monte a ficha em _entradas_bestiario()

##Referência para Interface do Usuário
@export var user_interface : Interface
## Referência para Visão/Views na navegação
@export var view: Interface.Views

const ABAS : Array[Dictionary] = [
	{"nome": "Histórico", "icone": preload("res://assets/Icons/scroll-text.svg")},
	{"nome": "Itens", "icone": preload("res://assets/Icons/backpack.svg")},
	{"nome": "Bestiário", "icone": preload("res://assets/Icons/bug.svg")},
]
const COR_APAGADA : Color = Color(0.62, 0.62, 0.62)

## Texto com os eventos (fica dentro de uma área com rolagem)
@onready var texto : RichTextLabel = $Margem/Layout/Rolagem/Texto
@onready var layout : VBoxContainer = $Margem/Layout

## Botões das abas e a página de cada uma, na mesma ordem
var _botoes : Array[Button] = []
var _paginas : Array[Control] = []
var _itens : CatalogoDiario
var _bestiario : CatalogoDiario

## Monta as abas, ouve os acontecimentos e Faz pedido da Navegação
func _ready() -> void:
	visible = false
	_criar_abas()
	
	HandlerLog.ref.evento_registrado.connect(atualizar)
	HandlerInventario.ref.inventario_alterado.connect(_atualizar_catalogos.unbind(1))
	HandlerEstudo.ref.estudo_alterado.connect(_atualizar_catalogos.unbind(1))
	HandlerBuggos.ref.ataque.connect(_atualizar_catalogos.unbind(4))
	HandlerCura.ref.efeito_sentido.connect(_atualizar_catalogos.unbind(3))
	user_interface.Pedido_Navegador.connect(_on_Pedido_Navegador)
	atualizar()
	_abrir_aba(0)

## Barra de abas logo abaixo do título, e uma página para cada uma
func _criar_abas() -> void:
	var barra : HBoxContainer = HBoxContainer.new()
	barra.alignment = BoxContainer.ALIGNMENT_CENTER
	barra.add_theme_constant_override("separation", 6)
	layout.add_child(barra)
	## Ordem: título, abas, separador, página
	layout.move_child(barra, 1)
	
	var grupo : ButtonGroup = ButtonGroup.new()
	for i in ABAS.size():
		var botao : Button = Button.new()
		botao.text = ABAS[i]["nome"]
		botao.icon = ABAS[i]["icone"]
		botao.toggle_mode = true
		botao.button_group = grupo
		botao.focus_mode = Control.FOCUS_NONE
		botao.custom_minimum_size = Vector2(160, 34)
		botao.add_theme_font_size_override("font_size", 14)
		botao.add_theme_constant_override("icon_max_width", 18)
		botao.add_theme_color_override("font_color", COR_APAGADA)
		botao.add_theme_color_override("icon_normal_color", COR_APAGADA)
		botao.add_theme_color_override("font_pressed_color", Color.WHITE)
		botao.add_theme_color_override("font_hover_pressed_color", Color.WHITE)
		botao.pressed.connect(_abrir_aba.bind(i))
		barra.add_child(botao)
		_botoes.append(botao)
	
	_itens = CatalogoDiario.new()
	_bestiario = CatalogoDiario.new()
	layout.add_child(_itens)
	layout.add_child(_bestiario)
	_paginas = [$Margem/Layout/Rolagem, _itens, _bestiario]

func _abrir_aba(indice : int) -> void:
	_botoes[indice].button_pressed = true
	for i in _paginas.size():
		_paginas[i].visible = i == indice

## Reescreve a lista de eventos
func atualizar() -> void:
	if HandlerLog.ref.eventos().is_empty():
		texto.text = "[center]Nada aconteceu ainda.[/center]"
		return
	
	texto.text = "\n\n".join(PackedStringArray(HandlerLog.ref.eventos()))

## Só refaz os catálogos com o Diário em tela
func _atualizar_catalogos() -> void:
	if not visible:
		return
	
	var itens : Array = _entradas_itens()
	var criaturas : Array = _entradas_bestiario()
	_itens.atualizar(itens, "Nada anotado ainda.\nO que passar pelas suas mãos aparece aqui.")
	_bestiario.atualizar(criaturas, "Nenhuma criatura encontrada ainda.")
	_botoes[1].text = "Itens" if itens.is_empty() else "Itens (%s)" % itens.size()
	_botoes[2].text = "Bestiário" if criaturas.is_empty() else "Bestiário (%s)" % criaturas.size()

## Uma entrada para cada item que o personagem já conheceu
func _entradas_itens() -> Array:
	var entradas : Array = []
	for item in HandlerInventario.ITENS:
		if not (HandlerInventario.ref.visto(item) or HandlerInventario.ref.quantidade(item) > 0
				or HandlerEstudo.ref.nivel(item) > 0):
			continue
		
		var situacao : String = "Não analisado"
		var cor_situacao : Color = COR_APAGADA
		if HandlerCura.ref.incerto(item):
			situacao = "Efeitos incertos"
		elif not HandlerInventario.ref.estudavel(item):
			situacao = "Conhecido"
		elif HandlerEstudo.ref.completo(item):
			situacao = "Analisado"
			cor_situacao = Color(Ganhos.COR_BONUS)
		elif HandlerEstudo.ref.nivel(item) > 0:
			situacao = "Em análise: %s / %s" % [HandlerEstudo.ref.nivel(item), HandlerEstudo.NIVEL_MAXIMO]
		
		entradas.append({
			"chave": item,
			"nome": HandlerInventario.ref.nome(item),
			"icone": HandlerInventario.ITENS[item]["icone"],
			"cor": HandlerInventario.ref.cor(item),
			"situacao": situacao,
			"cor_situacao": cor_situacao,
			"texto": _ficha_item(item),
		})
	
	return entradas

## Descrição (a mesma do tooltip), quantidade e os efeitos já sentidos
func _ficha_item(item : String) -> String:
	var linhas : PackedStringArray = PackedStringArray()
	for linha in HandlerInventario.ref.dica(item).replace(Dica.MARCA_ROTULO, "\n").split("\n"):
		## A frase entre aspas fica em itálico
		linhas.append("[i]%s[/i]" % linha if linha.begins_with("\"") else linha)
	
	linhas.append("")
	linhas.append("No inventário: %s / %s" % [HandlerInventario.ref.quantidade(item), HandlerInventario.ref.maximo(item)])
	
	if HandlerCura.ref.incerto(item):
		var vistos : Array = HandlerCura.ref.efeitos_vistos(item)
		var total : int = HandlerCura.EFEITOS[item].size()
		linhas.append("")
		linhas.append("Efeitos observados: %s de %s" % [vistos.size(), total])
		## Na ordem da tabela, não na ordem em que foram sentidos
		for efeito in HandlerCura.EFEITOS[item]:
			if efeito["chave"] in vistos:
				linhas.append("•  " + HandlerCura.NOMES_EFEITOS[efeito["chave"]])
		if vistos.size() < total:
			linhas.append("•  ???")
		## A marca oculta aparece depois de sentida na pele
		if HandlerInventario.ref.toxico(item) and "toxina" in vistos:
			linhas.append("")
			linhas.append(Ganhos.penalidade("Marca: %s" % HandlerInventario.TAG_TOXICO))
	
	return "\n".join(linhas)

## Uma entrada para cada criatura conhecida
func _entradas_bestiario() -> Array:
	var ficha : Dictionary = Jogo.ref.data.bestiario.get("buggo", {})
	if ficha.is_empty():
		return []
	
	var estudado : bool = HandlerEstudo.ref.completo("carcaca_buggo")
	var encontros : int = ficha["encontros"]
	var vitorias : int = ficha["vitorias"]
	
	var linhas : PackedStringArray = PackedStringArray()
	linhas.append("Insetos parecidos com besouros, do tamanho de tatus, resistentes e territoriais.")
	linhas.append("[i]\"O povo os chama de Buggos. Os mais sábios, de Besouros-Couraça.\"[/i]")
	linhas.append("")
	linhas.append("Encontros: %s" % encontros)
	linhas.append("Vitórias: %s  •  Fugas: %s" % [vitorias, encontros - vitorias])
	linhas.append("Onde: nos campos de ervas")
	
	if vitorias > 0:
		linhas.append("Deixa: %s" % HandlerInventario.ref.nome("carcaca_buggo"))
	
	linhas.append("")
	if estudado:
		linhas.append(Ganhos.penalidade("Dano ao vencer: %s a %s  •  ao fugir: %s a %s" % [
			HandlerBuggos.DANO_VITORIA.x, HandlerBuggos.DANO_VITORIA.y,
			HandlerBuggos.DANO_FUGA.x, HandlerBuggos.DANO_FUGA.y]))
		linhas.append(Ganhos.bonus("Você conhece os rastros: agora é possível caçá-lo."))
	else:
		linhas.append("Analise a carcaça por completo para saber mais: %s / %s" % [
			HandlerEstudo.ref.nivel("carcaca_buggo"), HandlerEstudo.NIVEL_MAXIMO])
	
	return [{
		"chave": "buggo",
		"nome": "Buggo",
		"icone": HandlerInventario.ITENS["carcaca_buggo"]["icone"],
		"cor": Color.WHITE,
		"situacao": "Estudado" if estudado else "Pouco conhecido",
		"cor_situacao": Color(Ganhos.COR_BONUS) if estudado else COR_APAGADA,
		"texto": "\n".join(linhas),
	}]

## Funcão que Ativa a visão dessa Cena na Navegação
## O Diário sempre abre no Histórico
func _on_Pedido_Navegador(requested_view : Interface.Views) -> void:
	var abrir : bool = requested_view == view
	if abrir and not visible:
		_abrir_aba(0)
	
	visible = abrir
	_atualizar_catalogos()
