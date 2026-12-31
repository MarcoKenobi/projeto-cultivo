class_name HandlerFolego
extends Node
## Gerencia o Vigor (a "stamina" do personagem; no código continua "folego")
## Treinar e Produzir gastam Vigor. Ele volta:
## - sozinho, +1 a cada SEGUNDOS_POR_PONTO, durante uma ação que não o gasta
##   (no futuro, só sem "Fome"). Sem ação nenhuma, não volta
## - meditando, com um extra por ciclo

## Vigor máximo como fração da Energia Inata (0.2 = 20%)
## Habilidades futuras podem mudar o cálculo em maximo()
const FRACAO_DA_INATA : float = 0.2
## Vigor gasto em cada clique de treino
const CUSTO_TREINO : int = 1
## Vigor extra em cada ciclo de meditação
const RECUPERACAO_POR_CICLO : int = 2
## Recuperação natural
const SEGUNDOS_POR_PONTO : float = 2.0
## Ações contínuas que gastam Vigor, e por isso não o recuperam
const ACOES_QUE_GASTAM : Array[String] = ["preparo"]

## Tempo acumulado até o próximo ponto
var _tempo : float = 0.0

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

## Retorna o Fôlego máximo atual (o Condicionamento Físico usa o mesmo)
func maximo() -> int:
	return maxi(1, roundi(Jogo.ref.data.energia_inata * FRACAO_DA_INATA))

## Retorna o Fôlego atual (nunca acima do máximo)
func folego() -> int:
	return mini(Jogo.ref.data.folego, maximo())

## Retorna se há Fôlego para um treino
func pode_treinar() -> bool:
	return folego() >= CUSTO_TREINO

## Gasta o Fôlego de um treino (FAILED se não houver)
func gastar_treino() -> Error:
	if not pode_treinar():
		return Error.FAILED
	
	Jogo.ref.data.folego -= CUSTO_TREINO
	folego_alterado.emit()
	
	return Error.OK

## Gasta uma quantidade qualquer de Fôlego (FAILED se não houver)
func gastar(quantity : int) -> Error:
	if folego() < quantity:
		return Error.FAILED
	
	Jogo.ref.data.folego = folego() - quantity
	folego_alterado.emit()
	
	return Error.OK

## Retorna se o Fôlego está no máximo
func cheio() -> bool:
	return folego() >= maximo()

## Recupera uma quantidade de Fôlego (nunca acima do máximo)
func recuperar(quantity : int) -> void:
	Jogo.ref.data.folego = mini(folego() + quantity, maximo())
	folego_alterado.emit()

## Recuperação natural. Um tratamento conta como ação que não gasta Vigor
func _process(delta : float) -> void:
	var acao : String = HandlerAtividade.ref.em_andamento()
	var descansando : bool = HandlerAtividade.ref.pausada \
		or (not acao.is_empty() and not acao in ACOES_QUE_GASTAM)
	if not descansando or cheio():
		_tempo = 0.0
		return
	
	_tempo += delta
	if _tempo >= SEGUNDOS_POR_PONTO:
		_tempo -= SEGUNDOS_POR_PONTO
		recuperar(1)

## Recupera o Vigor extra de um ciclo de meditação
func descansar() -> void:
	recuperar(RECUPERACAO_POR_CICLO)
