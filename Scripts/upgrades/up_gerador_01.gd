class_name UpgradeGerador01
extends Upgrade
## Aumenta a Energia Interna gerada na Meditação
## O nível, o custo e a compra vêm da base (upgrade.gd)
## A conta do ganho fica em Scripts/calculos/ganhos.gd

## Quanto cada nível soma ao ganho da Meditação (0.25 = 25% da base)
const BONUS_POR_NIVEL : float = 0.25
## Custo de cada nível em fração da Capacidade da camada que o libera
const FRACAO_DO_CUSTO : float = 1.2

func _init() -> void:
	data_key = "up_gerador_01"
	categoria = "Meditação"
	title = "Respiração da Tartaruga"
	icon = preload("res://assets/Icons/turtle.svg")
	effect = "+25% de Energia Interna por meditação / Nível"
	explanation = "Aumenta a Energia Interna gerada a cada ciclo de meditação."
	flavor = "Os anciãos dizem que a tartaruga vive mil anos porque nunca tem pressa de respirar."
	custos = custos_por_camada(FRACAO_DO_CUSTO)

## Cada camada libera mais um nível
func liberados() -> int:
	return clampi(HandlerReinos.ref.estagio(), 0, custos.size())

## O quanto a habilidade rende agora na Meditação
func analise() -> String:
	return Ganhos.analise_habilidade_meditacao(level)
