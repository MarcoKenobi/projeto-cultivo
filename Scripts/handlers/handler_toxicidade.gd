class_name HandlerToxicidade
extends Node
## Toxicidade no sangue, em % (BASE PARA O FUTURO: ainda não aparece em tela)
##
## Cada consumível tem um valor em HandlerInventario.ITENS ("toxicidade")
## A partir de LIMIAR_IMPUREZAS o personagem fica com "Impurezas no Sangue":
## -10% na geração de Energia Interna (aplicado em Scripts/calculos/ganhos.gd)
## Com o ganho ainda muito baixo, o arredondamento pode esconder esses 10%

const MAXIMO : int = 100
const LIMIAR_IMPUREZAS : int = 25
const PENALIDADE_GERACAO : float = 0.10
const NOME_ESTADO : String = "Impurezas no Sangue"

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

## Retorna se o sangue já está impuro
func impuro() -> bool:
	return toxicidade() >= LIMIAR_IMPUREZAS

## Quanto a geração de Energia Interna rende (1.0 = normal)
func fator_geracao() -> float:
	return 1.0 - PENALIDADE_GERACAO if impuro() else 1.0
