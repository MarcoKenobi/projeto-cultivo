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
##
## DURABILIDADE:
## - potencial: o limite de Energia Inata (nascimento), igual para todas as partes
## - limite(parte): o quanto a parte aguenta hoje = potencial x teto da parte (%)
## Reduzir a Energia Inata reduz o limite de todas as partes, sozinho

## Menor eficiência dos braços (0.1 = 10%), para o treino nunca parar de vez
const EFICIENCIA_MINIMA_BRACOS : float = 0.1
## Quanto um braço inutilizado (vida 0) ainda derruba a eficiência, além da média
## Ex: um braço em 0 e o outro em 100 = 0.5 x 0.6 = 30% de eficiência
const FATOR_BRACO_INUTILIZADO : float = 0.6
## Chance de se ferir em cada clique de treino (0.2 = 20%)
const CHANCE_FERIMENTO_TREINO : float = 0.2
## Dano total de um ferimento de treino, repartido ao acaso entre os dois braços
const DANO_TREINO_MINIMO : int = 1
const DANO_TREINO_MAXIMO : int = 3
## A cada quantos ciclos de meditação a parte mais ferida recupera 1 ponto
## (use 0 para desligar a recuperação)
const CICLOS_POR_RECUPERACAO : int = 4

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
## Disparado a cada dano sofrido. "anotar" diz se o LOG deve registrá-lo
## (false quando quem causou o dano já escreve a própria frase)
signal dano_sofrido(parte : String, quantidade : int, anotar : bool)

## Retorna o potencial de uma parte (limite de Energia Inata do personagem)
func potencial() -> int:
	return Jogo.ref.data.energia_inata_limite

## Retorna a durabilidade máxima que a parte aguenta hoje
func limite(parte : String) -> int:
	return roundi(potencial() * Jogo.ref.data.teto_corpo[parte] / 100.0)

## Retorna a vida atual de uma parte (nunca acima do limite)
func vida(parte : String) -> int:
	return mini(Jogo.ref.data.saude_corpo[parte], limite(parte))

## Retorna se a parte está abaixo do seu limite
func ferida(parte : String) -> bool:
	return vida(parte) < limite(parte)

## Retorna o quanto os braços rendem, pela média dos dois (1.0 = 100%)
## Cada braço conta em relação ao próprio limite: braço sem ferimentos = 100%
## Um braço zerado não pode ser usado, e pesa mais do que a metade
## Usado pelo Treino: braços feridos geram menos energia
func eficiencia_bracos() -> float:
	var esquerdo : float = vida("braco_esquerdo") / float(maxi(1, limite("braco_esquerdo")))
	var direito : float = vida("braco_direito") / float(maxi(1, limite("braco_direito")))
	var media : float = (esquerdo + direito) / 2.0
	if not bracos_inutilizados().is_empty():
		media *= FATOR_BRACO_INUTILIZADO
	
	return maxf(EFICIENCIA_MINIMA_BRACOS, media)

## Lista os braços com vida 0
func bracos_inutilizados() -> PackedStringArray:
	var lista : PackedStringArray = PackedStringArray()
	for parte in ["braco_esquerdo", "braco_direito"]:
		if vida(parte) <= 0:
			lista.append(parte)
	
	return lista

## Sorteia se o treino causou um ferimento nos braços
## O dano é repartido ao acaso: tudo em um braço, ou desigual entre os dois
## Retorna {parte: dano sofrido}, ou um dicionário vazio se nada aconteceu
func arriscar_treino() -> Dictionary:
	var sofrido : Dictionary = {}
	if randf() >= CHANCE_FERIMENTO_TREINO:
		return sofrido
	
	var total : int = randi_range(DANO_TREINO_MINIMO, DANO_TREINO_MAXIMO)
	var esquerdo : int = randi_range(0, total)
	var partes : Dictionary = {"braco_esquerdo": esquerdo, "braco_direito": total - esquerdo}
	
	for parte in partes:
		var dano : int = mini(partes[parte], vida(parte))
		if dano > 0:
			ferir(parte, dano)
			sofrido[parte] = dano
	
	return sofrido

## Chamado a cada ciclo de meditação: o descanso cura devagar a parte mais ferida
func descansar() -> void:
	## Meditar também expurga a toxicidade, bem devagar
	HandlerToxicidade.ref.descansar()
	
	if CICLOS_POR_RECUPERACAO <= 0:
		return
	
	_ciclos_descanso += 1
	if _ciclos_descanso < CICLOS_POR_RECUPERACAO:
		return
	
	_ciclos_descanso = 0
	var mais_ferida : String = ""
	var menor_proporcao : float = 1.0
	for parte in NOMES_PARTES:
		var proporcao : float = vida(parte) / float(maxi(1, limite(parte)))
		if proporcao < menor_proporcao:
			menor_proporcao = proporcao
			mais_ferida = parte
	
	if not mais_ferida.is_empty():
		tratar(mais_ferida, 1)

## Causa dano a uma parte (nunca abaixo de 0). Retorna o dano realmente sofrido
func ferir(parte : String, quantity : int, anotar : bool = true) -> int:
	var antes : int = vida(parte)
	_definir_vida(parte, antes - quantity)
	var sofrido : int = antes - vida(parte)
	if sofrido > 0:
		dano_sofrido.emit(parte, sofrido, anotar)
	
	return sofrido

## Recupera a vida de uma parte (nunca acima do limite)
func tratar(parte : String, quantity : int) -> void:
	_definir_vida(parte, vida(parte) + quantity)

## Único lugar que altera a vida: limita o valor e avisa quem estiver ouvindo
func _definir_vida(parte : String, valor : int) -> void:
	Jogo.ref.data.saude_corpo[parte] = clampi(valor, 0, limite(parte))
	saude_alterada.emit(parte, vida(parte))
