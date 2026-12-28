class_name HandlerInventario
extends Node
## Gerencia os itens que o personagem carrega (cada um tem um máximo)
##
## ITEM NOVO:
## 1. Adicione uma entrada em ITENS abaixo
## 2. Adicione a mesma chave em "inventario", no data.gd
## A tela de Inventário cria a linha sozinha

const ITENS : Dictionary = {
	"ervas": {"nome": "Ervas", "maximo": 10, "icone": preload("res://assets/Icons/sprout.svg")},
}

## A Referência única desse Handler
static var ref : HandlerInventario

## O Check único desse Handler
func _enter_tree() -> void:
	if not ref:
		ref = self
		return
	
	queue_free()

## Disparado quando a quantidade de um item muda
signal inventario_alterado(item : String)

## Retorna quanto o personagem carrega de um item
func quantidade(item : String) -> int:
	return Jogo.ref.data.inventario.get(item, 0)

## Retorna o máximo que se pode carregar de um item
func maximo(item : String) -> int:
	return ITENS[item]["maximo"]

## Retorna se não cabe mais desse item
func cheio(item : String) -> bool:
	return quantidade(item) >= maximo(item)

## Guarda um item (FAILED se já estiver cheio)
func adicionar(item : String, quantity : int = 1) -> Error:
	if cheio(item):
		return Error.FAILED
	
	Jogo.ref.data.inventario[item] = mini(quantidade(item) + quantity, maximo(item))
	inventario_alterado.emit(item)
	
	return Error.OK
