class_name HandlerExploracao
extends Node
## Guarda o andamento da exploração dos campos e o resultado das coletas
##
## A exploração tem etapas. Cada etapa concluída zera a contagem e libera
## uma ação nova: 1ª etapa = coletar ervas, 2ª etapa = tomar água fresca
## ETAPA NOVA: adicione mais um número em METAS

## Explorações necessárias para concluir cada etapa
const METAS : Array[int] = [5, 10]

## Chances da coleta DEPOIS de estudar as ervas (os pesos são comparados entre si)
const CHANCES_COLETA : Dictionary = {
	"ervas_verdes": 35,
	"ervas_azuis": 35,
	"restos_ervas": 30,
}

## A Referência única desse Handler
static var ref : HandlerExploracao

## O Check único desse Handler
func _enter_tree() -> void:
	if not ref:
		ref = self
		return
	
	queue_free()

## Disparado quando uma etapa é concluída (1 = ervas, 2 = água)
signal descoberta(etapa : int)

## Retorna quantas explorações foram feitas na etapa atual
func exploracoes() -> int:
	return Jogo.ref.data.exploracoes

## Retorna quantas etapas já foram concluídas
func etapa() -> int:
	return Jogo.ref.data.etapa_exploracao

## Retorna se não há mais nada para descobrir
func concluida() -> bool:
	return etapa() >= METAS.size()

## Retorna a meta da etapa atual
func meta() -> int:
	return METAS[mini(etapa(), METAS.size() - 1)]

## Retorna se o campo de ervas já foi encontrado
func ervas_descobertas() -> bool:
	return etapa() >= 1

## Retorna se o riacho já foi encontrado
func agua_descoberta() -> bool:
	return etapa() >= 2

## Conta uma exploração completa. Retorna true se descobriu algo novo agora
func registrar_exploracao() -> bool:
	if concluida():
		return false
	
	Jogo.ref.data.exploracoes += 1
	if exploracoes() < meta():
		return false
	
	Jogo.ref.data.exploracoes = 0
	Jogo.ref.data.etapa_exploracao += 1
	descoberta.emit(etapa())
	return true

## Quantas ervas sem identificação ainda vale a pena colher
## O personagem só quer o que falta para terminar o estudo delas, assim
## nunca sobra erva sem uso no inventário
func ervas_que_faltam() -> int:
	var para_estudo : int = HandlerEstudo.NIVEL_MAXIMO - HandlerEstudo.ref.nivel("ervas")
	return maxi(0, para_estudo - HandlerInventario.ref.quantidade("ervas"))

## Itens que a coleta pode trazer agora, com o peso de cada um
## Itens sem espaço no inventário ficam de fora
func itens_possiveis() -> Dictionary:
	var chances : Dictionary = CHANCES_COLETA if HandlerEstudo.ref.completo("ervas") else {"ervas": 1}
	var possiveis : Dictionary = {}
	for item in chances:
		if item == "ervas" and ervas_que_faltam() <= 0:
			continue
		if not HandlerInventario.ref.cheio(item):
			possiveis[item] = chances[item]
	
	return possiveis

## Retorna se ainda há espaço para alguma coisa que a coleta traz
func pode_coletar() -> bool:
	return not itens_possiveis().is_empty()

## Faz uma coleta e guarda o item sorteado. Retorna o item ("" se não coube nada)
func coletar() -> String:
	var possiveis : Dictionary = itens_possiveis()
	var total : int = 0
	for item in possiveis:
		total += possiveis[item]
	
	if total <= 0:
		return ""
	
	var sorteio : int = randi_range(1, total)
	for item in possiveis:
		sorteio -= possiveis[item]
		if sorteio <= 0:
			HandlerInventario.ref.adicionar(item)
			return item
	
	return ""
