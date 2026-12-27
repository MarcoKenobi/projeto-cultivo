class_name UpgradeGerador02
extends Upgrade
## Acelera a Meditação (máximo de 5 níveis)
## O nível, o custo e a compra vêm da base (upgrade.gd)

## Carrega os valores do Upgrade
func _init() -> void:
	data_key = "up_gerador_02"
	title = "Circulação dos Meridianos"
	icon = preload("res://assets/Icons/wind.svg")
	effect = "Meditação 10% mais rápida / Nível"
	explanation = "Reduz o tempo de cada ciclo de meditação."
	flavor = "Quando os meridianos se abrem, o Qi deixa de gotejar e passa a correr como um rio."
	base_cost = 30
	growth = 2.0
	max_level = 5

## Segundos entre cada ciclo de meditação
## Começa em 1.0s e chega a 0.5s no nível 5
func interval() -> float:
	return 1.0 - 0.1 * level
