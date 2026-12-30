class_name CartaoPreparo
extends CartaoAcao
## Cartão "Preparar": escolha uma receita e o personagem a produz, uma unidade
## por ciclo, até faltar ingrediente ou espaço. As regras ficam no HandlerPreparo
## Os ingredientes só são gastos no fim do ciclo: parar no meio não perde nada

const ICONE_PREPARAR : Texture2D = preload("res://assets/Icons/bandage.svg")
const ICONE_PAUSA : Texture2D = preload("res://assets/Icons/pause.svg")

## Menu de escolha da receita e contagem do ciclo (criados aqui)
var seletor : OptionButton
var _ciclo : Timer
## Receitas, na mesma ordem do menu
var _itens : Array = HandlerPreparo.RECEITAS.keys()

func _ready() -> void:
	super._ready()
	var conteudo : VBoxContainer = $Margem/Conteudo
	
	seletor = OptionButton.new()
	seletor.focus_mode = Control.FOCUS_NONE
	seletor.custom_minimum_size = Vector2(300, 0)
	seletor.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	for item in _itens:
		seletor.add_item(HandlerInventario.ref.nome(item))
	seletor.select(0)
	conteudo.add_child(seletor)
	conteudo.move_child(seletor, 0)
	
	_ciclo = Timer.new()
	_ciclo.one_shot = true
	_ciclo.timeout.connect(_on_ciclo_completo)
	add_child(_ciclo)
	
	seletor.item_selected.connect(_on_item_selecionado)
	botao.toggled.connect(_on_alternado)
	HandlerInventario.ref.inventario_alterado.connect(atualizar.unbind(1))
	HandlerAtividade.ref.atividade_iniciada.connect(_on_atividade_iniciada)
	HandlerAtividade.ref.registrar("preparo", self)
	atualizar()

## A barra de andamento mostra o ciclo atual
func _process(delta : float) -> void:
	super._process(delta)
	progresso.value = 0.0 if _ciclo.is_stopped() else 1.0 - _ciclo.time_left / _ciclo.wait_time

func item_escolhido() -> String:
	return _itens[seletor.selected]

## Trocar de receita interrompe o preparo
func _on_item_selecionado(_indice : int) -> void:
	botao.button_pressed = false
	atualizar()

func _on_alternado(ligado : bool) -> void:
	if ligado:
		HandlerAtividade.ref.iniciar("preparo")
		_ciclo.start(HandlerPreparo.RECEITAS[item_escolhido()]["segundos"])
	else:
		_ciclo.stop()
	
	atualizar()

func _on_atividade_iniciada(nome : String) -> void:
	if nome != "preparo":
		botao.button_pressed = false

func _on_ciclo_completo() -> void:
	var item : String = item_escolhido()
	HandlerPreparo.ref.preparar(item)
	
	if HandlerPreparo.ref.pode_preparar(item):
		_ciclo.start(HandlerPreparo.RECEITAS[item]["segundos"])
	else:
		botao.button_pressed = false

## Atualiza o texto e o botão
func atualizar() -> void:
	var item : String = item_escolhido()
	var receita : Dictionary = HandlerPreparo.RECEITAS[item]
	var ingrediente : String = receita["ingrediente"]
	
	botao.disabled = not HandlerPreparo.ref.pode_preparar(item) and not botao.button_pressed
	botao.text = "PARAR" if botao.button_pressed else texto_botao
	botao.icon = ICONE_PAUSA if botao.button_pressed else ICONE_PREPARAR
	
	## Antes de estudar as ervas, o personagem não sabe separar o ingrediente
	if not HandlerEstudo.ref.completo("ervas") and HandlerInventario.ref.quantidade(ingrediente) <= 0:
		info.text = "Você ainda não sabe separar as ervas certas."
		return
	
	info.text = "Usa %s %s (em mãos: %s)\nProntos: %s / %s" % [
		receita["custo"], HandlerInventario.ref.nome(ingrediente),
		HandlerInventario.ref.quantidade(ingrediente),
		HandlerInventario.ref.quantidade(item), HandlerInventario.ref.maximo(item)]
