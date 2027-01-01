class_name HandlerLog
extends Node
## LOG de eventos: danos e acontecimentos importantes, em frases
##
## Danos:
## - um golpe de DANO_RELEVANTE ou mais é anotado na hora
## - golpes menores são somados, e o total é anotado alguns segundos depois
##   que os danos param
##
## FRASE NOVA: escreva em FRASES (com {marcadores}) e chame registrar()
## Cada lista pode ter várias versões: uma é sorteada

## Quantos eventos são guardados
const MAXIMO : int = 100
## Dano de um único golpe que merece uma frase própria
const DANO_RELEVANTE : int = 10
## Segundos sem novos danos até anotar o total acumulado
const SEGUNDOS_PARA_SOMAR : float = 4.0

## Cor usada em nomes de lugares, itens e reinos
const COR_DESTAQUE : String = "#ffffff"

const FRASES : Dictionary = {
	"golpe_forte": ["Um golpe pesado atingiu {parte}: {dano} de dano."],
	"ferimentos": [
		"O esforço cobrou o seu preço: {danos}.",
		"Pequenos ferimentos se acumularam: {danos}.",
	],
	"inutilizado": ["Seu {parte} não responde mais. Ele está {estado} até ser tratado."],
	"buggos_fuga": [
		"Um grupo de {criatura} surgiu enquanto você coletava ervas. Você conseguiu fugir, mas não ileso: {danos}.",
		"{criatura} territoriais avançaram pelo mato. Correr foi a única saída, e custou {danos}.",
	],
	"buggos_vitoria": [
		"Um {criatura} solitário atacou. Você pisoteou e se atracou com ele até o fim, saindo ferido ({danos}).",
	],
	"carcaca": ["Vitória! Você guardou uma {item}."],
	"carcaca_sem_espaco": ["Você venceu, mas não há onde guardar outra {item}."],
	"descoberta_ervas": ["Você encontrou um {lugar}. Agora é possível colhê-las."],
	"descoberta_agua": ["Você achou um {lugar}! Beber dele recupera o Vigor depressa."],
	"cacada_vitoria": [
		"Você rastreou um {criatura} e o venceu, saindo ferido ({danos}).",
	],
	"cacada_fuga": [
		"O {criatura} que você caçava levou a melhor. Você recuou, e custou {danos}.",
	],
	"cha_cura": ["O {item} fez efeito. Um calor manso fechou parte das feridas (+{valor} de vida)."],
	"cha_cura_sem_ferida": ["O {item} espalhou um calor curativo, mas não havia ferida para fechar."],
	"cha_toxina": ["Uma das folhas do {item} não era o que parecia. A boca amargou e o sangue pesou (+{valor}% de Toxicidade)."],
	"cha_clareza": ["O {item} limpou a cabeça como vento em vidraça (+{valor} de Concentração)."],
	"cha_vigor": ["O {item} acendeu um braseiro no ventre e o cansaço recuou (+{valor} de Vigor)."],
	"cha_colica": ["O {item} revirou suas entranhas em uma cólica violenta (-{valor} em abdômen)."],
	"cha_qi": ["Havia uma raiz rara no {item}: um sopro morno desceu até o dantian (+{valor} de Energia Interna)."],
	"cha_expurgo": ["O {item} fez você suar escuro e amargo, levando impurezas embora (-{valor}% de Toxicidade)."],
	"cha_expurgo_limpo": ["O {item} fez você suar em bicas, mas não havia impureza a expulsar."],
	"impurezas": ["Seu sangue está turvo. {estado}: a Energia Interna passa a render menos."],
	"estudo_ervas": ["Seus olhos mudaram: nos caules e na seiva há {item} que antes pareciam iguais."],
	"estudo": ["Você terminou de analisar {item}."],
	"basicos": ["Os fundamentos se encaixaram: agora você consegue analisar o que carrega."],
	"avanco": ["Sua energia encontrou um novo ritmo: você avançou para {camada}."],
	"barreira": ["Um grande dia: você superou uma Barreira e alcançou {reino}!"],
	"transbordo": ["Parece que meu corpo não consegue conter mais energia que isso por enquanto, e está deixando ela transbordar... que desperdício."],
}

