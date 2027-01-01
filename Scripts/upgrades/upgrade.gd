class_name Upgrade
extends RefCounted
## Base de todos os Upgrades
## Reúne o que todo Upgrade tem em comum: nível, custo, compra e descrição.
## Cada Upgrade "estende" essa classe e só preenche os próprios valores.
##
## Para criar um novo Upgrade, siga o passo a passo no topo de
## res://Cenários/Telas/Upgrades/upgrades.gd

## Nome do campo em Data que guarda o nível (precisa ser igual ao de data.gd)
var data_key : String
## Título ou "Nome" do Upgrade
var title : String
## Ícone mostrado ao lado do Upgrade (arquivos em res://assets/Icons/)
var icon : Texture2D
## Efeito mostrado em tela
var effect : String
## Frase que explica a mecânica, primeira parte da dica do botão de compra
var explanation : String
## Texto de lore, mostrado ao passar o mouse no botão de compra
var flavor : String
## Custo de cada nível, em Energia Interna. O tamanho da lista é o nível máximo
## Um custo acima da Capacidade exige forçar o corpo além do limite
var custos : Array[int] = []
## Seção da tela de Habilidades onde o Upgrade aparece (ex: "Treino")
var categoria : String = "Geral"

## Nível máximo
var max_level : int:
	get:
		return custos.size()

## Nível do Upgrade - Não guarda cópia, sempre lê e salva direto em Data
## Assim todas as telas enxergam o mesmo nível
var level : int:
	get:
		return Jogo.ref.data.get(data_key)
	set(value):
		Jogo.ref.data.set(data_key, value)

## Retorna o custo do próximo nível (0 se já está no máximo)
func cost() -> int:
	return 0 if is_maxed() else custos[level]

## Retorna se o Upgrade chegou no nível máximo
func is_maxed() -> bool:
	return level >= custos.size()

## Retorna se o jogador pode ou não adquirir o Upgrade
func can_afford() -> bool:
	return not is_maxed() and HandlerInterna.ref.interna() >= cost()

## Tenta comprar um nível
## O HandlerInterna só desconta a energia se houver o suficiente (retorna OK)
func buy() -> void:
	if is_maxed():
		return
	
	if HandlerInterna.ref.consumir_interna(cost()) == OK:
		level += 1

## Linha extra da tela de Habilidades: o quanto ela rende agora, já com
## bônus e penalidades. Cada Upgrade escreve a sua (aceita BBCode)
func analise() -> String:
	return ""

## Retorna na Descrição contendo Efeitos e Custos (e o Nível atual)
func description() -> String:
	var cost_text : String = "MÁXIMO" if is_maxed() else str(cost())
	return "Efeito: %s\nNível: %s\nCusto: %s" % [effect, level, cost_text]
