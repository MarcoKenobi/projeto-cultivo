class_name Progressao
extends RefCounted
## TODOS os números da progressão ficam aqui. Para balancear o jogo, mexa só neste arquivo
##
## "PC" no código = Progresso de Cultivo (em tela, sempre por extenso)
## Cada estágio (camada) tem:
## - "reino": número na lista REINOS
## - "nome" e "dica": o que aparece em tela
## - "capacidade": Energia Interna que o corpo contém sem vazar
## - "ganho": Energia Interna de um ciclo de meditação (use inteiros ou meios)
## - "pc": Progresso de Cultivo para completar a camada
## Data guarda o número do estágio: estágio novo entra sempre no FINAL

## Acelera (ou freia) toda a geração e o vazamento. 1.0 = normal; 5.0 serve para testar
const RITMO : float = 1.0
## Onde o jogo começa. O estágio 0 (Mortal) será o tutorial, ainda não criado
const ESTAGIO_INICIAL : int = 1
## Um clique de Treino rende o equivalente a tantos ciclos de meditação
const TREINO_EM_CICLOS : float = 2.0
## Acima da Capacidade, quanto a Meditação rende (0.5 = metade)
const MEDITACAO_ACIMA : float = 0.5
## Acima da Capacidade, quanto a energia gerada vale para o Progresso de Cultivo
const PC_ACIMA : float = 0.5
## Vazamento mínimo por segundo, em fração da Capacidade (0.001 = 0,1%)
const VAZAMENTO_MINIMO : float = 0.001

const REINOS : Array[String] = [
	"Mortal",
	"Refino de Energia Interna (Inicial)",
	"Refino de Energia Interna (Pico)",
	"Estabelecimento de Fundação",
	"Núcleo Dourado",
]

const ESTAGIOS : Array[Dictionary] = [
	{"reino": 0, "nome": "Corpo Comum", "capacidade": 20, "ganho": 1.0, "pc": 40,
		"dica": "Um corpo que ainda não conhece a Energia Interna.\n\"Antes do primeiro sopro, todos os corpos pesam o mesmo.\""},
	{"reino": 1, "nome": "Primeiro Sopro", "capacidade": 100, "ganho": 1.0, "pc": 200,
		"dica": "A energia da natureza entra pela primeira vez, e quase toda escapa.\n\"Quem nunca respirou de verdade se engasga com o próprio ar.\""},
	{"reino": 1, "nome": "Fluxo de Energia", "capacidade": 140, "ganho": 1.5, "pc": 280,
		"dica": "Nasce a primeira rota contínua de Energia Interna.\n\"Um fio d'água que não para já é um começo de rio.\""},
	{"reino": 1, "nome": "Meridianos Abertos", "capacidade": 180, "ganho": 2.0, "pc": 360,
		"dica": "Os meridianos principais se desobstruem, e a absorção melhora.\n\"Porta aberta não empurra ninguém para dentro, mas já não barra.\""},
	{"reino": 1, "nome": "Energia Assentada", "capacidade": 240, "ganho": 3.0, "pc": 480,
		"dica": "A energia para de oscilar e se assenta no corpo.\n\"A água só reflete a lua quando para de se debater.\""},
	{"reino": 2, "nome": "Energia Densa", "capacidade": 500, "ganho": 6.0, "pc": 1000,
		"dica": "A energia se torna densa, e o corpo passa a contê-la muito melhor.\n\"O que antes era névoa agora tem peso.\""},
	{"reino": 2, "nome": "Circulação Plena", "capacidade": 660, "ganho": 8.0, "pc": 1320,
		"dica": "A energia completa o primeiro grande ciclo pelo corpo.\n\"Todo caminho que volta ao início pode ser percorrido mil vezes.\""},
	{"reino": 2, "nome": "Pressão Interna", "capacidade": 900, "ganho": 11.0, "pc": 1800,
		"dica": "O corpo começa a ficar apertado para tanta energia.\n\"A semente sofre na casca pouco antes de brotar.\""},
	{"reino": 2, "nome": "À Beira da Barreira", "capacidade": 1200, "ganho": 15.0, "pc": 2400,
		"dica": "Algo dentro do corpo está prestes a mudar.\n\"Na véspera da tempestade até os pássaros se calam.\""},
	{"reino": 2, "nome": "Grande Completude", "capacidade": 1600, "ganho": 20.0, "pc": 3200,
		"dica": "O corpo está completo. Resta superar a Barreira para a Fundação.\n\"Uma taça cheia até a borda pede uma taça maior.\""},
	{"reino": 3, "nome": "Fundação Inicial", "capacidade": 3200, "ganho": 40.0, "pc": 6400,
		"dica": "A Energia Inata começa a se transformar em uma fundação.\n\"Ninguém ergue uma torre sobre a areia duas vezes.\""},
	{"reino": 3, "nome": "Fundação Firme", "capacidade": 4400, "ganho": 55.0, "pc": 8800,
		"dica": "A fundação se estabiliza e sustenta mais energia.\n\"O que é firme não precisa parecer grande.\""},
	{"reino": 3, "nome": "Fundação Plena", "capacidade": 6000, "ganho": 75.0, "pc": 12000,
		"dica": "A fundação está plena.\n\"A montanha não se apressa, e por isso chega tão alto.\""},
	{"reino": 3, "nome": "Fundação Perfeita", "capacidade": 8000, "ganho": 100.0, "pc": 16000,
		"dica": "Não há falhas na fundação. O Núcleo pode ser forjado.\n\"A perfeição de hoje é o chão de amanhã.\""},
	{"reino": 4, "nome": "Núcleo Formado", "capacidade": 16000, "ganho": 200.0, "pc": 32000,
		"dica": "A energia se condensa em um Núcleo.\n\"Um sol pequeno continua sendo um sol.\""},
	{"reino": 4, "nome": "Núcleo Estável", "capacidade": 22000, "ganho": 275.0, "pc": 44000,
		"dica": "O Núcleo se estabiliza.\n\"O centro que não treme move tudo ao redor.\""},
	{"reino": 4, "nome": "Núcleo Radiante", "capacidade": 30000, "ganho": 375.0, "pc": 60000,
		"dica": "O Núcleo irradia através do corpo.\n\"Há luzes que nem as paredes dos ossos escondem.\""},
	{"reino": 4, "nome": "Núcleo Pleno", "capacidade": 40000, "ganho": 500.0, "pc": 80000,
		"dica": "O limite deste caminho, por enquanto.\n\"Quem chega ao topo descobre que a montanha era só um degrau.\""},
]

## Arredonda um ganho para inteiro ou meio, nunca menor que 0.5
static func meio(valor : float) -> float:
	return maxf(0.5, snappedf(valor, 0.5))

## Quanto vaza por segundo com tanto de energia acima da Capacidade
## Cresce com o quadrado do excesso: com Capacidade 100, vaza 1 em 110, 4 em 120, 25 em 150
static func vazamento_por_segundo(excesso : float, capacidade : float) -> float:
	if excesso <= 0.0:
		return 0.0
	
	return maxf(capacidade * VAZAMENTO_MINIMO, excesso * excesso / capacidade) * RITMO
