class_name HandlerExploracao
extends Node
## Guarda o andamento da exploração dos campos
## Depois de algumas explorações o campo de ervas é descoberto, e passa a ser
## possível coletar

## Quantas explorações são necessárias para descobrir as ervas
const EXPLORACOES_NECESSARIAS : int = 5

## A Referência única desse Handler
static var ref : HandlerExploracao

## O Check único desse Handler
func _enter_tree() -> void:
	if not ref:
		ref = self
		return
	
	queue_free()

## Retorna quantas explorações já foram feitas
func exploracoes() -> int:
	return Jogo.ref.data.exploracoes

## Retorna se o campo de ervas já foi encontrado
func campo_descoberto() -> bool:
	return exploracoes() >= EXPLORACOES_NECESSARIAS

## Conta uma exploração completa
func registrar_exploracao() -> void:
	if campo_descoberto():
		return
	
	Jogo.ref.data.exploracoes += 1
