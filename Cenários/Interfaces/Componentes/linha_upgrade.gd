class_name LinhaUpgrade
extends MarginContainer
## Uma linha da tela de Habilidades: mostra e vende UM Upgrade
##
## Qual Upgrade aparece é escolhido no Inspetor, em "Upgrade Script"
## (arquivos em res://Scripts/upgrades/)
## No editor todas as linhas parecem iguais: os textos são preenchidos ao rodar
##
## O visual de todas as linhas é editado em linha_upgrade.tscn

## Script do Upgrade mostrado nesta linha
@export var upgrade_script : Script

## Ícones do botão de compra: seta para adquirir, visto para nível máximo
const ICONE_ADQUIRIR : Texture2D = preload("res://assets/Icons/arrow-up.svg")
const ICONE_MAXIMO : Texture2D = preload("res://assets/Icons/check.svg")

## Upgrade criado a partir do script escolhido
var upgrade : Upgrade

## Partes da linha
@onready var icone : TextureRect = $Caixa/Margem/Conteudo/Topo/Icone
@onready var titulo : Label = $Caixa/Margem/Conteudo/Topo/Titulo
@onready var nivel : Label = $Caixa/Margem/Conteudo/Topo/Nivel
@onready var descricao : RichTextLabel = $Caixa/Margem/Conteudo/Descricao
@onready var custo : Label = $Caixa/Margem/Conteudo/Rodape/Custo
@onready var botao : Button = $Caixa/Margem/Conteudo/Rodape/BotaoComprar

## Cria o Upgrade, liga o botão e os Signals de energia
func _ready() -> void:
	upgrade = upgrade_script.new()
	botao.pressed.connect(_on_comprar)
	HandlerInterna.ref.interna_cultivada.connect(atualizar)
	HandlerInterna.ref.interna_consumida.connect(atualizar)
	HandlerInterna.ref.interna_vazou.connect(atualizar)
	## O rendimento mostrado muda ao avançar de camada ou ferir/curar o corpo
	HandlerReinos.ref.estagio_alterado.connect(atualizar.unbind(1))
	HandlerCorpo.ref.saude_alterada.connect(atualizar.unbind(2))
	HandlerToxicidade.ref.toxicidade_alterada.connect(atualizar)
	atualizar()

## Atualiza textos e botão
## O botão fica desabilitado quando não dá para comprar
func atualizar(_quantity : int = -1) -> void:
	icone.texture = upgrade.icon
	titulo.text = upgrade.title
	descricao.text = "%s\n%s" % [upgrade.effect, upgrade.analise()]
	nivel.text = "Nv. %s / %s" % [upgrade.level, upgrade.liberados()]
	var rotulo_custo : String = "Custo: %s de Energia Interna" % upgrade.cost()
	var rotulo_botao : String = "Adquirir"
	if upgrade.bloqueado():
		rotulo_custo = "Avance uma camada para liberar"
		rotulo_botao = "Bloqueado"
	elif upgrade.is_maxed():
		rotulo_custo = "Nível máximo"
		rotulo_botao = "Máximo"
	custo.text = rotulo_custo
	custo.modulate.a = 1.0 if upgrade.can_afford() else 0.6
	
	botao.text = rotulo_botao
	botao.icon = ICONE_MAXIMO if rotulo_botao == "Máximo" else ICONE_ADQUIRIR
	botao.disabled = not upgrade.can_afford()
	## Dica: explicação + lore entre aspas (padrão de dica.gd)
	botao.tooltip_text = "%s\n\"%s\"" % [upgrade.explanation, upgrade.flavor]

## Compra o Upgrade e atualiza a linha
func _on_comprar() -> void:
	upgrade.buy()
	atualizar()
