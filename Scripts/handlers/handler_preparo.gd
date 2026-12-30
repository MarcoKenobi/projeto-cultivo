class_name HandlerPreparo
extends Node
## Transforma ingredientes em itens (curativos, chás...)
##
## RECEITA NOVA: crie o item em HandlerInventario.ITENS e a entrada abaixo,
## com a mesma chave. Ela aparece sozinha no cartão "Preparar"

const RECEITAS : Dictionary = {
	"emplasto": {"ingrediente": "ervas_verdes", "custo": 2, "segundos": 4.0},
	"cha": {"ingrediente": "ervas_verdes", "custo": 2, "segundos": 4.0},
}

## A Referência única desse Handler
static var ref : HandlerPreparo

## O Check único desse Handler
func _enter_tree() -> void:
	if not ref:
		ref = self
		return
	
	queue_free()

## Uma receita é descoberta quando o personagem já sabe separar o ingrediente
## (ou já tem o ingrediente ou o produto). Só as descobertas aparecem em tela
func descoberta(item : String) -> bool:
	var ingrediente : String = RECEITAS[item]["ingrediente"]
	return HandlerEstudo.ref.completo("ervas") \
		or HandlerInventario.ref.quantidade(ingrediente) > 0 \
		or HandlerInventario.ref.quantidade(item) > 0

## Retorna se há ingredientes e espaço para preparar
func pode_preparar(item : String) -> bool:
	var receita : Dictionary = RECEITAS[item]
	return HandlerInventario.ref.quantidade(receita["ingrediente"]) >= receita["custo"] \
		and not HandlerInventario.ref.cheio(item)

## Gasta os ingredientes e guarda uma unidade
func preparar(item : String) -> void:
	if not pode_preparar(item):
		return
	
	var receita : Dictionary = RECEITAS[item]
	HandlerInventario.ref.remover(receita["ingrediente"], receita["custo"])
	HandlerInventario.ref.adicionar(item)
