class_name HandlerCura
extends Node
## Cura com itens. Roda em paralelo com as ações (não interrompe nada)
##
## - Emplasto: aplicado em UMA parte, devolve CURA pontos ao longo de SEGUNDOS_EMPLASTO
##   (um emplasto por parte de cada vez)
## - Chá: devolve CURA pontos ao longo de SEGUNDOS_CHA, um a um, em partes sorteadas;
##   quanto mais ferida a parte, maior a chance (um chá de cada vez)
## Se não houver mais o que curar, o efeito termina antes
##
## Os efeitos em andamento ainda não são salvos (não existe Salvar/Carregar)

const CURA : int = 10
const SEGUNDOS_EMPLASTO : float = 15.0
const SEGUNDOS_CHA : float = 5.0

## Emplastos agindo: {parte: {"restam": pontos, "tempo": segundos acumulados}}
var _emplastos : Dictionary = {}
## Chá agindo
var _cha_restam : int = 0
var _cha_tempo : float = 0.0

## A Referência única desse Handler
static var ref : HandlerCura

## O Check único desse Handler
func _enter_tree() -> void:
	if not ref:
		ref = self
		return
	
	queue_free()

## Disparado quando um efeito começa ou termina
signal cura_alterada

func aplicando(parte : String) -> bool:
	return _emplastos.has(parte)

func tomando_cha() -> bool:
	return _cha_restam > 0

func pode_aplicar(parte : String) -> bool:
	return HandlerInventario.ref.quantidade("emplasto") > 0 \
		and HandlerCorpo.ref.ferida(parte) and not aplicando(parte)

func pode_beber() -> bool:
	if tomando_cha() or HandlerInventario.ref.quantidade("cha") <= 0:
		return false
	
	return not _sortear_parte_ferida().is_empty()

## Gasta um emplasto na parte
func aplicar(parte : String) -> void:
	if not pode_aplicar(parte):
		return
	
	_emplastos[parte] = {"restam": CURA, "tempo": 0.0}
	_consumir("emplasto")

## Gasta um chá
func beber() -> void:
	if not pode_beber():
		return
	
	_cha_restam = CURA
	_cha_tempo = 0.0
	_consumir("cha")

func _consumir(item : String) -> void:
	HandlerInventario.ref.remover(item)
	HandlerToxicidade.ref.adicionar(HandlerInventario.ref.toxicidade(item))
	cura_alterada.emit()

## Entrega os pontos de cura aos poucos
func _process(delta : float) -> void:
	for parte in _emplastos.keys():
		_avancar_emplasto(parte, delta)
	
	if tomando_cha():
		_avancar_cha(delta)

func _avancar_emplasto(parte : String, delta : float) -> void:
	var efeito : Dictionary = _emplastos[parte]
	var intervalo : float = SEGUNDOS_EMPLASTO / CURA
	efeito["tempo"] += delta
	
	while efeito["tempo"] >= intervalo and efeito["restam"] > 0:
		efeito["tempo"] -= intervalo
		efeito["restam"] -= 1
		HandlerCorpo.ref.tratar(parte, 1)
	
	if efeito["restam"] <= 0 or not HandlerCorpo.ref.ferida(parte):
		_emplastos.erase(parte)
		cura_alterada.emit()

func _avancar_cha(delta : float) -> void:
	var intervalo : float = SEGUNDOS_CHA / CURA
	_cha_tempo += delta
	
	while _cha_tempo >= intervalo and _cha_restam > 0:
		_cha_tempo -= intervalo
		var parte : String = _sortear_parte_ferida()
		if parte.is_empty():
			_cha_restam = 0
		else:
			_cha_restam -= 1
			HandlerCorpo.ref.tratar(parte, 1)
	
	if _cha_restam <= 0:
		cura_alterada.emit()

## Sorteia uma parte ferida, com peso igual à vida que falta ("" se não houver)
func _sortear_parte_ferida() -> String:
	var faltas : Dictionary = {}
	var total : int = 0
	for parte in HandlerCorpo.NOMES_PARTES:
		var falta : int = HandlerCorpo.ref.limite(parte) - HandlerCorpo.ref.vida(parte)
		if falta > 0:
			faltas[parte] = falta
			total += falta
	
	if total <= 0:
		return ""
	
	var sorteio : int = randi_range(1, total)
	for parte in faltas:
		sorteio -= faltas[parte]
		if sorteio <= 0:
			return parte
	
	return ""
