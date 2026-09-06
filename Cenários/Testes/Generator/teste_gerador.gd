class_name TesteGerador
extends Control
## Teste de um gerador para Energia Interna 

## Se refere a quantidade de Energia Interna
@export var label : Label
## Se refere ao botão que inicia a geração
@export var button : Button
## Se refere ao Timer de 1 segundo da geração
@export var timer : Timer


##Referência para Interface do Usuário
@export var user_interface : TesteInterface
## Referência para Visão/Views na navegação
@export var view: TesteInterface.Views


## Quantidade atual de Energia Interna
var interna : int = 0

## Atualiza a Label ao iniciar e Faz pedido da Navegação
func _ready() -> void:
	update_label_text()
	
	## EX: NUNCA o primeiro visível
	visible = false
	
	user_interface.Pedido_Navegador.connect(_on_Pedido_Navegador)

## Cultiva Energia Interna
func cultivar_interna() -> void:
	interna += 1
	update_label_text()

## Atualiza o valor mostrado de Energia Interna
func update_label_text() -> void:
	label.text = "Energia Interna : %s" %interna

## Inicia o time e desabilita o botão
func iniciar_gerador_interna() -> void:
	timer.start()
	button.disabled = true

## Gatilho de quando o botão é pressionado
func _on_button_pressed() -> void:
	iniciar_gerador_interna()

## Gatilho de quando o Timer conta 1 segundo
func _on_timer_timeout() -> void:
	cultivar_interna()

## Aguarda pedido para ativar visão dessa Cena na Navegação
func _on_Pedido_Navegador(requested_view : TesteInterface.Views) -> void:
	if requested_view == view:
		visible = true
		return
	
	visible = false
