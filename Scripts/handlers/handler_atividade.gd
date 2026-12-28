class_name HandlerAtividade
extends Node
## Garante que o personagem faça uma coisa de cada vez
##
## Toda ação avisa quando começa (iniciar), e as ações demoradas ouvem o aviso
## para parar. Ex: treinar interrompe a meditação e a exploração
## Ação nova: chame iniciar() com um nome novo, e pare a sua quando ouvir outro nome

## A Referência única desse Handler
static var ref : HandlerAtividade

## O Check único desse Handler
func _enter_tree() -> void:
	if not ref:
		ref = self
		return
	
	queue_free()

## Disparado quando uma ação começa ("treino", "meditacao", "exploracao")
signal atividade_iniciada(nome : String)

## Avisa que uma ação começou
func iniciar(nome : String) -> void:
	atividade_iniciada.emit(nome)
