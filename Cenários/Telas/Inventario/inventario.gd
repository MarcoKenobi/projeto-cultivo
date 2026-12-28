class_name TelaInventario
extends Control
## Tela de Inventário: mostra os itens que o personagem carrega
## As linhas são criadas sozinhas a partir de "ITENS" (handler_inventario.gd)

##Referência para Interface do Usuário
@export var user_interface : Interface
## Referência para Visão/Views na navegação
@export var view: Interface.Views

## Lista onde as linhas entram
@onready var lista : VBoxContainer = $Centro/Layout/Itens

## Texto de quantidade de cada item
var _valores : Dictionary = {}

## Cria as linhas, ouve o inventário e Faz pedido da Navegação
func _ready() -> void:
	visible = false
	
	for item in HandlerInventario.ITENS:
		_criar_linha(item)
	
	HandlerInventario.ref.inventario_alterado.connect(atualizar.unbind(1))
	user_interface.Pedido_Navegador.connect(_on_Pedido_Navegador)
	atualizar()

## Uma linha: ícone, nome e "quantidade / máximo"
func _criar_linha(item : String) -> void:
	var linha : HBoxContainer = HBoxContainer.new()
	linha.add_theme_constant_override("separation", 12)
	
	var icone : TextureRect = TextureRect.new()
	icone.texture = HandlerInventario.ITENS[item]["icone"]
	icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icone.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icone.custom_minimum_size = Vector2(24, 24)
	linha.add_child(icone)
	
	var nome : Label = Label.new()
	nome.text = HandlerInventario.ITENS[item]["nome"]
	nome.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	linha.add_child(nome)
	
	var valor : Label = Label.new()
	linha.add_child(valor)
	
	lista.add_child(linha)
	_valores[item] = valor

## Atualiza as quantidades
func atualizar() -> void:
	for item in _valores:
		var valor : Label = _valores[item]
		valor.text = "%s / %s" % [HandlerInventario.ref.quantidade(item), HandlerInventario.ref.maximo(item)]

## Funcão que Ativa a visão dessa Cena na Navegação
func _on_Pedido_Navegador(requested_view : Interface.Views) -> void:
	visible = requested_view == view
