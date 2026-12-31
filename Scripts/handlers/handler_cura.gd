class_name HandlerCura
extends Node
## Tratamentos: usar um curativo em uma parte ou beber algo
##
## É uma ação: enquanto dura, a ação atual fica pausada (HandlerAtividade) e
## volta sozinha no fim. Um tratamento de cada vez
## A cura chega aos poucos; sem mais o que curar, o tratamento termina antes
##
## ITEM NOVO DE CURA: crie o item em HandlerInventario.ITENS e a entrada abaixo,
## com a mesma chave. "tipo": "curativo" (escolhe a parte) ou "bebida" (partes
## ao acaso, preferindo as mais feridas). "chance" (opcional): chance de fazer efeito
##
## O tratamento em andamento ainda não é salvo (não existe Salvar/Carregar)

const TRATAMENTOS : Dictionary = {
	"compressa": {"tipo": "curativo", "cura": 15, "segundos": 15.0},
	"cha": {"tipo": "bebida", "cura": 10, "segundos": 5.0},
	"cha_medicinal": {"tipo": "bebida", "cura": 10, "segundos": 10.0, "chance": 0.3},
}

## Item em uso ("" = nenhum) e parte escolhida ("" = bebida)
var _item : String = ""
var _parte : String = ""
## Quanto vai curar ao todo, quanto já curou e há quanto tempo começou
var _total : int = 0
var _entregue : int = 0
var _decorrido : float = 0.0

## A Referência única desse Handler
static var ref : HandlerCura

## O Check único desse Handler
func _enter_tree() -> void:
	if not ref:
		ref = self
		return
	
	queue_free()

## Disparado quando um tratamento começa ou termina
signal cura_alterada
## Disparado no fim; efeito = false quando o item não fez nada
signal tratamento_terminado(item : String, efeito : bool)

func ocupado() -> bool:
	return not _item.is_empty()

## Parte que está recebendo o curativo ("" se nenhuma)
func parte_tratada() -> String:
	return _parte

## De 0 a 1
func andamento() -> float:
	if not ocupado():
		return 0.0
	
	return minf(1.0, _decorrido / TRATAMENTOS[_item]["segundos"])

## Frase do tratamento em andamento
func descricao() -> String:
	if not ocupado():
		return ""
	
	if _parte.is_empty():
		return "Consumindo %s..." % HandlerInventario.ref.nome(_item)
	
	return "Aplicando %s: %s..." % [HandlerInventario.ref.nome(_item),
		String(HandlerCorpo.NOMES_PARTES[_parte]).to_lower()]

## Itens de um tipo que o personagem tem em mãos
func disponiveis(tipo : String) -> Array[String]:
	var lista : Array[String] = []
	for item in TRATAMENTOS:
		if TRATAMENTOS[item]["tipo"] == tipo and HandlerInventario.ref.quantidade(item) > 0:
			lista.append(item)
	
	return lista

func ha_ferimento() -> bool:
	return not _sortear_parte_ferida().is_empty()

func pode_usar(item : String, parte : String = "") -> bool:
	if ocupado() or item.is_empty() or HandlerInventario.ref.quantidade(item) <= 0:
		return false
	
	if TRATAMENTOS[item]["tipo"] == "curativo":
		return not parte.is_empty() and HandlerCorpo.ref.ferida(parte)
	
	return ha_ferimento()

## Gasta o item e começa o tratamento
func usar(item : String, parte : String = "") -> void:
	if not pode_usar(item, parte):
		return
	
	var dados : Dictionary = TRATAMENTOS[item]
	_item = item
	_parte = parte if dados["tipo"] == "curativo" else ""
	_total = dados["cura"] if randf() < dados.get("chance", 1.0) else 0
	_entregue = 0
	_decorrido = 0.0
	
	HandlerAtividade.ref.pausar(true)
	HandlerInventario.ref.remover(item)
	HandlerToxicidade.ref.adicionar(HandlerInventario.ref.toxicidade(item))
	cura_alterada.emit()

## Entrega os pontos de cura aos poucos
func _process(delta : float) -> void:
	if not ocupado():
		return
	
	_decorrido += delta
	var devido : int = floori(_total * andamento())
	while _entregue < devido:
		var parte : String = _parte if not _parte.is_empty() else _sortear_parte_ferida()
		if parte.is_empty() or not HandlerCorpo.ref.ferida(parte):
			_terminar()
			return
		_entregue += 1
		HandlerCorpo.ref.tratar(parte, 1)
	
	var sem_alvo : bool = _total > 0 and not (HandlerCorpo.ref.ferida(_parte) if not _parte.is_empty() else ha_ferimento())
	if andamento() >= 1.0 or sem_alvo:
		_terminar()

func _terminar() -> void:
	var item : String = _item
	var efeito : bool = _total > 0
	_item = ""
	_parte = ""
	HandlerAtividade.ref.pausar(false)
	cura_alterada.emit()
	tratamento_terminado.emit(item, efeito)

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
