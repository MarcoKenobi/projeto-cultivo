class_name TelaExploracao
extends Control
## Tela de Estudo e Exploração
## Primeira ação: "Explorar os campos". Depois de algumas explorações completas,
## o campo de ervas é descoberto e a mesma ação vira "Coletar ervas"
##
## As duas funcionam como a meditação: liga e desliga, e a barra mostra o andamento

## Segundos de cada exploração
const DURACAO_EXPLORAR : float = 4.0
## Segundos para coletar uma erva
const DURACAO_COLETAR : float = 3.0

## Ícones do botão
const ICONE_EXPLORAR : Texture2D = preload("res://assets/Icons/compass.svg")
const ICONE_COLETAR : Texture2D = preload("res://assets/Icons/sprout.svg")
const ICONE_PARAR : Texture2D = preload("res://assets/Icons/pause.svg")

##Referência para Interface do Usuário
@export var user_interface : Interface
## Referência para Visão/Views na navegação
@export var view: Interface.Views

## Cartão da ação (primeiro lugar da grade)
@onready var cartao : CartaoAcao = $Grade/Acao1
## Botão e barra (ficam dentro do cartão)
@onready var button : Button = cartao.botao
@onready var progresso : ProgressBar = cartao.progresso
## Timer de cada ciclo
@onready var timer : Timer = $Timer

## Liga os sinais e Faz pedido da Navegação
func _ready() -> void:
	visible = false
	
	user_interface.Pedido_Navegador.connect(_on_Pedido_Navegador)
	button.toggled.connect(_on_button_toggled)
	HandlerAtividade.ref.atividade_iniciada.connect(_on_atividade_iniciada)
	atualizar_info()

## Preenche a barra enquanto a ação está em andamento
func _process(_delta : float) -> void:
	if timer.is_stopped():
		progresso.value = 0.0
		return
	
	progresso.value = 1.0 - timer.time_left / timer.wait_time

## Segundos do ciclo atual (explorar ou coletar)
func duracao() -> float:
	return DURACAO_COLETAR if HandlerExploracao.ref.campo_descoberto() else DURACAO_EXPLORAR

## Liga ou desliga a ação
func _on_button_toggled(toggled_on : bool) -> void:
	if toggled_on:
		HandlerAtividade.ref.iniciar("exploracao")
		timer.start(duracao())
	else:
		timer.stop()
	
	atualizar_info()

## Para quando o personagem começa outra coisa
func _on_atividade_iniciada(nome : String) -> void:
	if nome != "exploracao":
		button.button_pressed = false

## Fim de um ciclo: conta a exploração ou guarda uma erva
func _on_timer_timeout() -> void:
	if not HandlerExploracao.ref.campo_descoberto():
		HandlerExploracao.ref.registrar_exploracao()
		## Descobriu agora: para, para o jogador ver a ação nova
		if HandlerExploracao.ref.campo_descoberto():
			button.button_pressed = false
			return
	else:
		HandlerInventario.ref.adicionar("ervas")
		## Sem espaço: para de coletar
		if HandlerInventario.ref.cheio("ervas"):
			button.button_pressed = false
			return
	
	timer.start(duracao())
	atualizar_info()

## Ajusta o botão e o texto conforme a fase da exploração
func atualizar_info() -> void:
	var descoberto : bool = HandlerExploracao.ref.campo_descoberto()
	button.disabled = descoberto and HandlerInventario.ref.cheio("ervas")
	
	if button.button_pressed:
		button.text = "PARAR"
		button.icon = ICONE_PARAR
	elif descoberto:
		button.text = "Coletar ervas"
		button.icon = ICONE_COLETAR
	else:
		button.text = "Explorar os campos"
		button.icon = ICONE_EXPLORAR
	
	if not descoberto:
		cartao.info.text = "Explorações: %s / %s" % [HandlerExploracao.ref.exploracoes(), HandlerExploracao.EXPLORACOES_NECESSARIAS]
	elif button.disabled:
		cartao.info.text = "Inventário cheio de ervas."
	else:
		cartao.info.text = "Ervas: %s / %s" % [HandlerInventario.ref.quantidade("ervas"), HandlerInventario.ref.maximo("ervas")]

## Aguarda pedido para ativar visão dessa Cena na Navegação
## A ação continua rodando mesmo com a tela escondida
func _on_Pedido_Navegador(requested_view : Interface.Views) -> void:
	if requested_view == view:
		atualizar_info()
		visible = true
		return
	
	visible = false
