class_name TelaLog
extends Control
## Tela do LOG de eventos: tudo o que foi anotado, do mais novo para o mais antigo
## Quem escreve as frases é o HandlerLog (Scripts/handlers/handler_log.gd)

##Referência para Interface do Usuário
@export var user_interface : Interface
## Referência para Visão/Views na navegação
@export var view: Interface.Views

## Texto com os eventos (fica dentro de uma área com rolagem)
@onready var texto : RichTextLabel = $Margem/Layout/Rolagem/Texto

## Ouve o LOG e Faz pedido da Navegação
func _ready() -> void:
	visible = false
	
	HandlerLog.ref.evento_registrado.connect(atualizar)
	user_interface.Pedido_Navegador.connect(_on_Pedido_Navegador)
	atualizar()

## Reescreve a lista de eventos
func atualizar() -> void:
	if HandlerLog.ref.eventos().is_empty():
		texto.text = "[center]Nada aconteceu ainda.[/center]"
		return
	
	texto.text = "\n\n".join(PackedStringArray(HandlerLog.ref.eventos()))

## Funcão que Ativa a visão dessa Cena na Navegação
func _on_Pedido_Navegador(requested_view : Interface.Views) -> void:
	visible = requested_view == view
