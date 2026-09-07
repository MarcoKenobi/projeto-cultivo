class_name TesteClicker
extends Control
## O primeiro teste de clicker


## Contador que exibe o valor de energia interna
@export var label : Label 


##Referência para Interface do Usuário
@export var user_interface : TesteInterface
## Referência para Visão/Views na navegação
@export var view: TesteInterface.Views



## Atualiza a Label se ao inicia e Faz pedido da Navegação
func _ready() -> void:
	update_label_text()
	
	## EX: NENHUM visível primeiro - é só trocar pra true
	visible = false
	
	user_interface.Pedido_Navegador.connect(_on_Pedido_Navegador)

#TODO Gambiarra TEMPORÁRIA para atualizar o texto sempre
func _process(delta: float) -> void:
	update_label_text()

## Cultivar 1 Energia Interna e
func cultivar_interna() -> void:
	Jogo.ref.data.interna += 1
	

## Atualiza o texto para refletir o valor de Energia Interna
func update_label_text() -> void:
	label.text = "Energia Interna : %s" %Jogo.ref.data.interna

## Ativa quando o Botão é pressionado
func _on_button_pressed() -> void:
	cultivar_interna()

## Funcão que Ativa a visão dessa Cena na Navegação
func _on_Pedido_Navegador(requested_view : TesteInterface.Views) -> void:
	if requested_view == view:
		visible = true
		return
	
	visible = false
