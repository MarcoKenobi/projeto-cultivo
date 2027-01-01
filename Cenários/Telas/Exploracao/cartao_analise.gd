class_name CartaoAnalise
extends CartaoAcao
## Cartão "Analisar": escolha um item do inventário para o personagem examinar
## Liberado ao completar os Princípios Básicos (cartao_estudo.gd)
## Cada ciclo gasta 1 item e sobe 1 nível na barra daquele item. Gasta
## Concentração para ir mais rápido. As regras ficam no HandlerEstudo

## Segundos de cada nível de análise
const DURACAO : float = 3.0
## Texto do menu enquanto nada foi escolhido
const CONVITE : String = "Selecione um item para analisar"

const ICONE_ANALISAR : Texture2D = preload("res://assets/Icons/search.svg")
const ICONE_PAUSA : Texture2D = preload("res://assets/Icons/pause.svg")

## Menu de escolha do item e barra de nível (criados aqui)
var seletor : OptionButton
var barra_nivel : ProgressBar
## Segundos já passados do ciclo atual
var _andamento : float = 0.0
## Aceleração por Concentração
var _impulso : Impulso = Impulso.new("concentracao")
## Itens que estão no menu, na mesma ordem (os já analisados vão para o fim)
var _itens : Array[String] = []
## Textos do menu, para saber quando refazer
var _rotulos : Array[String] = []

## Monta o menu e a barra de nível, liga os sinais e registra o cartão
func _ready() -> void:
	super._ready()
	var conteudo : VBoxContainer = $Margem/Conteudo
	## Ordem no cartão: menu, nível do item, botão (igual ao Estudar, lado a lado)
	seletor = OptionButton.new()
	seletor.focus_mode = Control.FOCUS_NONE
	seletor.custom_minimum_size = Vector2(300, 0)
	seletor.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	conteudo.add_child(seletor)
	conteudo.move_child(seletor, botao.get_index())
	
	barra_nivel = ProgressBar.new()
	barra_nivel.custom_minimum_size = Vector2(220, 8)
	barra_nivel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	barra_nivel.max_value = HandlerEstudo.NIVEL_MAXIMO
	barra_nivel.show_percentage = false
	conteudo.add_child(barra_nivel)
	conteudo.move_child(barra_nivel, botao.get_index())
	
	seletor.item_selected.connect(_on_item_selecionado)
	botao.toggled.connect(_on_alternado)
	HandlerInventario.ref.inventario_alterado.connect(atualizar.unbind(1))
	HandlerEstudo.ref.estudo_alterado.connect(atualizar.unbind(1))
	HandlerEstudo.ref.tema_estudado.connect(atualizar.unbind(1))
	HandlerRecursos.ref.recurso_alterado.connect(atualizar.unbind(1))
	HandlerAtividade.ref.atividade_iniciada.connect(_on_atividade_iniciada)
	HandlerAtividade.ref.registrar("analise", self)
	atualizar()

## Avança a análise em andamento; a barra mostra o ciclo atual
func _process(delta : float) -> void:
	super._process(delta)
	if botao.button_pressed and not HandlerAtividade.ref.pausada:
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

## Trocar de item interrompe a análise
func _on_item_selecionado(_indice : int) -> void:
	botao.button_pressed = false
	atualizar()

## Liga ou desliga a análise
func _on_alternado(ligado : bool) -> void:
	if ligado:
		HandlerAtividade.ref.iniciar("analise")
	
	_andamento = 0.0
	atualizar()

## Para quando o personagem começa outra coisa
func _on_atividade_iniciada(nome : String) -> void:
	if nome != "analise":
		botao.button_pressed = false

## Fim do ciclo: gasta o item e sobe o nível
func _on_ciclo_completo() -> void:
	var item : String = item_escolhido()
	HandlerEstudo.ref.estudar(item)
	
	if item.is_empty() or not HandlerEstudo.ref.pode_estudar(item):
		botao.button_pressed = false

## Atualiza o menu, as barras, o texto, o botão e a janela de detalhes
func atualizar() -> void:
	visible = HandlerEstudo.ref.analise_liberada()
	_atualizar_menu()
	var item : String = item_escolhido()
	var pode : bool = not item.is_empty() and HandlerEstudo.ref.pode_estudar(item)
	
	botao.disabled = not pode and not botao.button_pressed
	botao.text = "PARAR" if botao.button_pressed else texto_botao
	botao.icon = ICONE_PAUSA if botao.button_pressed else ICONE_ANALISAR
	detalhes.text = Ganhos.analise_impulso("Concentração", HandlerRecursos.ref.quantidade("concentracao"), DURACAO)
	
	if item.is_empty():
		barra_nivel.value = 0
		info.text = "Nada para analisar ainda." if _itens.is_empty() else "Nenhum item selecionado."
		return
	
	var nivel : int = HandlerEstudo.ref.nivel(item)
	barra_nivel.value = nivel
	
	var no_inventario : String = str(HandlerInventario.ref.quantidade(item))
	if HandlerInventario.ref.durabilidade(item) > 0 and HandlerInventario.ref.quantidade(item) > 0:
		no_inventario += ", %s usos" % HandlerInventario.ref.durabilidade(item)
	info.text = "Análise: %s / %s  (No inventário: %s)" % [nivel, HandlerEstudo.NIVEL_MAXIMO, no_inventario]

## O menu lista o que o personagem carrega ou já começou a analisar
## Nada vem escolhido: é o jogador quem seleciona
## Os já analisados vão para o fim, marcados e sem poder ser escolhidos, e um
## item deixa de estar selecionado quando a análise dele termina
func _atualizar_menu() -> void:
	var pendentes : Array[String] = []
	var analisados : Array[String] = []
	for item in HandlerInventario.ITENS:
		if not HandlerInventario.ref.estudavel(item):
			continue
		if HandlerEstudo.ref.completo(item):
			analisados.append(item)
		elif HandlerInventario.ref.quantidade(item) > 0 or HandlerEstudo.ref.nivel(item) > 0:
			pendentes.append(item)
	
	var lista : Array[String] = []
	lista.append_array(pendentes)
	lista.append_array(analisados)
	var rotulos : Array[String] = []
	for item in lista:
		var rotulo : String = HandlerInventario.ref.nome(item)
		if item in analisados:
			rotulo += " - Já analisado"
		rotulos.append(rotulo)
	
	seletor.disabled = lista.is_empty()
	if lista == _itens and rotulos == _rotulos and seletor.item_count > 0:
		return
	
	var anterior : String = item_escolhido()
	_itens = lista
	_rotulos = rotulos
	seletor.clear()
	
	for i in _itens.size():
		seletor.add_item(_rotulos[i])
		seletor.set_item_disabled(i, _itens[i] in analisados)
	
	var indice : int = -1 if anterior in analisados else _itens.find(anterior)
	seletor.select(indice)
	if indice >= 0:
		return
	
	if _itens.is_empty():
		seletor.text = "Nenhum item"
	else:
		seletor.text = "Tudo analisado" if pendentes.is_empty() else CONVITE
