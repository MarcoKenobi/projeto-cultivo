class_name HandlerToxicidade
extends Node
## Toxicidade no sangue, em %
##
## Sobe com consumíveis ("toxicidade" em HandlerInventario.ITENS) e com o azar
## no Chá medicinal (handler_cura.gd). Aparece em Corpo e Saúde quando é maior que 0
## A partir de LIMIAR_IMPUREZAS o personagem fica com "Impurezas no Sangue":
## -10% na geração de Energia Interna (aplicado em Scripts/calculos/ganhos.gd)
## Com o ganho ainda muito baixo, o arredondamento pode esconder esses 10%
## Sai devagar ao Meditar (CICLOS_POR_EXPURGO; use 0 para desligar)

const MAXIMO : int = 100
const LIMIAR_IMPUREZAS : int = 25
const PENALIDADE_GERACAO : float = 0.10
const NOME_ESTADO : String = "Impurezas no Sangue"
## A cada quantos ciclos de meditação o corpo expurga 1%
const CICLOS_POR_EXPURGO : int = 6

## Ciclos contados até o próximo expurgo
var _ciclos : int = 0

## A Referência única desse Handler
static var ref : HandlerToxicidade

## O Check único desse Handler
func _enter_tree() -> void:
	if not ref:
		ref = self
		return
	
	queue_free()

## Disparado quando a toxicidade muda
signal toxicidade_alterada

## Retorna a toxicidade atual
func toxicidade() -> int:
	return Jogo.ref.data.toxicidade

## Soma a toxicidade de um consumível (entre 0 e MAXIMO)
func adicionar(quantity : int) -> void:
	if quantity == 0:
		return
	
	Jogo.ref.data.toxicidade = clampi(toxicidade() + quantity, 0, MAXIMO)
	toxicidade_alterada.emit()

## Chamado a cada ciclo de meditação (handler_corpo.gd)
func descansar() -> void:
	if CICLOS_POR_EXPURGO <= 0 or toxicidade() <= 0:
		_ciclos = 0
		return
	
	_ciclos += 1
	if _ciclos >= CICLOS_POR_EXPURGO:
		_ciclos = 0
		adicionar(-1)

## Retorna se o sangue já está impuro
func impuro() -> bool:
	return toxicidade() >= LIMIAR_IMPUREZAS

## Quanto a geração de Energia Interna rende (1.0 = normal)
func fator_geracao() -> float:
	return 1.0 - PENALIDADE_GERACAO if impuro() else 1.0
