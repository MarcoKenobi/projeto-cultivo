class_name UpgradeGerador02
extends Upgrade
## Acelera a Meditação
## O nível, o custo e a compra vêm da base (upgrade.gd)

## Carrega os valores do Upgrade
func _init() -> void:
	data_key = "up_gerador_02"
	categoria = "Meditação"
	title = "Circulação dos Meridianos"
	icon = preload("res://assets/Icons/wind.svg")
	effect = "Ciclo de meditação 0.1 s mais curto / Nível"
	explanation = "Reduz o tempo de cada ciclo de meditação."
	flavor = "Quando os meridianos se abrem, o Qi deixa de gotejar e passa a correr como um rio."
	custos = [30, 45, 60, 80, 100]

## Segundos de um ciclo sem nenhum nível
const INTERVALO_BASE : float = 2.0
## Segundos a menos por nível
const REDUCAO_POR_NIVEL : float = 0.1

## Segundos entre cada ciclo de meditação
## Começa em 2.0s e chega a 1.5s no nível 5
func interval() -> float:
	return INTERVALO_BASE - REDUCAO_POR_NIVEL * level

## Mostra o tempo atual do ciclo, em verde quando já está reduzido
func analise() -> String:
	var texto : String = "Ciclo atual: %.1f s" % interval()
	return Ganhos.bonus(texto) if level > 0 else texto