## A Referência única desse Handler
static var ref : HandlerLog

## Danos pequenos ainda não anotados, por parte
var _acumulado : Dictionary = {}
## Se o sangue já estava impuro, para avisar só na mudança
var _impuro : bool = false
## Conta o silêncio depois do último dano
var _espera : Timer

## O Check único desse Handler
func _enter_tree() -> void:
	if not ref:
		ref = self
		return
	
	queue_free()

## Disparado quando um evento novo é anotado
signal evento_registrado

## Cria o contador e passa a ouvir os acontecimentos
func _ready() -> void:
	_espera = Timer.new()
	_espera.one_shot = true
	_espera.timeout.connect(_anotar_acumulado)
	add_child(_espera)
	
	HandlerCorpo.ref.dano_sofrido.connect(_on_dano_sofrido)
	HandlerBuggos.ref.ataque.connect(_on_ataque)
	HandlerExploracao.ref.descoberta.connect(_on_descoberta)
	HandlerEstudo.ref.estudo_alterado.connect(_on_estudo_alterado)
	HandlerEstudo.ref.tema_estudado.connect(_on_tema_estudado)
	HandlerCura.ref.efeito_sentido.connect(_on_efeito_sentido)
	HandlerToxicidade.ref.toxicidade_alterada.connect(_on_toxicidade_alterada)
	HandlerReinos.ref.estagio_alterado.connect(_on_estagio_alterado)
	HandlerInterna.ref.vazamento_sentido.connect(_on_vazamento_sentido)

## Todos os eventos, do mais novo para o mais antigo
func eventos() -> Array:
	return Jogo.ref.data.eventos

## O evento mais novo ("" se ainda não houve nenhum)
func ultimo() -> String:
	return "" if eventos().is_empty() else eventos()[0]

## Anota um evento (aceita BBCode)
func registrar(texto : String) -> void:
	eventos().push_front(texto)
	if eventos().size() > MAXIMO:
		eventos().resize(MAXIMO)
	
	evento_registrado.emit()

## Sorteia uma versão da frase e preenche os marcadores
func _frase(chave : String, valores : Dictionary = {}) -> String:
	var versoes : Array = FRASES[chave]
	return String(versoes.pick_random()).format(valores)

## Destaca um nome. A "chave" liga o termo à explicação dele (glossario.gd),
## que aparece ao passar o mouse
func _destaque(texto : String, chave : String) -> String:
	return "[hint=%s][color=%s]%s[/color][/hint]" % [chave, COR_DESTAQUE, texto]

## "-4 em braço esquerdo, -2 em torso", em vermelho
func _lista_danos(danos : Dictionary) -> String:
	if danos.is_empty():
		return "nada além do susto"
	
	var pedacos : PackedStringArray = PackedStringArray()
	for parte in danos:
		var nome : String = HandlerCorpo.NOMES_PARTES[parte]
		pedacos.append("-%s em %s" % [danos[parte], nome.to_lower()])
	
	return Ganhos.penalidade(", ".join(pedacos))

## Golpe forte é anotado na hora; os pequenos entram na soma
func _on_dano_sofrido(parte : String, quantidade : int, anotar : bool) -> void:
	if anotar:
		if quantidade >= DANO_RELEVANTE:
			var nome : String = HandlerCorpo.NOMES_PARTES[parte]
			registrar(_frase("golpe_forte", {"parte": nome.to_lower(), "dano": Ganhos.penalidade(str(quantidade))}))
		else:
			_acumulado[parte] = _acumulado.get(parte, 0) + quantidade
			## Cada dano novo recomeça a contagem
			_espera.start(SEGUNDOS_PARA_SOMAR)
	
	if HandlerCorpo.ref.vida(parte) <= 0:
		_anotar_inutilizado(parte)

