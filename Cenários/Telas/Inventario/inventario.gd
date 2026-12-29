class_name TelaInventario
extends Control
## Tela de Inventário: mostra os itens que o personagem carrega
## Cada linha é uma LinhaItem (linha_item.gd); os itens vêm de handler_inventario.gd
## Só aparecem os itens que o personagem tem em mãos

##Referência para Interface do Usuário
@export var user_interface : Interface
## Referência para Visão/Views na navegação
@export var view: Interface.Views

## Lista onde as linhas entram
@onready var lista : VBoxContainer = $Centro/Layout/Itens

## Cria as linhas, ouve o inventário e Faz pedido da Navegação
func _ready() -> void:
	visible = false
	
	HandlerInventario.ref.inventario_alterado.connect(atualizar.unbind(1))
	HandlerEstudo.ref.estudo_alterado.connect(atualizar.unbind(1))
	user_interface.Pedido_Navegador.connect(_on_Pedido_Navegador)
	atualizar()

## Refaz a lista com o que o personagem carrega
func atualizar() -> void:
	for filho in lista.get_children():
		lista.remove_child(filho)
		filho.queue_free()
	
	for item in HandlerInventario.ITENS:
		if HandlerInventario.ref.quantidade(item) > 0:
			var linha : LinhaItem = LinhaItem.new()
			linha.montar(item)
			lista.add_child(linha)
	
	if lista.get_child_count() == 0:
		var vazio : Label = Label.new()
		vazio.text = "Você não carrega nada por enquanto."
		vazio.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lista.add_child(vazio)

## Funcão que Ativa a visão dessa Cena na Navegação
func _on_Pedido_Navegador(requested_view : Interface.Views) -> void:
	visible = requested_view == view
