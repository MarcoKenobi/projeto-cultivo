class_name CartaoPreparo
extends CartaoAcao
## Cartão "Produzir" (no código continua "preparo"): escolha uma receita e o
## personagem a produz, uma unidade por ciclo, até faltar ingrediente ou espaço
## As regras ficam no HandlerPreparo. Gasta Vigor para ir mais rápido
## O cartão só aparece quando alguma receita é descoberta, e nada vem escolhido
## Os ingredientes só são gastos no fim do ciclo: parar no meio não perde nada

const CONVITE : String = "Escolha o que produzir"
const ICONE_PRODUZIR : Texture2D = preload("res://assets/Icons/mortar.svg")
const ICONE_PAUSA : Texture2D = preload("res://assets/Icons/pause.svg")

## Menu de escolha da receita (criado aqui)
var seletor : OptionButton
## Receitas descobertas, na mesma ordem do menu
var _itens : Array[String] = []
## Segundos já passados do ciclo atual
var _andamento : float = 0.0
## Aceleração por Vigor
var _impulso : Impulso = Impulso.new("folego")

func _ready() -> void:
	super._ready()
	var conteudo : VBoxContainer = $Margem/Conteudo
	botao.custom_minimum_size.y = 36
	
	seletor = OptionButton.new()
	seletor.focus_mode = Control.FOCUS_NONE
	seletor.custom_minimum_size = Vector2(300, 0)
	seletor.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	conteudo.add_child(seletor)
	conteudo.move_child(seletor, botao.get_index())
	
	seletor.item_selected.connect(_on_item_selecionado)
	botao.toggled.connect(_on_alternado)
	HandlerInventario.ref.inventario_alterado.connect(atualizar.unbind(1))
	HandlerEstudo.ref.estudo_alterado.connect(atualizar.unbind(1))
	HandlerFolego.ref.folego_alterado.connect(atualizar)
	HandlerAtividade.ref.atividade_iniciada.connect(_on_atividade_iniciada)
	HandlerAtividade.ref.registrar("preparo", self)
	atualizar()

## Avança a produção em andamento; a barra mostra o ciclo atual
func _process(delta : float) -> void:
	super._process(delta)
	var duracao : float = _duracao()
	if botao.button_pressed and not HandlerAtividade.ref.pausada:
		_andamento += _impulso.avancar(delta)
		if _andamento >= duracao:
			_andamento = 0.0
			_on_ciclo_completo()
	
	progresso.value = _andamento / duracao

## Retorna a receita escolhida ("" se não houver)
func item_escolhido() -> String:
	if seletor.selected < 0 or seletor.selected >= _itens.size():
		return ""
	
	return _itens[seletor.selected]

## Segundos do ciclo da receita escolhida
func _duracao() -> float:
	var item : String = item_escolhido()
	if item.is_empty():
		return 1.0
	
	return HandlerPreparo.RECEITAS[item]["segundos"]

## Trocar de receita interrompe a produção
func _on_item_selecionado(_indice : int) -> void:
	botao.button_pressed = false
	_andamento = 0.0
	atualizar()

func _on_alternado(ligado : bool) -> void:
	if ligado:
		HandlerAtividade.ref.iniciar("preparo")
	
	_andamento = 0.0
	atualizar()

func _on_atividade_iniciada(nome : String) -> void:
	if nome != "preparo":
		botao.button_pressed = false

func _on_ciclo_completo() -> void:
	var item : String = item_escolhido()
	if item.is_empty():
		botao.button_pressed = false
		return
	
	HandlerPreparo.ref.preparar(item)
	if not HandlerPreparo.ref.pode_preparar(item):
		botao.button_pressed = false

## Atualiza o menu, o texto, o botão e a janela de detalhes
func atualizar() -> void:
	_atualizar_menu()
	visible = not _itens.is_empty()
	var item : String = item_escolhido()
	var pode : bool = not item.is_empty() and HandlerPreparo.ref.pode_preparar(item)
	
	botao.disabled = not pode and not botao.button_pressed
	botao.text = "PARAR" if botao.button_pressed else texto_botao
	botao.icon = ICONE_PAUSA if botao.button_pressed else ICONE_PRODUZIR
	detalhes.text = Ganhos.analise_impulso("Vigor", HandlerFolego.ref.folego(), _duracao())
	
	if item.is_empty():
		info.text = "Nada selecionado."
		return
	
	var receita : Dictionary = HandlerPreparo.RECEITAS[item]
	var ingrediente : String = receita["ingrediente"]
	var no_inventario : String = "No inventário: %s" % HandlerInventario.ref.quantidade(ingrediente)
	## Ingrediente com durabilidade: o que se gasta são usos
	if HandlerInventario.ref.durabilidade(ingrediente) > 0 and HandlerInventario.ref.quantidade(ingrediente) > 0:
		no_inventario += ", %s usos" % HandlerInventario.ref.durabilidade(ingrediente)
	info.text = "Usa %s %s (%s)  •  Prontos: %s / %s" % [
		receita["custo"], HandlerInventario.ref.nome(ingrediente), no_inventario,
		HandlerInventario.ref.quantidade(item), HandlerInventario.ref.maximo(item)]

## Só entra no menu o que já foi descoberto, e nada vem escolhido
func _atualizar_menu() -> void:
	var lista : Array[String] = []
	for item in HandlerPreparo.RECEITAS:
		if HandlerPreparo.ref.descoberta(item):
			lista.append(item)
	
	if lista == _itens:
		return
	
	var anterior : String = item_escolhido()
	_itens = lista
	seletor.clear()
	for item in _itens:
		seletor.add_item(HandlerInventario.ref.nome(item))
	
	var indice : int = _itens.find(anterior)
	seletor.select(indice)
	if indice < 0:
		seletor.text = CONVITE
