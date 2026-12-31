class_name UpgradeGerador02
extends Upgrade
## Acelera a Meditação (máximo de 5 níveis)
## O nível, o custo e a compra vêm da base (upgrade.gd)

## Carrega os valores do Upgrade
func _init() -> void:
	data_key = "up_gerador_02"
	categoria = "Meditação"
	title = "Circulação dos Meridianos"
	icon = preload("res://assets/Icons/wind.svg")
	effect = "Meditação 10% mais rápida / Nível"
	explanation = "Reduz o tempo de cada ciclo de meditação."
	flavor = "Quando os meridianos se abrem, o Qi deixa de gotejar e passa a correr como um rio."
	base_cost = 30
	growth = 2.0
	max_level = 5

## Segundos de um ciclo sem nenhum nível
const INTERVALO_BASE : float = 2.0
## Segundos a menos por nível (10% do intervalo base)
const REDUCAO_POR_NIVEL : float = 0.2

## Segundos entre cada ciclo de meditação
## Começa em 2.0s e chega a 1.0s no nível 5
func interval() -> float:
	return INTERVALO_BASE - REDUCAO_POR_NIVEL * level

## Mostra o tempo atual do ciclo, em verde quando já está reduzido
func analise() -> String:
	var texto : String = "Ciclo atual: %.1f s" % interval()
	return Ganhos.bonus(texto) if level > 0 else texto
