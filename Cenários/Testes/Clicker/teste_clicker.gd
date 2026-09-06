class_name TesteClicker
extends Control
## O primeiro teste de clicker


## Contador que exibe o valor de energia interna
@export var label : Label 


##Referência para Interface do Usuário
@export var user_interface : TesteInterface
## Referência para Visão/Views na navegação
@export var view: TesteInterface.Views


## Energia interna no início
var interna : int = 0

## Atualiza a Label se ao inicia e Faz pedido da Navegação
func _ready() -> void:
	update_label_text()
	
	## EX: SEMPRE o primeiro visível
	visible = true
	
	user_interface.Pedido_Navegador.connect(_on_Pedido_Navegador)

## Cultivar 1 Energia Interna e
func cultivar_interna() -> void:
	interna += 1
	update_label_text()

## Atualiza o texto para refletir o valor de Energia Interna
func update_label_text() -> void:
	label.text = "Energia Interna : %s" %interna

## Ativa quando o Botão é pressionado
func _on_button_pressed() -> void:
	cultivar_interna()

## Funcão que Ativa a visão dessa Cena na Navegação
func _on_Pedido_Navegador(requested_view : TesteInterface.Views) -> void:
	if requested_view == view:
		visible = true
		return
	
	visible = false
