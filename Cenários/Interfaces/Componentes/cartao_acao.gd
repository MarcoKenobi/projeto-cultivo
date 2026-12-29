class_name CartaoAcao
extends PanelContainer
## Cartão de UMA ação: botão, barra de andamento, texto e janela de detalhes
## As telas de ação dividem o espaço em 4 lugares, e cada lugar recebe cartões
##
## A janela de detalhes flutua sobre a tela, sem ocupar espaço: aparece ao passar
## o mouse na barra de andamento ou na frase abaixo do botão
##
## AÇÃO NOVA: instancie esta cena em um dos lugares da "Grade", preencha o
## Inspetor abaixo, ligue os sinais do botão no script da tela e registre o
## cartão: HandlerAtividade.ref.registrar("nome", cartao)

## Nome curto da ação, mostrado na barra superior
@export var nome_acao : String
## Texto do botão
@export var texto_botao : String
## Ícone do botão
@export var icone_botao : Texture2D
## Dica do botão (padrão de dica.gd)
@export_multiline var dica_botao : String
## Ligado = o botão liga e desliga (como MEDITAR); desligado = um clique por vez
@export var alternavel : bool = false
## Mostra a barra de andamento
@export var mostrar_progresso : bool = false
## Liga a janela flutuante de detalhes
@export var mostrar_detalhes : bool = false
## Versão baixa e sem borda, para empilhar várias ações no mesmo lugar
@export var compacto : bool = false

## Partes do cartão, usadas pelas telas
@onready var botao : Button = $Margem/Conteudo/Botao
@onready var zona : VBoxContainer = $Margem/Conteudo/Zona
@onready var progresso : ProgressBar = $Margem/Conteudo/Zona/Progresso
@onready var info : Label = $Margem/Conteudo/Zona/Info
@onready var janela : PanelContainer = $Janela
@onready var detalhes : RichTextLabel = $Janela/Margem/Detalhes

## Aplica o que foi preenchido no Inspetor
func _ready() -> void:
	botao.text = texto_botao
	botao.icon = icone_botao
	botao.tooltip_text = dica_botao
	botao.toggle_mode = alternavel
	progresso.visible = mostrar_progresso
	
	janela.visible = false
	janela.add_theme_stylebox_override("panel", get_theme_stylebox("panel", "TooltipPanel"))
	progresso.mouse_entered.connect(_abrir_detalhes)
	info.mouse_entered.connect(_abrir_detalhes)
	
	if compacto:
		_compactar()

## Deixa o cartão baixo e sem borda
func _compactar() -> void:
	add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	for lado in ["margin_left", "margin_top", "margin_right", "margin_bottom"]:
		$Margem.add_theme_constant_override(lado, 4)
	$Margem/Conteudo.add_theme_constant_override("separation", 3)
	botao.custom_minimum_size.y = 42

## Enquanto a janela está aberta, acompanha o lugar e fecha quando o mouse sai
func _process(_delta : float) -> void:
	if not janela.visible:
		return
	
	if not is_visible_in_tree() or not zona.get_global_rect().has_point(get_global_mouse_position()):
		janela.visible = false
		return
	
	_posicionar_janela()

## Abre a janela de detalhes (se a ação tiver uma)
func _abrir_detalhes() -> void:
	if not mostrar_detalhes:
		return
	
	janela.visible = true
	_posicionar_janela()

## Coloca a janela abaixo da frase, ou acima se não couber na tela
func _posicionar_janela() -> void:
	janela.reset_size()
	var tela : Vector2 = get_viewport_rect().size
	var area : Rect2 = zona.get_global_rect()
	var posicao : Vector2 = Vector2(area.get_center().x - janela.size.x / 2.0, area.end.y + 4.0)
	
	if posicao.y + janela.size.y > tela.y:
		posicao.y = area.position.y - janela.size.y - 4.0
	
	posicao.x = clampf(posicao.x, 4.0, maxf(4.0, tela.x - janela.size.x - 4.0))
	janela.global_position = posicao
