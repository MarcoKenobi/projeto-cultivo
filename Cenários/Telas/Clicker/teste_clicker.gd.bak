class_name TesteClicker
extends Control
## O primeiro teste de clicker


##Referência para Interface do Usuário
@export var user_interface : TesteInterface
## Referência para Visão/Views na navegação
@export var view: TesteInterface.Views



## Atualiza a Label se ao inicia e Faz pedido da Navegação
func _ready() -> void:
	
	## EX: NENHUM visível primeiro - é só trocar pra true
	visible = false
	
	user_interface.Pedido_Navegador.connect(_on_Pedido_Navegador)


## Cultivar 1 Energia Interna e
func cultivar_interna() -> void:
	HandlerInterna.ref.cultivar_interna(1)
	

## Ativa quando o Botão é pressionado
func _on_button_pressed() -> void:
	cultivar_interna()

## Funcão que Ativa a visão dessa Cena na Navegação
func _on_Pedido_Navegador(requested_view : TesteInterface.Views) -> void:
	if requested_view == view:
		visible = true
		return
	
	visible = false
