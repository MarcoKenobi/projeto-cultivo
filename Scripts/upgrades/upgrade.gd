class_name Upgrade
extends RefCounted
## Base de todos os Upgrades
## Reúne o que todo Upgrade tem em comum: nível, custo, compra e descrição.
## Cada Upgrade "estende" essa classe e só preenche os próprios valores.
##
## Para criar um novo Upgrade:
## 1. Crie um script com "extends Upgrade" e preencha os valores em _init()
## 2. Adicione em data.gd um campo com o mesmo nome de "data_key"
## 3. Inclua o Upgrade na lista "upgrades" em teste_upgrades.gd
## 4. Use o efeito dele onde for preciso (ex: power() no Clicker)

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
## Custo inicial
var base_cost : int = 5
## Quanto o custo multiplica a cada nível
var growth : float = 1.5
## Nível máximo (-1 = sem limite)
var max_level : int = -1

## Nível do Upgrade - Não guarda cópia, sempre lê e salva direto em Data
## Assim todas as telas enxergam o mesmo nível
var level : int:
	get:
		return Jogo.ref.data.get(data_key)
	set(value):
		Jogo.ref.data.set(data_key, value)

## Retorna custo atual - Baseado em nivel e custo inicial
## Fórmula: custo inicial x (growth elevado ao nível)
func cost() -> int:
	return int(base_cost * pow(growth, level))

## Retorna se o Upgrade chegou no nível máximo
func is_maxed() -> bool:
	return max_level >= 0 and level >= max_level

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

## Retorna na Descrição contendo Efeitos e Custos (e o Nível atual)
func description() -> String:
	var cost_text : String = "MÁXIMO" if is_maxed() else str(cost())
	return "Efeito: %s\nNível: %s\nCusto: %s" % [effect, level, cost_text]
