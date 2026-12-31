class_name UpgradeGerador01
extends Upgrade
## Aumenta a Energia Interna gerada na Meditação
## O nível, o custo e a compra vêm da base (upgrade.gd)

## Carrega os valores do Upgrade - Sem nível máximo
func _init() -> void:
	data_key = "up_gerador_01"
	categoria = "Meditação"
	title = "Respiração da Tartaruga"
	icon = preload("res://assets/Icons/turtle.svg")
	effect = "+1 Energia Interna por meditação / Nível"
	explanation = "Aumenta a Energia Interna gerada a cada ciclo de meditação."
	flavor = "Os anciãos dizem que a tartaruga vive mil anos porque nunca tem pressa de respirar."
	base_cost = 15
	growth = 1.6

## O quanto a habilidade rende agora na Meditação
func analise() -> String:
	return Ganhos.analise_habilidade_meditacao(level)

## Energia gerada a cada ciclo de meditação (1 + nível)
func power() -> int:
	return 1 + level
