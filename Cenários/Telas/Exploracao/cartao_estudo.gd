class_name CartaoEstudo
extends CartaoAcao
## Cartão "Estudar": escolha um item do inventário e deixe o personagem estudar
## Funciona como a meditação: liga e desliga. Cada ciclo gasta 1 item e sobe
## 1 nível na barra de estudo daquele item. Gasta Concentração para ir mais rápido
## (Scripts/calculos/impulso.gd). As regras ficam no HandlerEstudo

## Segundos de cada nível de estudo
const DURACAO : float = 3.0
## Texto do menu enquanto nada foi escolhido
const CONVITE : String = "Selecione um item para estudar"
## Dica mostrada no pé do cartão
const DICA_DE_ESTUDO : String = "Estude um item para descobrir as funções dele, ou quem sabe até mesmo seus segredos ocultos..."

const ICONE_ESTUDAR : Texture2D = preload("res://assets/Icons/book-open.svg")
const ICONE_PAUSA : Texture2D = preload("res://assets/Icons/pause.svg")

## Menu de escolha do item e barra de nível (criados aqui)
var seletor : OptionButton
var barra_nivel : ProgressBar
## Segundos já passados do ciclo atual
var _andamento : float = 0.0
## Aceleração por Concentração
var _impulso : Impulso = Impulso.new("concentracao")
## Itens que estão no menu, na mesma ordem
var _itens : Array[String] = []

## Monta o menu, a barra de nível e a dica, liga os sinais e registra o cartão
func _ready() -> void:
	super._ready()
	var conteudo : VBoxContainer = $Margem/Conteudo
	
	seletor = OptionButton.new()
	seletor.focus_mode = Control.FOCUS_NONE
	seletor.custom_minimum_size = Vector2(300, 0)
	seletor.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	conteudo.add_child(seletor)
	conteudo.move_child(seletor, 0)
	
	barra_nivel = ProgressBar.new()
	barra_nivel.custom_minimum_size = Vector2(220, 8)
	barra_nivel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	barra_nivel.max_value = HandlerEstudo.NIVEL_MAXIMO
	barra_nivel.show_percentage = false
	conteudo.add_child(barra_nivel)
	
	var dica : Label = Label.new()
	dica.text = DICA_DE_ESTUDO
	dica.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dica.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dica.add_theme_font_size_override("font_size", 13)
	dica.add_theme_color_override("font_color", Color(0.45, 0.45, 0.45))
	conteudo.add_child(dica)
	
	seletor.item_selected.connect(_on_item_selecionado)
	botao.toggled.connect(_on_alternado)
	HandlerInventario.ref.inventario_alterado.connect(atualizar.unbind(1))
	HandlerEstudo.ref.estudo_alterado.connect(atualizar.unbind(1))
	HandlerAtividade.ref.atividade_iniciada.connect(_on_atividade_iniciada)
	HandlerAtividade.ref.registrar("estudo", self)
	atualizar()

## Avança o estudo em andamento; a barra mostra o ciclo atual
func _process(delta : float) -> void:
	super._process(delta)
	if botao.button_pressed:
		_andamento += _impulso.avancar(delta)
		if _andamento >= DURACAO:
			_andamento = 0.0
			_on_ciclo_completo()
	
	progresso.value = _andamento / DURACAO

## Retorna o item escolhido no menu ("" se não houver)
func item_escolhido() -> String:
	if seletor.selected < 0 or seletor.selected >= _itens.size():
		return ""
	
	return _itens[seletor.selected]

## Trocar de item interrompe o estudo
func _on_item_selecionado(_indice : int) -> void:
	botao.button_pressed = false
	atualizar()

## Liga ou desliga o estudo
func _on_alternado(ligado : bool) -> void:
	if ligado:
		HandlerAtividade.ref.iniciar("estudo")
	
	_andamento = 0.0
	atualizar()

## Para quando o personagem começa outra coisa
func _on_atividade_iniciada(nome : String) -> void:
	if nome != "estudo":
		botao.button_pressed = false

## Fim do ciclo: gasta o item e sobe o nível
func _on_ciclo_completo() -> void:
	var item : String = item_escolhido()
	HandlerEstudo.ref.estudar(item)
	
	if item.is_empty() or not HandlerEstudo.ref.pode_estudar(item):
		botao.button_pressed = false

## Atualiza o menu, as barras, o texto e o botão
func atualizar() -> void:
	_atualizar_menu()
	var item : String = item_escolhido()
	var pode : bool = not item.is_empty() and HandlerEstudo.ref.pode_estudar(item)
	
	botao.disabled = not pode and not botao.button_pressed
	botao.text = "PARAR" if botao.button_pressed else texto_botao
	botao.icon = ICONE_PAUSA if botao.button_pressed else ICONE_ESTUDAR
	
	if item.is_empty():
		barra_nivel.value = 0
		info.text = "Nada para estudar ainda." if _itens.is_empty() else "Nenhum item selecionado."
		return
	
	var nivel : int = HandlerEstudo.ref.nivel(item)
	barra_nivel.value = nivel
	
	if HandlerEstudo.ref.completo(item):
		info.text = "%s: estudo completo." % HandlerInventario.ref.nome(item)
	else:
		info.text = "Estudo: %s / %s  (em mãos: %s)" % [nivel, HandlerEstudo.NIVEL_MAXIMO, HandlerInventario.ref.quantidade(item)]

## O menu lista o que o personagem carrega ou já começou a estudar
## Nada vem escolhido: é o jogador quem seleciona
## Só é refeito quando a lista muda, mantendo o item escolhido
func _atualizar_menu() -> void:
	var lista : Array[String] = []
	for item in HandlerInventario.ITENS:
		if not HandlerInventario.ref.estudavel(item):
			continue
		if HandlerInventario.ref.quantidade(item) > 0 or HandlerEstudo.ref.nivel(item) > 0:
			lista.append(item)
	
	seletor.disabled = lista.is_empty()
	if lista == _itens and seletor.item_count > 0:
		return
	
	var anterior : String = item_escolhido()
	_itens = lista
	seletor.clear()
	
	for item in _itens:
		seletor.add_item(HandlerInventario.ref.nome(item))
	
	var indice : int = _itens.find(anterior)
	seletor.select(indice)
	if indice < 0:
		seletor.text = CONVITE if not _itens.is_empty() else "Nenhum item para estudar"
