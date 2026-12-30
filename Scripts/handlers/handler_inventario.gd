class_name HandlerInventario
extends Node
## Gerencia os itens que o personagem carrega (cada um tem um máximo)
##
## ITEM NOVO: basta adicionar uma entrada em ITENS abaixo
## - "nome": o que aparece em tela
## - "maximo": quanto se pode carregar
## - "icone": imagem do item
## - "cor" (opcional): pinta o ícone, que é branco; sem ela continua branco
## - "dica": texto do tooltip (padrão de dica.gd)
## - "dica_estudada" (opcional): tooltip depois de estudar o item por completo
## - "estudavel" (opcional): false = ainda não aparece no Analisar
## - "tags" (opcional): rótulos mostrados no tooltip, ex: "Consumível"
## - "toxicidade" (todo "Consumível"): % somada ao usar; 0 não aparece em tela
## Nomes que ainda vão mudar (ex: "Erva verde") só precisam mudar aqui;
## as chaves ("emplasto", "cha"...) ficam como estão
## O Inventário e o Analisar passam a mostrar o item sozinhos

const ICONE_ERVA : Texture2D = preload("res://assets/Icons/sprout.svg")
const TAG_CONSUMIVEL : String = "Consumível"

const ITENS : Dictionary = {
	"ervas": {
		"nome": "Ervas medicinais (?)",
		"maximo": 10,
		"icone": ICONE_ERVA,
		"dica": "Parecem com as ervas que as pessoas chamam de medicinais, mas você não tem certeza. Pode ser só um punhado de mato, por isso não vale carregar mais do que 10.\n\"Nem toda folha amarga é remédio.\"",
		"dica_estudada": "Um punhado colhido antes de você aprender a reparar nos caules e na seiva.\n\"Antes eu via apenas folhas.\"",
	},
	"ervas_verdes": {
		"nome": "Ervas verdes",
		"maximo": 10,
		"icone": ICONE_ERVA,
		"cor": Color(0.62, 0.82, 0.55),
		"dica": "Um verde discreto no caule e na seiva, que só olhos treinados percebem.\n\"De longe são todas iguais. De perto também, para quem não aprendeu a olhar.\"",
	},
	"ervas_azuis": {
		"nome": "Ervas azuis",
		"maximo": 10,
		"icone": ICONE_ERVA,
		"cor": Color(0.55, 0.74, 0.92),
		"dica": "Um azul quase invisível no caule e na seiva, que só olhos treinados percebem.\n\"O céu também se esconde dentro das coisas pequenas.\"",
	},
	"restos_ervas": {
		"nome": "Restos de ervas",
		"maximo": 10,
		"icone": ICONE_ERVA,
		"dica": "Folhas que não são verdes nem azuis. Por enquanto você não vê interesse nelas.\n\"O que um coletor joga fora, um alquimista às vezes recolhe.\"",
	},
	"emplasto": {
		"nome": "Emplasto de Erva verde",
		"maximo": 10,
		"icone": preload("res://assets/Icons/bandage.svg"),
		"estudavel": false,
		"tags": [TAG_CONSUMIVEL],
		"toxicidade": 0,
		"dica": "Erva verde amassada em uma atadura. Aplicado em uma parte ferida (em Corpo e Saúde), recupera 10 de vida ao longo de 15 segundos.\n\"Aperte com cuidado. O remédio precisa de tempo para conversar com a carne.\"",
	},
	"cha": {
		"nome": "Chá de Erva verde",
		"maximo": 10,
		"icone": preload("res://assets/Icons/coffee.svg"),
		"estudavel": false,
		"tags": [TAG_CONSUMIVEL],
		"toxicidade": 0,
		"dica": "Uma infusão simples e caseira. Recupera 10 de vida em 5 segundos, em partes ao acaso, com preferência pelas mais feridas.\n\"O chá não pergunta onde dói, mas costuma adivinhar.\"",
	},
	"carcaca_buggo": {
		"nome": "Carcaça de Buggo",
		"maximo": 10,
		"icone": preload("res://assets/Icons/bug.svg"),
		"estudavel": false,
		"dica": "O que sobrou de um Buggo (um Besouro-Couraça, diriam os mais sábios) que você venceu no corpo a corpo. Para uma pessoa comum, é um símbolo de vitória. Você ainda não sabe o que fazer com ela.\n\"Quem sobrevive ao primeiro inimigo nunca mais olha o mato do mesmo jeito.\"",
	},
}

## A Referência única desse Handler
static var ref : HandlerInventario

## O Check único desse Handler
func _enter_tree() -> void:
	if not ref:
		ref = self
		return
	
	queue_free()

## Disparado quando a quantidade de um item muda
signal inventario_alterado(item : String)

## Retorna se o item já pode ser estudado
func estudavel(item : String) -> bool:
	return ITENS[item].get("estudavel", true)

## Retorna quanto de toxicidade o item soma ao ser usado
func toxicidade(item : String) -> int:
	return ITENS[item].get("toxicidade", 0)

## Texto do tooltip do item, com as tags e a toxicidade (só se for maior que 0)
func dica(item : String) -> String:
	var dados : Dictionary = ITENS[item]
	var texto : String = dados["dica"]
	if HandlerEstudo.ref.completo(item) and dados.has("dica_estudada"):
		texto = dados["dica_estudada"]
	
	var rotulos : PackedStringArray = PackedStringArray()
	for tag in dados.get("tags", []):
		rotulos.append(tag)
	if toxicidade(item) > 0:
		rotulos.append("Toxicidade: %s%%" % toxicidade(item))
	if rotulos.is_empty():
		return texto
	
	## Os rótulos vão no fim, marcados para dica.gd mostrá-los à parte
	return texto + "\n" + Dica.MARCA_ROTULO + "  •  ".join(rotulos)

## Retorna a cor do ícone do item (branco = sem pintura)
func cor(item : String) -> Color:
	return ITENS[item].get("cor", Color.WHITE)

## Retorna o nome do item
func nome(item : String) -> String:
	return ITENS[item]["nome"]

## Retorna quanto o personagem carrega de um item
func quantidade(item : String) -> int:
	return Jogo.ref.data.inventario.get(item, 0)

## Retorna o máximo que se pode carregar de um item
func maximo(item : String) -> int:
	return ITENS[item]["maximo"]

## Retorna se não cabe mais desse item
func cheio(item : String) -> bool:
	return quantidade(item) >= maximo(item)

## Guarda um item (FAILED se já estiver cheio)
func adicionar(item : String, quantity : int = 1) -> Error:
	if cheio(item):
		return Error.FAILED
	
	Jogo.ref.data.inventario[item] = mini(quantidade(item) + quantity, maximo(item))
	inventario_alterado.emit(item)
	
	return Error.OK

## Gasta um item (FAILED se não houver o bastante)
func remover(item : String, quantity : int = 1) -> Error:
	if quantity > quantidade(item):
		return Error.FAILED
	
	Jogo.ref.data.inventario[item] = quantidade(item) - quantity
	inventario_alterado.emit(item)
	
	return Error.OK
