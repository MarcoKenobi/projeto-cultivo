class_name HandlerFolego
extends Node
## Gerencia o Fôlego (a "stamina" do personagem)
## Treinar gasta Fôlego, e meditar (descansar) recupera
## Não dá para fazer os dois ao mesmo tempo: treinar interrompe a meditação

## Fôlego máximo
const FOLEGO_MAXIMO : int = 20
## Fôlego gasto em cada clique de treino
const CUSTO_TREINO : int = 1
## Fôlego recuperado em cada ciclo de meditação
const RECUPERACAO_POR_CICLO : int = 2

## A Referência única desse Handler
static var ref : HandlerFolego

## O Check único desse Handler
func _enter_tree() -> void:
	if not ref:
		ref = self
		return
	
	queue_free()

## Disparado quando o Fôlego muda
signal folego_alterado
## Disparado quando há um esforço pesado (a meditação ouve e para)
signal esforco_feito

## Retorna o Fôlego atual
func folego() -> int:
	return Jogo.ref.data.folego

## Retorna se há Fôlego para um treino
func pode_treinar() -> bool:
	return folego() >= CUSTO_TREINO

## Gasta o Fôlego de um treino (FAILED se não houver)
func gastar_treino() -> Error:
	if not pode_treinar():
		return Error.FAILED
	
	Jogo.ref.data.folego -= CUSTO_TREINO
	esforco_feito.emit()
	folego_alterado.emit()
	
	return Error.OK

## Recupera o Fôlego de um ciclo de meditação (nunca acima do máximo)
func descansar() -> void:
	Jogo.ref.data.folego = mini(folego() + RECUPERACAO_POR_CICLO, FOLEGO_MAXIMO)
	folego_alterado.emit()
