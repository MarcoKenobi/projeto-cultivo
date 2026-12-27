class_name HandlerRecursos
extends Node
## Gerencia os novos recursos: Energia Inata, Condicionamento Físico e Concentração
## (a Energia Interna continua no HandlerInterna)
##
## Ainda nada gera esses recursos. Quando um gerador ou upgrade precisar:
##     HandlerRecursos.ref.cultivar("concentracao", 1)
##     HandlerRecursos.ref.consumir("energia_inata", 5)
## O nome entre aspas precisa ser igual ao campo em data.gd

## A Referência única desse Handler
static var ref : HandlerRecursos

## O Check único desse Handler
func _enter_tree() -> void:
	if not ref:
		ref = self
		return
	
	queue_free()

## Disparado quando qualquer recurso muda (informa qual)
signal recurso_alterado(recurso : String)

## Retorna o valor de um recurso
func quantidade(recurso : String) -> int:
	return Jogo.ref.data.get(recurso)

## Cria uma quantidade específica de um recurso
func cultivar(recurso : String, quantity : int) -> void:
	Jogo.ref.data.set(recurso, quantidade(recurso) + quantity)
	recurso_alterado.emit(recurso)

## Consome uma quantidade específica de um recurso (FAILED se não houver)
func consumir(recurso : String, quantity : int) -> Error:
	if quantity > quantidade(recurso):
		return Error.FAILED
	
	Jogo.ref.data.set(recurso, quantidade(recurso) - quantity)
	recurso_alterado.emit(recurso)
	
	return Error.OK
