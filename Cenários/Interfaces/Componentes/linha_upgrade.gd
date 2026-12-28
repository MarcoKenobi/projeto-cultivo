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
@onready var icone : TextureRect = $Caixa/Margem/Conteudo/Icone
@onready var titulo : Label = $Caixa/Margem/Conteudo/Info/Textos/Titulo
@onready var descricao : RichTextLabel = $Caixa/Margem/Conteudo/Info/Textos/Descricao
@onready var botao : Button = $Caixa/Margem/Conteudo/BotaoComprar

## Cria o Upgrade, liga o botão e os Signals de energia
func _ready() -> void:
	upgrade = upgrade_script.new()
	botao.pressed.connect(_on_comprar)
	HandlerInterna.ref.interna_cultivada.connect(atualizar)
	HandlerInterna.ref.interna_consumida.connect(atualizar)
	## O rendimento mostrado muda ao romper de reino ou ferir/curar o corpo
	HandlerReinos.ref.reino_rompido.connect(atualizar)
	HandlerCorpo.ref.saude_alterada.connect(atualizar.unbind(2))
	atualizar()

## Atualiza textos e botão
## O botão fica desabilitado quando não dá para comprar
func atualizar(_quantity : int = -1) -> void:
	icone.texture = upgrade.icon
	titulo.text = upgrade.title
	descricao.text = "%s\n%s" % [upgrade.description(), upgrade.analise()]
	
	botao.text = "Máximo" if upgrade.is_maxed() else "Adquirir"
	botao.icon = ICONE_MAXIMO if upgrade.is_maxed() else ICONE_ADQUIRIR
	botao.disabled = not upgrade.can_afford()
	## Dica: explicação + lore entre aspas (padrão de dica.gd)
	botao.tooltip_text = "%s\n\"%s\"" % [upgrade.explanation, upgrade.flavor]

## Compra o Upgrade e atualiza a linha
func _on_comprar() -> void:
	upgrade.buy()
	atualizar()
