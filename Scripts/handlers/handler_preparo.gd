class_name HandlerPreparo
extends Node
## Produz itens (curativos, chás...) a partir de ingredientes
##
## RECEITA NOVA: crie o item em HandlerInventario.ITENS e a entrada abaixo,
## com a mesma chave. Ela aparece sozinha no cartão "Produzir" ao ser descoberta
## "requer" (opcional): item que precisa estar analisado por completo. Sem ele,
## a receita é descoberta ao ter o ingrediente em mãos pela primeira vez
## Ingrediente com durabilidade gasta usos, não unidades

const RECEITAS : Dictionary = {
	"cha_medicinal": {"ingrediente": "ervas", "custo": 2, "segundos": 4.0},
	"compressa": {"ingrediente": "ervas_verdes", "custo": 2, "segundos": 4.0, "requer": "ervas_verdes"},
	"cha": {"ingrediente": "ervas_verdes", "custo": 2, "segundos": 4.0, "requer": "ervas_verdes"},
	"carne_buggo": {"ingrediente": "carcaca_buggo", "custo": 1, "segundos": 5.0, "requer": "carcaca_buggo"},
}

## A Referência única desse Handler
static var ref : HandlerPreparo

## O Check único desse Handler
func _enter_tree() -> void:
	if not ref:
		ref = self
		return
	
	queue_free()

## Uma receita descoberta fica guardada (data.receitas)
func descoberta(item : String) -> bool:
	if item in Jogo.ref.data.receitas:
		return true
	
	var receita : Dictionary = RECEITAS[item]
	var nova : bool
	if receita.has("requer"):
		nova = HandlerEstudo.ref.completo(receita["requer"])
	else:
		nova = HandlerInventario.ref.quantidade(receita["ingrediente"]) > 0
	
	if nova:
		Jogo.ref.data.receitas.append(item)
	
	return nova

## Retorna se há ingredientes e espaço para produzir
func pode_preparar(item : String) -> bool:
	var receita : Dictionary = RECEITAS[item]
	return HandlerInventario.ref.quantidade(receita["ingrediente"]) >= receita["custo"] \
		and not HandlerInventario.ref.cheio(item)

## Gasta os ingredientes e guarda uma unidade
func preparar(item : String) -> void:
	if not pode_preparar(item):
		return
	
	var receita : Dictionary = RECEITAS[item]
	HandlerInventario.ref.usar(receita["ingrediente"], receita["custo"])
	HandlerInventario.ref.adicionar(item)
