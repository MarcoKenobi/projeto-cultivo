class_name UpgradeClicker01
extends Upgrade
## Upgrade 01 - Aumenta a Energia Interna gerada no Clicker
## O nível, o custo e a compra vêm da base (upgrade.gd)
## A conta do ganho fica em Scripts/calculos/ganhos.gd

## Quanto cada nível soma ao ganho do Treino (0.25 = 25% da base)
const BONUS_POR_NIVEL : float = 0.25
## Custo de cada nível em fração da Capacidade da camada que o libera
const FRACAO_DO_CUSTO : float = 0.8

## Carrega os valores do Upgrade
## O nível é carregado da "data" pelo campo indicado em data_key
func _init() -> void:
	data_key = "up_clicker_01"
	categoria = "Treino"
	## Título ou "Nome" do Upgrade, mostrado em tela
	title = "Fortalecer Concentração"
	icon = preload("res://assets/Icons/brain.svg")
	effect = "+25% de Energia Interna por treino / Nível"
	explanation = "Aumenta a Energia Interna gerada a cada clique de treino."
	flavor = "O segredo está na respiração. Pulmões fortes sustentam o punho por mais tempo."
	custos = custos_por_camada(FRACAO_DO_CUSTO)

## Cada camada libera mais um nível
func liberados() -> int:
	return clampi(HandlerReinos.ref.estagio(), 0, custos.size())

## O quanto a habilidade rende agora no Treino
func analise() -> String:
	return Ganhos.analise_habilidade_treino(level)
