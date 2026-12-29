class_name HandlerEstudo
extends Node
## Gerencia o estudo dos itens do inventário
## Cada estudo gasta 1 item e sobe 1 nível. No nível máximo o item está
## compreendido, e coisas podem mudar (ex: a coleta passa a separar as ervas)
##
## O que um estudo completo libera é decidido por quem pergunta: completo("item")

## Níveis da barra de estudo de cada item
const NIVEL_MAXIMO : int = 10

## A Referência única desse Handler
static var ref : HandlerEstudo

## O Check único desse Handler
func _enter_tree() -> void:
	if not ref:
		ref = self
		return
	
	queue_free()

## Disparado quando o nível de estudo de um item muda
signal estudo_alterado(item : String)

## Retorna o nível de estudo de um item
func nivel(item : String) -> int:
	return Jogo.ref.data.estudos.get(item, 0)

## Retorna se o item já foi totalmente estudado
func completo(item : String) -> bool:
	return nivel(item) >= NIVEL_MAXIMO

## Retorna se dá para estudar o item agora
func pode_estudar(item : String) -> bool:
	if not HandlerInventario.ref.estudavel(item):
		return false
	
	return not completo(item) and HandlerInventario.ref.quantidade(item) > 0

## Gasta 1 item e sobe 1 nível
## O nível sobe ANTES de gastar, para quem ouvir o inventário já ver o estudo
func estudar(item : String) -> void:
	if not pode_estudar(item):
		return
	
	Jogo.ref.data.estudos[item] = nivel(item) + 1
	HandlerInventario.ref.remover(item)
	estudo_alterado.emit(item)
