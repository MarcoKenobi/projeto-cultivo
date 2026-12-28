class_name TesteUpgrades
extends Control
## Teste de uma View que mostra os Upgrades

##Referência para Interface do Usuário
@export var user_interface : TesteInterface
## Referência para Visão/Views na navegação
@export var view: TesteInterface.Views

## Atualiza a visibilidade ao inicia e Faz pedido da Navegação
func _ready() -> void:
	
	## EX: NENHUM visível primeiro - é só trocar pra true
	visible = false
	
	user_interface.Pedido_Navegador.connect(_on_Pedido_Navegador)

## Funcão que Ativa a visão dessa Cena na Navegação
func _on_Pedido_Navegador(requested_view : TesteInterface.Views) -> void:
	if requested_view == view:
		visible = true
		return
	
	visible = false
