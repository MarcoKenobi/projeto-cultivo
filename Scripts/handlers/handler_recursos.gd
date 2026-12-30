class_name HandlerRecursos
extends Node
## Gerencia os recursos: Energia Inata, Condicionamento Físico e Concentração
## (a Energia Interna continua no HandlerInterna)
##
## - Condicionamento Físico: +1 a cada CLIQUES_POR_CONDICIONAMENTO treinos.
##   Limite igual ao do Fôlego. Gasto na Exploração
## - Concentração: +1 a cada CICLOS_POR_CONCENTRACAO ciclos de meditação.
##   Limite fixo. Gasta no Estudo
##
## Uso geral:
##     HandlerRecursos.ref.cultivar("concentracao", 1)
##     HandlerRecursos.ref.consumir("energia_inata", 5)
## O nome entre aspas precisa ser igual ao campo em data.gd

const CLIQUES_POR_CONDICIONAMENTO : int = 3
const CICLOS_POR_CONCENTRACAO : int = 2
const CONCENTRACAO_MAXIMA : int = 20

## Contagens até o próximo ponto
var _cliques_treino : int = 0
var _ciclos_meditacao : int = 0

## A Referência única desse Handler
static var ref : HandlerRecursos

## O Check único desse Handler
func _enter_tree() -> void:
	if not ref:
		ref = self
		return
	
	queue_free()

## Disparado quando qualquer recurso muda (informa qual)
signal recurso_alterado(recurso : String)

## Retorna o valor de um recurso
func quantidade(recurso : String) -> int:
	return Jogo.ref.data.get(recurso)

## Retorna o limite de um recurso (-1 = sem limite)
func limite(recurso : String) -> int:
	match recurso:
		"concentracao":
			return CONCENTRACAO_MAXIMA
		"condicionamento_fisico":
			## Mesmo cálculo do Fôlego
			return HandlerFolego.ref.maximo()
	
	return -1

## Cria uma quantidade específica de um recurso (nunca acima do limite)
func cultivar(recurso : String, quantity : int) -> void:
	var novo : int = quantidade(recurso) + quantity
	if limite(recurso) >= 0:
		novo = mini(novo, limite(recurso))
	Jogo.ref.data.set(recurso, novo)
	recurso_alterado.emit(recurso)

## Chamado a cada clique de treino
func contar_treino() -> void:
	_cliques_treino += 1
	if _cliques_treino >= CLIQUES_POR_CONDICIONAMENTO:
		_cliques_treino = 0
		cultivar("condicionamento_fisico", 1)

## Chamado a cada ciclo de meditação
func contar_meditacao() -> void:
	_ciclos_meditacao += 1
	if _ciclos_meditacao >= CICLOS_POR_CONCENTRACAO:
		_ciclos_meditacao = 0
		cultivar("concentracao", 1)

## Consome uma quantidade específica de um recurso (FAILED se não houver)
func consumir(recurso : String, quantity : int) -> Error:
	if quantity > quantidade(recurso):
		return Error.FAILED
	
	Jogo.ref.data.set(recurso, quantidade(recurso) - quantity)
	recurso_alterado.emit(recurso)
	
	return Error.OK
