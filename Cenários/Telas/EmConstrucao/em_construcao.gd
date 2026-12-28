class_name TelaEmConstrucao
extends Control
## Tela provisória para funções futuras (Estudo, Conversar...)
## A mesma cena é usada várias vezes: título, descrição e ícone
## são preenchidos no Inspetor, em cada cópia dentro de interface.tscn

##Referência para Interface do Usuário
@export var user_interface : Interface
## Referência para Visão/Views na navegação
@export var view: Interface.Views
## Título da tela
@export var titulo : String
## Texto explicativo da tela
@export var descricao : String
## Ícone grande da tela (arquivos em res://assets/Icons/)
@export var icone : Texture2D

## Preenche a tela e Faz pedido da Navegação
func _ready() -> void:
	visible = false
	$Centro/Lista/Icone.texture = icone
	$Centro/Lista/Titulo.text = titulo
	$Centro/Lista/Descricao.text = descricao
	user_interface.Pedido_Navegador.connect(_on_Pedido_Navegador)

## Funcão que Ativa a visão dessa Cena na Navegação
func _on_Pedido_Navegador(requested_view : Interface.Views) -> void:
	visible = requested_view == view
