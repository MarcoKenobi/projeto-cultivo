class_name HandlerEstudo
extends Node
## Gerencia o estudo dos itens do inventário
## Cada estudo gasta 1 item e sobe 1 nível. No nível máximo o item está
## compreendido, e coisas podem mudar (ex: a coleta passa a separar as ervas)
##
## O que um estudo completo libera é decidido por quem pergunta: completo("item")

## Níveis da barra de estudo de cada item
const NIVEL_MAXIMO : int = 10

## Temas de estudo (não gastam item). TEMA NOVO: basta adicionar aqui
## O progresso fica junto dos itens, em data.estudos, então a chave não pode
## repetir o nome de um item
const TEMAS : Dictionary = {
	"basicos": {"nome": "Princípios Básicos"},
}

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
## Disparado quando o nível de um tema muda
signal tema_estudado(tema : String)

## "Analisar" é liberado ao completar os Princípios Básicos
func analise_liberada() -> bool:
	return completo("basicos")

## Sobe 1 nível de um tema (nada acontece se já estiver completo)
func estudar_tema(tema : String) -> void:
	if not TEMAS.has(tema) or completo(tema):
		return
	
	Jogo.ref.data.estudos[tema] = nivel(tema) + 1
	tema_estudado.emit(tema)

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

## Gasta 1 item (ou 1 de durabilidade) e sobe 1 nível
## O nível sobe ANTES de gastar, para quem ouvir o inventário já ver o estudo
func estudar(item : String) -> void:
	if not pode_estudar(item):
		return
	
	Jogo.ref.data.estudos[item] = nivel(item) + 1
	HandlerInventario.ref.usar(item)
	estudo_alterado.emit(item)
