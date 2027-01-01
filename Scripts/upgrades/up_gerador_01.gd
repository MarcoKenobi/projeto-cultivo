class_name UpgradeGerador01
extends Upgrade
## Aumenta a Energia Interna gerada na Meditação
## O nível, o custo e a compra vêm da base (upgrade.gd)
## A conta do ganho fica em Scripts/calculos/ganhos.gd

## Quanto cada nível soma ao ganho da Meditação (0.5 = 50% da base)
const BONUS_POR_NIVEL : float = 0.5

func _init() -> void:
	data_key = "up_gerador_01"
	categoria = "Meditação"
	title = "Respiração da Tartaruga"
	icon = preload("res://assets/Icons/turtle.svg")
	effect = "+50% de Energia Interna por meditação / Nível"
	explanation = "Aumenta a Energia Interna gerada a cada ciclo de meditação."
	flavor = "Os anciãos dizem que a tartaruga vive mil anos porque nunca tem pressa de respirar."
	custos = [60, 120]

## O quanto a habilidade rende agora na Meditação
func analise() -> String:
	return Ganhos.analise_habilidade_meditacao(level)
