class_name HandlerCorpo
extends Node
## Gerencia a saúde de cada parte do corpo
## Base para as futuras barras de vida, tratamento, dano e morte
##
## Exemplos de uso:
##     HandlerCorpo.ref.ferir("cabeca", 10)
##     HandlerCorpo.ref.tratar("braco_esquerdo", 5)
## Os nomes das partes são os de "saude_corpo" em data.gd
## A morte do personagem ainda NÃO foi criada

## Vida máxima de cada parte
const VIDA_MAXIMA : int = 100

## A Referência única desse Handler
static var ref : HandlerCorpo

## O Check único desse Handler
func _enter_tree() -> void:
	if not ref:
		ref = self
		return
	
	queue_free()

## Disparado quando a vida de uma parte muda (as futuras barras vão ouvir)
signal saude_alterada(parte : String, vida : int)

## Retorna a vida atual de uma parte
func vida(parte : String) -> int:
	return Jogo.ref.data.saude_corpo[parte]

## Causa dano a uma parte (nunca abaixo de 0)
func ferir(parte : String, quantity : int) -> void:
	_definir_vida(parte, vida(parte) - quantity)

## Recupera a vida de uma parte (nunca acima do máximo)
func tratar(parte : String, quantity : int) -> void:
	_definir_vida(parte, vida(parte) + quantity)

## Único lugar que altera a vida: limita o valor e avisa quem estiver ouvindo
func _definir_vida(parte : String, valor : int) -> void:
	Jogo.ref.data.saude_corpo[parte] = clampi(valor, 0, VIDA_MAXIMA)
	saude_alterada.emit(parte, vida(parte))
