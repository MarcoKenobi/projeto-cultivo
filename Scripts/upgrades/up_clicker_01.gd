class_name UpgradeClicker01
extends Upgrade
## Upgrade 01 - Aumenta a Energia Interna gerada no Clicker
## O nível, o custo e a compra vêm da base (upgrade.gd)

## Carrega os valores do Upgrade - Essa versão NÃO TEM nível máximo
## O nível é carregado da "data" pelo campo indicado em data_key
func _init() -> void:
	data_key = "up_clicker_01"
	## Título ou "Nome" do Upgrade (em tela aparece "Fortalecer Concentração")
	title = "Upgrade do Clicker"
	icon = preload("res://assets/Icons/brain.svg")
	effect = "+1 Energia Interna por treino / Nível"
	explanation = "Aumenta a Energia Interna gerada a cada clique de treino."
	flavor = "O segredo está na respiração. Pulmões fortes sustentam o punho por mais tempo."
	## Custo inicial
	base_cost = 5

## Energia gerada a cada clique de treino (1 + nível)
func power() -> int:
	return 1 + level
