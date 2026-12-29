class_name HandlerBuggos
extends Node
## Buggos: insetos grandes como tatus, resistentes e territoriais
## Os primeiros inimigos do jogo. Aparecem durante a coleta de ervas
##
## Uma pessoa Mortal e desarmada quase sempre só pode correr. Com muita sorte o
## Buggo está sozinho, e dá para vencê-lo no corpo a corpo
## (armas e combate ainda não existem: as chances são iguais para todos)
##
## As frases do encontro são escritas pelo HandlerLog

## Chance de um ataque a cada ciclo de coleta (0.15 = 15%)
const CHANCE_ATAQUE : float = 0.15
## Chance de vencer quando atacado
const CHANCE_VITORIA : float = 0.10
## Fugindo: ferimento leve, em 1 ou 2 partes
const DANO_FUGA : Vector2i = Vector2i(4, 10)
const PARTES_FUGA : Vector2i = Vector2i(1, 2)
## Vencendo: "moderadamente ferido", em 2 ou 3 partes
const DANO_VITORIA : Vector2i = Vector2i(10, 18)
const PARTES_VITORIA : Vector2i = Vector2i(2, 3)

## A Referência única desse Handler
static var ref : HandlerBuggos

## O Check único desse Handler
func _enter_tree() -> void:
	if not ref:
		ref = self
		return
	
	queue_free()

## Disparado depois de um ataque
## danos = {parte: dano sofrido}; carcaca = se a carcaça foi guardada
signal ataque(venceu : bool, danos : Dictionary, carcaca : bool)

## Sorteia se aparece um Buggo. Retorna true se houve ataque
func arriscar_ataque() -> bool:
	if randf() >= CHANCE_ATAQUE:
		return false
	
	var venceu : bool = randf() < CHANCE_VITORIA
	var danos : Dictionary = _ferir_ao_acaso(
		DANO_VITORIA if venceu else DANO_FUGA,
		PARTES_VITORIA if venceu else PARTES_FUGA)
	
	var carcaca : bool = venceu and HandlerInventario.ref.adicionar("carcaca_buggo") == OK
	ataque.emit(venceu, danos, carcaca)
	return true

## Reparte um dano total entre partes sorteadas do corpo
func _ferir_ao_acaso(faixa_dano : Vector2i, faixa_partes : Vector2i) -> Dictionary:
	var partes : Array = HandlerCorpo.NOMES_PARTES.keys()
	partes.shuffle()
	
	var quantas : int = randi_range(faixa_partes.x, faixa_partes.y)
	var restante : int = randi_range(faixa_dano.x, faixa_dano.y)
	var sofrido : Dictionary = {}
	
	for i in quantas:
		## A última parte leva o que sobrar; as outras deixam pelo menos 1 para as seguintes
		var faltam : int = quantas - i - 1
		var dano : int = restante if faltam == 0 else randi_range(1, maxi(1, restante - faltam))
		restante -= dano
		var parte : String = partes[i]
		var real : int = HandlerCorpo.ref.ferir(parte, dano, false)
		if real > 0:
			sofrido[parte] = real
	
	return sofrido
