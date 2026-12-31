class_name BarraAcoes
extends PanelContainer
## Barra no topo da tela, ligada ao menu lateral, dividida ao meio:
## - esquerda: a ação mais recente que NÃO pertence à tela aberta (para não
##   duplicar o botão que já está à vista). Ativada pela barra, ela continua ali,
##   em andamento (função a repensar no futuro)
## - direita: botão do Diário (o LOG, no código) e a última mensagem anotada.
##   Clicar de novo no botão volta para a tela em que se estava
##
## O lado da ação é um "espelho" do cartão verdadeiro: copia texto, ícone,
## andamento e estado, e o clique aciona o botão do próprio cartão
##
## A borda esquerda fica à mesma distância da linha divisória que o menu lateral
##
## ALTURA FIXA: a barra flutua sobre as telas, em um espaço reservado pela margem
## de cima do nó "Visão". Se ela crescer, corta o topo de todas elas. Por isso o
## conteúdo fica dentro de um Control comum ("caixa"), que não repassa o tamanho
## dos filhos para a barra. NÃO tire essa caixa

const BOTAO_DICA : Script = preload("res://Cenários/Interfaces/Componentes/botao_com_dica.gd")
const ICONE_LOG : Texture2D = preload("res://assets/Icons/scroll-text.svg")

## Ações já feitas, da mais recente para a mais antiga
var _historico : Array[String] = []
## Ação mostrada agora na barra ("" = nenhuma)
var _acao : String = ""
## Tela aberta, e a última aberta antes do Diário (números de Interface.Views;
## 1 = Treino, a tela do começo do jogo)
var _tela : int = 1
var _tela_anterior : int = 1
## Nós da barra
var _botao : Button
var _titulo : Label
var _info : Label
var _progresso : ProgressBar
var _botao_log : Button
var _mensagem : RichTextLabel

## Nó "Visão" da Interface, o menu lateral e a linha entre os dois
@onready var _visao : Control = get_parent().get_node("HBoxContainer/Visão")
@onready var _menu : Control = get_parent().get_node("HBoxContainer/Menu")
@onready var _linha_divisoria : Control = get_parent().get_node("HBoxContainer/MarginContainer/VSeparator")

## Monta a barra e passa a ouvir as ações e o LOG
func _ready() -> void:
	## O que não couber é cortado aqui dentro, sem empurrar a barra
	var caixa : Control = Control.new()
	caixa.clip_contents = true
	add_child(caixa)
	
	var margem : MarginContainer = MarginContainer.new()
	for lado in ["margin_top", "margin_bottom"]:
		margem.add_theme_constant_override(lado, 2)
	caixa.add_child(margem)
	margem.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	
	var linha : HBoxContainer = HBoxContainer.new()
	## Somado à largura do separador, dá o mesmo vão das colunas das telas (10)
	linha.add_theme_constant_override("separation", 3)
	margem.add_child(linha)
	
	_montar_acao(_criar_metade(linha))
	linha.add_child(VSeparator.new())
	_montar_log(_criar_metade(linha))
	
	HandlerAtividade.ref.atividade_iniciada.connect(_on_atividade_iniciada)
	(get_parent() as Interface).Pedido_Navegador.connect(_on_tela_pedida)
	HandlerLog.ref.evento_registrado.connect(atualizar_log)
	## Não ouvir o "resized" da própria barra: alinhar muda o tamanho dela, e
	## isso já travou o jogo (alinhar chamava alinhar sem parar)
	_visao.resized.connect(_alinhar, CONNECT_DEFERRED)
	(get_parent() as Control).resized.connect(_alinhar, CONNECT_DEFERRED)
	_alinhar.call_deferred()
	atualizar_log()

## Uma metade da barra, com o conteúdo centralizado
func _criar_metade(linha : HBoxContainer) -> HBoxContainer:
	var metade : HBoxContainer = HBoxContainer.new()
	metade.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	metade.alignment = BoxContainer.ALIGNMENT_CENTER
	metade.add_theme_constant_override("separation", 10)
	linha.add_child(metade)
	return metade

## Botão à esquerda; nome, frase e barra de andamento à direita
func _montar_acao(metade : HBoxContainer) -> void:
	_botao = _criar_botao(190)
	_botao.visible = false
	_botao.pressed.connect(_on_acao_pressed)
	metade.add_child(_botao)
	
	var coluna : VBoxContainer = VBoxContainer.new()
	coluna.custom_minimum_size = Vector2(170, 0)
	coluna.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	coluna.add_theme_constant_override("separation", 1)
	metade.add_child(coluna)
	
	_titulo = _criar_texto(Color(0.85, 0.85, 0.85))
	_titulo.text = "Nenhuma ação recente"
	coluna.add_child(_titulo)
	
	_info = _criar_texto(Color(0.55, 0.55, 0.55))
	coluna.add_child(_info)
	
	_progresso = ProgressBar.new()
	_progresso.custom_minimum_size = Vector2(0, 4)
	_progresso.max_value = 1.0
	_progresso.step = 0.001
	_progresso.show_percentage = false
	_progresso.visible = false
	coluna.add_child(_progresso)

