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
## Menor eficiência dos braços (0.1 = 10%), para o treino nunca parar de vez
const EFICIENCIA_MINIMA_BRACOS : float = 0.1
## Chance de se ferir em cada clique de treino (0.3 = 30%)
const CHANCE_FERIMENTO_TREINO : float = 0.3
## Dano mínimo e máximo de um ferimento de treino
const DANO_TREINO_MINIMO : int = 1
const DANO_TREINO_MAXIMO : int = 3
## A cada quantos ciclos de meditação a parte mais ferida recupera 1 ponto
## (use 0 para desligar a recuperação)
const CICLOS_POR_RECUPERACAO : int = 2

## Nome de cada parte em tela (a chave é a mesma de "saude_corpo" em data.gd)
const NOMES_PARTES : Dictionary = {
	"cabeca": "Cabeça",
	"torso": "Torso",
	"abdomen": "Abdômen",
	"braco_esquerdo": "Braço esquerdo",
	"braco_direito": "Braço direito",
	"perna_esquerda": "Perna esquerda",
	"perna_direita": "Perna direita",
}

## Ciclos de descanso contados até a próxima recuperação
var _ciclos_descanso : int = 0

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

## Retorna o quanto os braços rendem, pela média dos dois (1.0 = 100%)
## Usado pelo Treino: braços feridos geram menos energia
func eficiencia_bracos() -> float:
	var media : float = (vida("braco_esquerdo") + vida("braco_direito")) / (2.0 * VIDA_MAXIMA)
	return maxf(EFICIENCIA_MINIMA_BRACOS, media)

## Sorteia se o treino causou um ferimento em um dos braços
## Retorna {"parte": ..., "dano": ...} ou um dicionário vazio se nada aconteceu
func arriscar_treino() -> Dictionary:
	if randf() >= CHANCE_FERIMENTO_TREINO:
		return {}
	
	var parte : String = ["braco_esquerdo", "braco_direito"].pick_random()
	var dano : int = mini(randi_range(DANO_TREINO_MINIMO, DANO_TREINO_MAXIMO), vida(parte))
	if dano <= 0:
		return {}
	
	ferir(parte, dano)
	return {"parte": parte, "dano": dano}

## Chamado a cada ciclo de meditação: o descanso cura devagar a parte mais ferida
func descansar() -> void:
	if CICLOS_POR_RECUPERACAO <= 0:
		return
	
	_ciclos_descanso += 1
	if _ciclos_descanso < CICLOS_POR_RECUPERACAO:
		return
	
	_ciclos_descanso = 0
	var mais_ferida : String = ""
	var menor_vida : int = VIDA_MAXIMA
	for parte in NOMES_PARTES:
		if vida(parte) < menor_vida:
			menor_vida = vida(parte)
			mais_ferida = parte
	
	if not mais_ferida.is_empty():
		tratar(mais_ferida, 1)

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
