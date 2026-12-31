class_name HandlerBuggos
extends Node
## Buggos: insetos grandes como tatus, resistentes e territoriais
## Os primeiros inimigos do jogo. Aparecem durante a coleta de ervas, e depois
## de analisar a carcaça também podem ser caçados (cartao_caca.gd)
##
## Uma pessoa Mortal e desarmada quase sempre só pode correr. Com muita sorte o
## Buggo está sozinho, e dá para vencê-lo no corpo a corpo
## (armas e combate ainda não existem: as chances são iguais para todos)
##
## As frases do encontro são escritas pelo HandlerLog

## Chance de um ataque a cada ciclo de coleta (0.10 = 10%)
const CHANCE_ATAQUE : float = 0.10
## Chance depois de analisar a carcaça por completo (cai um pouco a cada nível)
const CHANCE_ATAQUE_ESTUDADO : float = 0.05
## Chance de vencer quando atacado
const CHANCE_VITORIA : float = 0.10
## Caçando: chance de achar um Buggo por ciclo, e de vencê-lo
const CHANCE_ENCONTRO_CACA : float = 0.60
const CHANCE_VITORIA_CACA : float = 0.40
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

## Disparado depois de um encontro
## danos = {parte: dano sofrido}; carcaca = se a carcaça foi guardada
signal ataque(venceu : bool, danos : Dictionary, carcaca : bool, cacando : bool)

## Quanto se sabe sobre os Buggos diminui a chance de ser achado por eles
func chance_ataque() -> float:
	var sabido : float = float(HandlerEstudo.ref.nivel("carcaca_buggo")) / HandlerEstudo.NIVEL_MAXIMO
	return lerpf(CHANCE_ATAQUE, CHANCE_ATAQUE_ESTUDADO, sabido)

func caca_liberada() -> bool:
	return HandlerEstudo.ref.completo("carcaca_buggo")

## Sorteia se aparece um Buggo na coleta. Retorna true se houve ataque
func arriscar_ataque() -> bool:
	if randf() >= chance_ataque():
		return false
	
	_encontro(CHANCE_VITORIA, false)
	return true

## Um ciclo de caçada. Retorna true se houve encontro
func cacar() -> bool:
	if randf() >= CHANCE_ENCONTRO_CACA:
		return false
	
	_encontro(CHANCE_VITORIA_CACA, true)
	return true

func _encontro(chance_vitoria : float, cacando : bool) -> void:
	var venceu : bool = randf() < chance_vitoria
	var danos : Dictionary = _ferir_ao_acaso(
		DANO_VITORIA if venceu else DANO_FUGA,
		PARTES_VITORIA if venceu else PARTES_FUGA)
	
	var carcaca : bool = venceu and HandlerInventario.ref.adicionar("carcaca_buggo") == OK
	_registrar_no_bestiario(venceu)
	ataque.emit(venceu, danos, carcaca, cacando)

## Conta o encontro para o Bestiário do Diário
func _registrar_no_bestiario(venceu : bool) -> void:
	var ficha : Dictionary = Jogo.ref.data.bestiario.get("buggo", {"encontros": 0, "vitorias": 0})
	ficha["encontros"] += 1
	if venceu:
		ficha["vitorias"] += 1
	Jogo.ref.data.bestiario["buggo"] = ficha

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
