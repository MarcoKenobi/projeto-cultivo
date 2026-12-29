class_name HandlerInventario
extends Node
## Gerencia os itens que o personagem carrega (cada um tem um máximo)
##
## ITEM NOVO: basta adicionar uma entrada em ITENS abaixo
## - "nome": o que aparece em tela
## - "maximo": quanto se pode carregar
## - "icone": imagem do item
## - "dica": texto do tooltip (padrão de dica.gd)
## - "dica_estudada" (opcional): tooltip depois de estudar o item por completo
## - "estudavel" (opcional): false = ainda não aparece no Estudo
## O Inventário e o Estudo passam a mostrar o item sozinhos

const ICONE_ERVA : Texture2D = preload("res://assets/Icons/sprout.svg")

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
		"dica": "Um verde discreto no caule e na seiva, que só olhos treinados percebem.\n\"De longe são todas iguais. De perto também, para quem não aprendeu a olhar.\"",
	},
	"ervas_azuis": {
		"nome": "Ervas azuis",
		"maximo": 10,
		"icone": ICONE_ERVA,
		"dica": "Um azul quase invisível no caule e na seiva, que só olhos treinados percebem.\n\"O céu também se esconde dentro das coisas pequenas.\"",
	},
	"restos_ervas": {
		"nome": "Restos de ervas",
		"maximo": 10,
		"icone": ICONE_ERVA,
		"dica": "Folhas que não são verdes nem azuis. Por enquanto você não vê interesse nelas.\n\"O que um coletor joga fora, um alquimista às vezes recolhe.\"",
	},
	"carcaca_buggo": {
		"nome": "Carcaça de Buggo",
		"maximo": 10,
		"icone": preload("res://assets/Icons/bug.svg"),
		"estudavel": false,
		"dica": "O que sobrou de um Buggo que você venceu no corpo a corpo. Para uma pessoa comum, é um símbolo de vitória. Você ainda não sabe o que fazer com ela.\n\"Quem sobrevive ao primeiro inimigo nunca mais olha o mato do mesmo jeito.\"",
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
