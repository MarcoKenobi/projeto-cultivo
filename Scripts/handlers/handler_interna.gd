class_name HandlerInterna
extends Node
## Gerencia Energia interna e Signals relacionados

## A Referência única desse Handler
static var ref : HandlerInterna

## O Check único desse Handler
func _enter_tree() -> void:
	if not ref:
		ref = self
		return
	
	queue_free()

## Disparado quando Energia Interna é cultivada
signal interna_cultivada(quantity : int)
## Disparado quando Energia Interna é consumida
signal interna_consumida(quantity : int)

## Retorna o valor de Energia Interna
func interna() -> int:
	return Jogo.ref.data.interna

## Cria uma quantidade específica de Energia Interna
func cultivar_interna(quantity : int) -> void:
	Jogo.ref.data.interna += quantity
	interna_cultivada.emit(quantity)

## Consome uma quantidade específica de Energia Interna
func consumir_interna(quantity : int) -> Error:
	if quantity > Jogo.ref.data.interna:
		return Error.FAILED
	
	Jogo.ref.data.interna -= quantity
	interna_consumida.emit(quantity)
	
	return Error.OK
