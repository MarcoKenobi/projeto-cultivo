class_name UpgradeClicker01
extends Upgrade
## Upgrade 01 - Aumenta a Energia Interna gerada no Clicker
## O nível, o custo e a compra vêm da base (upgrade.gd)

## Carrega os valores do Upgrade - Essa versão NÃO TEM nível máximo
## O nível é carregado da "data" pelo campo indicado em data_key
func _init() -> void:
	data_key = "up_clicker_01"
	categoria = "Treino"
	## Título ou "Nome" do Upgrade, mostrado em tela
	title = "Fortalecer Concentração"
	icon = preload("res://assets/Icons/brain.svg")
	effect = "+1 Energia Interna por treino / Nível"
	explanation = "Aumenta a Energia Interna gerada a cada clique de treino."
	flavor = "O segredo está na respiração. Pulmões fortes sustentam o punho por mais tempo."
	## Custo inicial
	base_cost = 5

## Energia de um clique sem nenhum nível (antes de bônus e penalidades)
const GANHO_BASE : int = 2

## Energia gerada a cada clique de treino (base + nível)
## Reino e ferimentos são aplicados em Scripts/calculos/ganhos.gd
func power() -> int:
	return GANHO_BASE + level

## O quanto a habilidade rende agora no Treino
func analise() -> String:
	return Ganhos.analise_habilidade_treino(level)
