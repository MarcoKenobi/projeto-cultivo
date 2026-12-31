class_name CartaoEstudo
extends CartaoAcao
## Cartão "Estudar": o personagem aprende sobre temas do mundo (sem gastar itens)
## Funciona como a meditação: liga e desliga. Cada ciclo sobe 1 nível do tema
## Gasta Concentração para ir mais rápido (Scripts/calculos/impulso.gd)
## Os temas ficam em HandlerEstudo.TEMAS. Um tema completo continua na lista
## Completar os "Princípios Básicos" libera o "Analisar" (cartao_analise.gd)

## Segundos de cada nível de estudo
const DURACAO : float = 3.0
## Texto do menu enquanto nada foi escolhido
const CONVITE : String = "Selecione um tema de estudo"

const ICONE_ESTUDAR : Texture2D = preload("res://assets/Icons/book-open.svg")
const ICONE_PAUSA : Texture2D = preload("res://assets/Icons/pause.svg")

## Menu de escolha do tema e barra de nível (criados aqui)
var seletor : OptionButton
var barra_nivel : ProgressBar
## Segundos já passados do ciclo atual
var _andamento : float = 0.0
## Aceleração por Concentração
var _impulso : Impulso = Impulso.new("concentracao")
## Temas que estão no menu, na mesma ordem
var _temas : Array = HandlerEstudo.TEMAS.keys()

## Monta a barra de nível e o menu, liga os sinais e registra o cartão
func _ready() -> void:
	super._ready()
	var conteudo : VBoxContainer = $Margem/Conteudo
	## Ordem no cartão: menu, nível do tema, botão (igual ao Analisar, lado a lado)
	seletor = OptionButton.new()
	seletor.focus_mode = Control.FOCUS_NONE
	seletor.custom_minimum_size = Vector2(300, 0)
	seletor.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	for tema in _temas:
		seletor.add_item(HandlerEstudo.TEMAS[tema]["nome"])
	seletor.select(-1)
	seletor.text = CONVITE
	conteudo.add_child(seletor)
	conteudo.move_child(seletor, botao.get_index())
	
	barra_nivel = ProgressBar.new()
	barra_nivel.custom_minimum_size = Vector2(220, 8)
	barra_nivel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	barra_nivel.max_value = HandlerEstudo.NIVEL_MAXIMO
	barra_nivel.show_percentage = false
	conteudo.add_child(barra_nivel)
	conteudo.move_child(barra_nivel, botao.get_index())
	
	seletor.item_selected.connect(_on_tema_selecionado)
	botao.toggled.connect(_on_alternado)
	HandlerEstudo.ref.tema_estudado.connect(atualizar.unbind(1))
	HandlerRecursos.ref.recurso_alterado.connect(atualizar.unbind(1))
	HandlerAtividade.ref.atividade_iniciada.connect(_on_atividade_iniciada)
	HandlerAtividade.ref.registrar("estudo", self)
	atualizar()

## Avança o estudo em andamento; a barra mostra o ciclo atual
func _process(delta : float) -> void:
	super._process(delta)
	if botao.button_pressed and not HandlerAtividade.ref.pausada:
		_andamento += _impulso.avancar(delta)
		if _andamento >= DURACAO:
			_andamento = 0.0
			_on_ciclo_completo()
	
	progresso.value = _andamento / DURACAO

## Retorna o tema escolhido no menu ("" se não houver)
func tema_escolhido() -> String:
	if seletor.selected < 0:
		return ""
	
	return _temas[seletor.selected]

## Trocar de tema interrompe o estudo
func _on_tema_selecionado(_indice : int) -> void:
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

## Fim do ciclo: sobe o nível; para quando o tema fica completo
func _on_ciclo_completo() -> void:
	var tema : String = tema_escolhido()
	HandlerEstudo.ref.estudar_tema(tema)
	
	if tema.is_empty() or HandlerEstudo.ref.completo(tema):
		botao.button_pressed = false

## Atualiza a barra, o texto, o botão e a janela de detalhes
func atualizar() -> void:
	var tema : String = tema_escolhido()
	var pode : bool = not tema.is_empty() and not HandlerEstudo.ref.completo(tema)
	
	botao.disabled = not pode and not botao.button_pressed
	botao.text = "PARAR" if botao.button_pressed else texto_botao
	botao.icon = ICONE_PAUSA if botao.button_pressed else ICONE_ESTUDAR
	detalhes.text = Ganhos.analise_impulso("Concentração", HandlerRecursos.ref.quantidade("concentracao"), DURACAO)
	
	if tema.is_empty():
		barra_nivel.value = 0
		info.text = "Nenhum tema selecionado."
		return
	
	barra_nivel.value = HandlerEstudo.ref.nivel(tema)
	info.text = "Estudo: %s / %s" % [HandlerEstudo.ref.nivel(tema), HandlerEstudo.NIVEL_MAXIMO]