## Botão do LOG e, ao lado, a última mensagem
func _montar_log(metade : HBoxContainer) -> void:
	_botao_log = _criar_botao(90)
	## Sem cortar o texto: o botão nunca fica menor que ícone + "Diário"
	_botao_log.clip_text = false
	_botao_log.add_theme_constant_override("icon_max_width", 16)
	_botao_log.text = "Diário"
	_botao_log.icon = ICONE_LOG
	_botao_log.pressed.connect(_on_log_pressed)
	metade.add_child(_botao_log)
	
	_mensagem = TextoComDicas.new()
	_mensagem.custom_minimum_size = Vector2(270, 52)
	_mensagem.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_mensagem.bbcode_enabled = true
	_mensagem.scroll_active = false
	_mensagem.clip_contents = true
	## PASS: precisa do mouse para as dicas dos termos destacados
	_mensagem.mouse_filter = Control.MOUSE_FILTER_PASS
	_mensagem.add_theme_font_size_override("normal_font_size", 12)
	metade.add_child(_mensagem)

## Botão da barra, de largura fixa
func _criar_botao(largura : int) -> Button:
	var botao : Button = Button.new()
	botao.set_script(BOTAO_DICA)
	botao.custom_minimum_size = Vector2(largura, 40)
	botao.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	botao.focus_mode = Control.FOCUS_NONE
	botao.clip_text = true
	botao.add_theme_font_size_override("font_size", 14)
	return botao

## Texto pequeno, cortado com "..." se não couber
func _criar_texto(cor : Color) -> Label:
	var label : Label = Label.new()
	label.add_theme_font_size_override("font_size", 13)
	label.add_theme_color_override("font_color", cor)
	label.clip_text = true
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	return label

## Coloca a borda esquerda tão longe da linha quanto o menu lateral está dela
## Não ligar isto ao "resized" da própria barra (já travou o jogo)
func _alinhar() -> void:
	var pai : Control = get_parent() as Control
	var fim_do_menu : float = _menu.global_position.x + _menu.size.x
	var linha : float = _linha_divisoria.global_position.x + _linha_divisoria.size.x / 2.0
	offset_left = linha + (linha - fim_do_menu) - pai.global_position.x

## Mostra a última mensagem do LOG (a dica do botão traz o texto completo)
func atualizar_log() -> void:
	var ultimo : String = HandlerLog.ref.ultimo()
	_mensagem.text = ultimo if not ultimo.is_empty() else "Nada aconteceu ainda."
	
	var sem_cores : RegEx = RegEx.create_from_string("\\[[^\\]]*\\]")
	_botao_log.tooltip_text = "Abrir o Diário (clique de novo para voltar).\n%s" % sem_cores.sub(ultimo, "", true)

## Guarda a ordem das ações feitas, sem repetir
func _on_atividade_iniciada(nome : String) -> void:
	if HandlerAtividade.ref.cartao(nome) == null:
		return
	
	_historico.erase(nome)
	_historico.push_front(nome)

## A ação mais recente que pode aparecer ("" se nenhuma)
## Cartão visível = a tela dele está aberta
func _escolher() -> String:
	for nome in _historico:
		if not HandlerAtividade.ref.cartao(nome).is_visible_in_tree():
			return nome
	
	return ""

## A cada quadro, copia o estado do cartão verdadeiro
func _process(_delta : float) -> void:
	_acao = _escolher()
	_botao.visible = not _acao.is_empty()
	if _acao.is_empty():
		_titulo.text = "Nenhuma ação recente"
		_info.text = ""
		_progresso.visible = false
		return
	
	var cartao : CartaoAcao = HandlerAtividade.ref.cartao(_acao)
	_botao.text = cartao.botao.text
	_botao.icon = cartao.botao.icon
	_botao.tooltip_text = cartao.botao.tooltip_text
	_botao.disabled = cartao.botao.disabled
	_titulo.text = cartao.nome_acao
	if cartao.botao.button_pressed:
		_titulo.text += " (pausada)" if HandlerAtividade.ref.pausada else " (em andamento)"
	## Na barra a frase é sempre de uma linha só
	_info.text = cartao.info.text.replace("\n", "  •  ")
	_progresso.visible = cartao.mostrar_progresso
	_progresso.value = cartao.progresso.value

## Aciona o botão verdadeiro da ação
func _on_acao_pressed() -> void:
	var cartao : CartaoAcao = HandlerAtividade.ref.cartao(_acao)
	if cartao == null or cartao.botao.disabled:
		return
	
	if cartao.botao.toggle_mode:
		cartao.botao.button_pressed = not cartao.botao.button_pressed
	else:
		cartao.botao.pressed.emit()

func _on_tela_pedida(tela : Interface.Views) -> void:
	_tela = tela
	if tela != Interface.Views.LOG:
		_tela_anterior = tela

## Abre o Diário; se já estiver aberto, volta para a tela anterior
func _on_log_pressed() -> void:
	var destino : int = _tela_anterior if _tela == Interface.Views.LOG else Interface.Views.LOG
	(get_parent() as Interface).Pedido_Navegador.emit(destino as Interface.Views)
