class_name HandlerReinos
extends Node
## Gerencia os Reinos de Cultivo e o Rompimento
## Romper gasta Energia Interna e multiplica para sempre o ganho de Treino e Meditação
## (a tribulação ainda NÃO foi criada: hoje o Rompimento sempre dá certo)
##
## PARA CRIAR OU BALANCEAR UM REINO: mexa apenas na lista REINOS abaixo
## - "nome": o que aparece em tela
## - "custo": Energia Interna para ALCANÇAR esse reino
## - "multiplicador": quanto o ganho é multiplicado nesse reino
## Reinos novos entram sempre no FINAL, pois Data guarda o número do reino

const REINOS : Array[Dictionary] = [
	{"nome": "Mortal", "custo": 0, "multiplicador": 1},
	{"nome": "Condensação de Energia Interna (Inicial)", "custo": 3000, "multiplicador": 2},
	{"nome": "Condensação de Energia Interna (Pico)", "custo": 40000, "multiplicador": 5},
	{"nome": "Estabelecimento de Fundação", "custo": 600000, "multiplicador": 25},
	{"nome": "Formação de Núcleo", "custo": 10000000, "multiplicador": 150},
]

## A Referência única desse Handler
static var ref : HandlerReinos

## O Check único desse Handler
func _enter_tree() -> void:
	if not ref:
		ref = self
		return
	
	queue_free()

## Disparado quando o personagem rompe para um novo reino
signal reino_rompido(reino : int)

## Retorna o número do reino atual (0 = Mortal)
func reino() -> int:
	return Jogo.ref.data.reino

## Retorna o nome do reino atual
func nome() -> String:
	return REINOS[reino()]["nome"]

## Retorna o multiplicador do reino atual
func multiplicador() -> int:
	return REINOS[reino()]["multiplicador"]

## Retorna se já está no último reino da lista
func no_ultimo_reino() -> bool:
	return reino() >= REINOS.size() - 1

## Retorna o custo para alcançar o próximo reino (0 se não houver próximo)
func custo_rompimento() -> int:
	if no_ultimo_reino():
		return 0
	
	return REINOS[reino() + 1]["custo"]

## Retorna se o jogador pode romper agora
func pode_romper() -> bool:
	return not no_ultimo_reino() and HandlerInterna.ref.interna() >= custo_rompimento()

## Tenta romper: gasta a energia e sobe um reino
func romper() -> void:
	if no_ultimo_reino():
		return
	
	if HandlerInterna.ref.consumir_interna(custo_rompimento()) == OK:
		Jogo.ref.data.reino += 1
		reino_rompido.emit(reino())
