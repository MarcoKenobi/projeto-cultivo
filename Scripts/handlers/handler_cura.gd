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
## ao acaso, preferindo as mais feridas)
##
## ITEM INCERTO (como o Chá medicinal): dê a ele uma lista em EFEITOS. Um efeito
## é sorteado por uso, pelo "peso". Pode ser bebido mesmo sem ferimentos, leva o
## tempo todo (suspense), e cada efeito sentido fica anotado no Diário
## Efeito novo: peso em EFEITOS, nome em NOMES_EFEITOS, a regra em
## _aplicar_efeito() e a frase em HandlerLog.FRASES ("cha_" + chave)
##
## O tratamento em andamento ainda não é salvo (não existe Salvar/Carregar)

const TRATAMENTOS : Dictionary = {
	"compressa": {"tipo": "curativo", "cura": 15, "segundos": 15.0},
	"cha": {"tipo": "bebida", "cura": 10, "segundos": 5.0},
	"cha_medicinal": {"tipo": "bebida", "cura": 10, "segundos": 10.0},
}

## Os pesos somam 100, então cada um é a própria chance em %
const EFEITOS : Dictionary = {
	"cha_medicinal": [
		{"chave": "cura", "peso": 30},
		{"chave": "toxina", "peso": 30},
		{"chave": "clareza", "peso": 10},
		{"chave": "vigor", "peso": 10},
		{"chave": "colica", "peso": 8},
		{"chave": "qi", "peso": 6},
		{"chave": "expurgo", "peso": 6},
	],
}

## Como cada efeito aparece no Diário, depois de sentido
const NOMES_EFEITOS : Dictionary = {
	"cura": "Alívio: fecha feridas aos poucos",
	"toxina": "Folha ruim: intoxica o sangue",
	"clareza": "Mente desperta: dá Concentração",
	"vigor": "Calor no ventre: devolve Vigor",
	"colica": "Cólica: fere o abdômen",
	"qi": "Sopro da raiz: dá Energia Interna",
	"expurgo": "Suor amargo: expurga toxicidade",
}

## Valores dos efeitos
const TOXICIDADE_CHA : int = 8
const CLAREZA_CONCENTRACAO : int = 5
const VIGOR_DEVOLVIDO : int = 10
const COLICA_DANO : Vector2i = Vector2i(3, 6)
const QI_BASE : int = 8
const EXPURGO_TOXICIDADE : int = 10

## Item em uso ("" = nenhum) e parte escolhida ("" = bebida)
var _item : String = ""
var _parte : String = ""
## Efeito sorteado de um item incerto ("" = item comum)
var _efeito : String = ""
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
## Disparado quando um item incerto mostra o que fez
## "valor" é o quanto rendeu (vida, toxicidade, Vigor...)
signal efeito_sentido(item : String, efeito : String, valor : int)

func ocupado() -> bool:
	return not _item.is_empty()

## Parte que está recebendo o curativo ("" se nenhuma)
func parte_tratada() -> String:
	return _parte

## Item incerto: o resultado só se sabe no fim
func incerto(item : String) -> bool:
	return EFEITOS.has(item)

## Efeitos que o personagem já sentiu com um item
func efeitos_vistos(item : String) -> Array:
	return Jogo.ref.data.efeitos_vistos.get(item, [])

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

## Retorna se o personagem já teve em mãos algo de um tipo
func ja_teve(tipo : String) -> bool:
	for item in TRATAMENTOS:
		if TRATAMENTOS[item]["tipo"] == tipo and HandlerInventario.ref.visto(item):
			return true
	
	return false

func ha_ferimento() -> bool:
	return not _sortear_parte_ferida().is_empty()

func pode_usar(item : String, parte : String = "") -> bool:
	if ocupado() or item.is_empty() or HandlerInventario.ref.quantidade(item) <= 0:
		return false
	
	if TRATAMENTOS[item]["tipo"] == "curativo":
		return not parte.is_empty() and HandlerCorpo.ref.ferida(parte)
	
	return incerto(item) or ha_ferimento()

## Gasta o item e começa o tratamento
func usar(item : String, parte : String = "") -> void:
	if not pode_usar(item, parte):
		return
	
	var dados : Dictionary = TRATAMENTOS[item]
	_item = item
	_parte = parte if dados["tipo"] == "curativo" else ""
	_efeito = _sortear_efeito(item)
	_total = dados["cura"] if _efeito == "" or _efeito == "cura" else 0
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
			break
		_entregue += 1
		HandlerCorpo.ref.tratar(parte, 1)
	
	## Item comum para cedo quando não há mais o que curar; o incerto vai até o fim
	var sem_alvo : bool = false
	if not incerto(_item):
		sem_alvo = not (HandlerCorpo.ref.ferida(_parte) if not _parte.is_empty() else ha_ferimento())
	
	if andamento() >= 1.0 or sem_alvo:
		_terminar()

func _terminar() -> void:
	## O efeito do item incerto acontece ainda durante a ação
	if not _efeito.is_empty():
		var valor : int = _aplicar_efeito(_efeito)
		_anotar_efeito(_item, _efeito)
		efeito_sentido.emit(_item, _efeito, valor)
	
	_item = ""
	_parte = ""
	_efeito = ""
	HandlerAtividade.ref.pausar(false)
	cura_alterada.emit()

## Aplica o que ainda falta do efeito sorteado e retorna o quanto rendeu
func _aplicar_efeito(efeito : String) -> int:
	match efeito:
		"cura":
			## Já foi entregue aos poucos
			return _entregue
		"toxina":
			HandlerToxicidade.ref.adicionar(TOXICIDADE_CHA)
			return TOXICIDADE_CHA
		"clareza":
			var antes : int = HandlerRecursos.ref.quantidade("concentracao")
			HandlerRecursos.ref.cultivar("concentracao", CLAREZA_CONCENTRACAO)
			return HandlerRecursos.ref.quantidade("concentracao") - antes
		"vigor":
			var antes : int = HandlerFolego.ref.folego()
			HandlerFolego.ref.recuperar(VIGOR_DEVOLVIDO)
			return HandlerFolego.ref.folego() - antes
		"colica":
			## O HandlerLog escreve a própria frase, por isso "anotar" = false
			return HandlerCorpo.ref.ferir("abdomen", randi_range(COLICA_DANO.x, COLICA_DANO.y), false)
		"qi":
			var ganho : int = QI_BASE * HandlerReinos.ref.multiplicador()
			HandlerInterna.ref.cultivar_interna(ganho)
			return ganho
		"expurgo":
			var antes : int = HandlerToxicidade.ref.toxicidade()
			HandlerToxicidade.ref.adicionar(-EXPURGO_TOXICIDADE)
			return antes - HandlerToxicidade.ref.toxicidade()
	
	return 0

## Sorteia um efeito pelo peso ("" para item comum)
func _sortear_efeito(item : String) -> String:
	if not incerto(item):
		return ""
	
	var total : int = 0
	for efeito in EFEITOS[item]:
		total += efeito["peso"]
	
	var sorteio : int = randi_range(1, total)
	for efeito in EFEITOS[item]:
		sorteio -= efeito["peso"]
		if sorteio <= 0:
			return efeito["chave"]
	
	return ""

## Guarda o efeito para o Diário mostrar
func _anotar_efeito(item : String, efeito : String) -> void:
	var vistos : Array = efeitos_vistos(item)
	if not efeito in vistos:
		vistos.append(efeito)
		Jogo.ref.data.efeitos_vistos[item] = vistos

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
