class_name TelaUpgrades
extends Control
## Tela de Habilidades
##
## Cada habilidade é um nó dentro de "Margem/Layout/Rolagem/Lista" (upgrades.tscn),
## e cada nó é uma LinhaUpgrade, que cuida da própria compra (linha_upgrade.gd)
## A ordem dos nós é a ordem em tela
##
## PARA CRIAR UMA HABILIDADE:
## 1. Em res://Scripts/upgrades/, duplique um script e troque o "class_name" e os valores
## 2. Em data.gd, crie um campo com o mesmo nome do "data_key"
## 3. Em upgrades.tscn, selecione uma linha, aperte Ctrl+D e renomeie
## 4. No Inspetor, arraste o novo script para "Upgrade Script"
## 5. Use o efeito dele onde for preciso (ex: power() em clicker.gd)

##Referência para Interface do Usuário
@export var user_interface : Interface
## Referência para Visão/Views na navegação
@export var view: Interface.Views

## Atualiza a visibilidade ao inicia e Faz pedido da Navegação
func _ready() -> void:
	
	## EX: NENHUM visível primeiro - é só trocar pra true
	visible = false
	
	user_interface.Pedido_Navegador.connect(_on_Pedido_Navegador)

## Funcão que Ativa a visão dessa Cena na Navegação
func _on_Pedido_Navegador(requested_view : Interface.Views) -> void:
	if requested_view == view:
		visible = true
		return
	
	visible = false