## Braços e pernas zerados ganham um aviso
func _anotar_inutilizado(parte : String) -> void:
	if not (parte.begins_with("braco") or parte.begins_with("perna")):
		return
	
	var nome : String = HandlerCorpo.NOMES_PARTES[parte]
	var estado : String = "inutilizada" if parte.begins_with("perna") else "inutilizado"
	var frase : String = _frase("inutilizado", {"parte": nome.to_lower(), "estado": estado})
	## "Seu perna" não existe
	if parte.begins_with("perna"):
		frase = frase.replace("Seu ", "Sua ").replace("Ele está", "Ela está")
	
	registrar(Ganhos.penalidade(frase))

## Anota a soma dos danos pequenos
func _anotar_acumulado() -> void:
	if _acumulado.is_empty():
		return
	
	registrar(_frase("ferimentos", {"danos": _lista_danos(_acumulado)}))
	_acumulado.clear()

func _on_ataque(venceu : bool, danos : Dictionary, carcaca : bool, cacando : bool) -> void:
	var criatura : String = _destaque("Buggo" if venceu or cacando else "Buggos", "buggo")
	var chave : String = "buggos_vitoria" if venceu else "buggos_fuga"
	if cacando:
		chave = "cacada_vitoria" if venceu else "cacada_fuga"
	var texto : String = _frase(chave, {"criatura": criatura, "danos": _lista_danos(danos)})
	
	if venceu:
		var item : String = _destaque(HandlerInventario.ref.nome("carcaca_buggo"), "carcaca_buggo")
		texto += " " + Ganhos.bonus(_frase("carcaca" if carcaca else "carcaca_sem_espaco", {"item": item}))
	
	registrar(texto)

func _on_descoberta(etapa : int) -> void:
	if etapa == 1:
		registrar(_frase("descoberta_ervas", {"lugar": _destaque("campo com ervas", "campo")}))
	elif etapa == 2:
		registrar(_frase("descoberta_agua", {"lugar": _destaque("riacho de água fresca", "riacho")}))

func _on_estudo_alterado(item : String) -> void:
	if not HandlerEstudo.ref.completo(item):
		return
	
	if item == "ervas":
		var nomes : String = "%s e %s" % [_destaque("ervas verdes", "ervas_verdes"), _destaque("azuis", "ervas_azuis")]
		registrar(_frase("estudo_ervas", {"item": nomes}))
	else:
		registrar(_frase("estudo", {"item": _destaque(HandlerInventario.ref.nome(item), item)}))

func _on_tema_estudado(tema : String) -> void:
	if tema == "basicos" and HandlerEstudo.ref.completo(tema):
		registrar(_frase("basicos"))

## Só os itens incertos precisam de aviso: os outros sempre funcionam
func _on_efeito_sentido(item : String, efeito : String, valor : int) -> void:
	var chave : String = "cha_" + efeito
	if efeito == "cura" and valor <= 0:
		chave = "cha_cura_sem_ferida"
	elif efeito == "expurgo" and valor <= 0:
		chave = "cha_expurgo_limpo"
	
	var nome : String = _destaque(HandlerInventario.ref.nome(item), item)
	var texto : String = _frase(chave, {"item": nome, "valor": valor})
	if efeito == "toxina" or efeito == "colica":
		texto = Ganhos.penalidade(texto)
	
	registrar(texto)

## Avisa quando o sangue passa a ficar impuro
func _on_toxicidade_alterada() -> void:
	var agora : bool = HandlerToxicidade.ref.impuro()
	if agora and not _impuro:
		registrar(Ganhos.penalidade(_frase("impurezas", {"estado": HandlerToxicidade.NOME_ESTADO})))
	
	_impuro = agora

func _on_estagio_alterado(barreira : bool) -> void:
	var reino : String = "[hint=reino]%s[/hint]" % HandlerReinos.ref.nome()
	var chave : String = "barreira" if barreira else "avanco"
	registrar(Ganhos.bonus(_frase(chave, {"reino": reino, "camada": HandlerReinos.ref.nome_camada()})))

## Só acontece uma vez: em âmbar, e a dica fica na Energia Interna
func _on_vazamento_sentido() -> void:
	registrar("[color=%s]%s[/color]" % [Ganhos.COR_AVISO, _frase("transbordo")])
