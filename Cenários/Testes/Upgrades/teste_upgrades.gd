class_name TesteUpgrades
extends Control
## Teste de uma View que mostra os Upgrades

##Referência para Interface do Usuário
@export var user_interface : TesteInterface
## Referência para Visão/Views na navegação
@export var view: TesteInterface.Views

## Lista de Upgrades mostrados - adicione novos aqui
var upgrades : Array[Upgrade] = []
## Uma linha na tela para cada Upgrade (mesma ordem da lista)
var rows : Array[Control] = []

## Ícones do botão de compra: seta para adquirir, visto para nível máximo
## (para trocar, mude o caminho do arquivo aqui)
## O ícone ao lado de cada Upgrade é o "icon" no script do próprio Upgrade
const ICONE_ADQUIRIR : Texture2D = preload("res://assets/Icons/arrow-up.svg")
const ICONE_MAXIMO : Texture2D = preload("res://assets/Icons/check.svg")

## Atualiza a visibilidade ao inicia e Faz pedido da Navegação
## Também cria os Upgrades, monta as linhas e liga os Signals de energia
func _ready() -> void:
	
	## EX: NENHUM visível primeiro - é só trocar pra true
	visible = false
	
	user_interface.Pedido_Navegador.connect(_on_Pedido_Navegador)
	
	upgrades = [UpgradeClicker01.new(), UpgradeGerador01.new(), UpgradeGerador02.new()]
	_criar_linhas()
	
	HandlerInterna.ref.interna_cultivada.connect(atualizar)
	HandlerInterna.ref.interna_consumida.connect(atualizar)
	atualizar()

## Usa a linha montada no editor como modelo para todos os Upgrades
## A linha "MarginContainer2" é duplicada (duplicate) para cada Upgrade extra,
## então mudar o visual dela no editor muda todas as linhas
## O "bind" faz cada botão saber qual Upgrade deve comprar
func _criar_linhas() -> void:
	var modelo : Control = $MarginContainer/VBoxContainer/MarginContainer2
	
	for i in upgrades.size():
		var row : Control = modelo
		if i > 0:
			row = modelo.duplicate()
			modelo.get_parent().add_child(row)
		
		rows.append(row)
		row.get_node("Upgrade01").custom_minimum_size.y = 150
		_botao(row).pressed.connect(_on_comprar.bind(upgrades[i]))

## Botão de compra de uma linha
func _botao(row : Control) -> Button:
	return row.get_node("Upgrade01/MarginContainer/HBoxContainer/BotãoCompra1")

## Atualiza textos e botões de todos os Upgrades
## Chamada sempre que a energia muda (Signals do HandlerInterna) e após compras
## O botão fica desabilitado quando não dá para comprar
func atualizar(_quantity : int = -1) -> void:
	for i in upgrades.size():
		var upgrade : Upgrade = upgrades[i]
		var info : Node = rows[i].get_node("Upgrade01/MarginContainer/HBoxContainer/Info01/VBoxContainer")
		info.get_node("Título01").text = _titulo_em_tela(upgrade)
		info.get_node("Descrição01").text = upgrade.description()
		rows[i].get_node("Upgrade01/MarginContainer/HBoxContainer/Icone").texture = upgrade.icon
		
		var botao : Button = _botao(rows[i])
		botao.text = "Máximo" if upgrade.is_maxed() else "Adquirir"
		botao.icon = ICONE_MAXIMO if upgrade.is_maxed() else ICONE_ADQUIRIR
		botao.disabled = not upgrade.can_afford()
		## Dica: explicação + lore entre aspas (padrão de dica.gd)
		## Os textos ficam no script de cada Upgrade (explanation e flavor)
		botao.tooltip_text = "%s\n\"%s\"" % [upgrade.explanation, upgrade.flavor]

## O primeiro Upgrade usa o nome de tela "Fortalecer Concentração"
func _titulo_em_tela(upgrade : Upgrade) -> String:
	if upgrade is UpgradeClicker01:
		return "Fortalecer Concentração"
	return upgrade.title

## Compra o Upgrade e atualiza a tela
func _on_comprar(upgrade : Upgrade) -> void:
	upgrade.buy()
	atualizar()

## Funcão que Ativa a visão dessa Cena na Navegação
func _on_Pedido_Navegador(requested_view : TesteInterface.Views) -> void:
	if requested_view == view:
		visible = true
		return
	
	visible = false
