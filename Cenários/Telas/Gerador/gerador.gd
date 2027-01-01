class_name TelaGerador
extends Control
## Tela de Meditação (gerador de Energia Interna)
## Meditação é a ação "calma" do jogo: liga e desliga, e gera sozinha


## Cartão da ação MEDITAR (primeiro lugar da grade)
@onready var cartao : CartaoAcao = $Grade/Acao1
## Botão que inicia e para a geração (fica dentro do cartão)
@onready var button : Button = cartao.botao
## Barra que mostra o andamento do ciclo atual
@onready var progresso : ProgressBar = cartao.progresso
## Timer de cada ciclo da geração (fica mais rápido com Upgrade)
@onready var timer : Timer = $Timer

## Ícones do botão: parado mostra a flor, meditando mostra a pausa
const ICONE_MEDITAR : Texture2D = preload("res://assets/Icons/flower-2.svg")
const ICONE_PARAR : Texture2D = preload("res://assets/Icons/pause.svg")


##Referência para Interface do Usuário
@export var user_interface : Interface
## Referência para Visão/Views na navegação
@export var view: Interface.Views

## Upgrade que define a força da meditação
var upgrade_power : UpgradeGerador01
## Upgrade que define a velocidade da meditação
var upgrade_speed : UpgradeGerador02



## Atualiza a Label ao iniciar e Faz pedido da Navegação
## Também cria os dois Upgrades da meditação
func _ready() -> void:
	
	## EX: NUNCA o primeiro visível
	visible = false
	
	upgrade_power = UpgradeGerador01.new()
	upgrade_speed = UpgradeGerador02.new()
	user_interface.Pedido_Navegador.connect(_on_Pedido_Navegador)
	button.toggled.connect(_on_button_toggled)
	## A análise muda ao avançar de camada, ferir/curar o corpo ou mudar o Fôlego
	HandlerReinos.ref.estagio_alterado.connect(atualizar_info.unbind(1))
	HandlerCorpo.ref.saude_alterada.connect(atualizar_info.unbind(2))
	## A toxicidade pode reduzir o ganho (e a meditação a expurga)
	HandlerToxicidade.ref.toxicidade_alterada.connect(atualizar_info)
	## Outra ação (treino, exploração) interrompe a meditação
	HandlerAtividade.ref.atividade_iniciada.connect(_on_atividade_iniciada)
	## Comprar habilidade gasta energia: atualiza depois que o nível subir
	HandlerInterna.ref.interna_consumida.connect(atualizar_info.unbind(1), CONNECT_DEFERRED)
	## Transbordando, a Meditação rende menos: a frase acompanha
	HandlerInterna.ref.interna_cultivada.connect(atualizar_info.unbind(1), CONNECT_DEFERRED)
	HandlerInterna.ref.interna_vazou.connect(atualizar_info, CONNECT_DEFERRED)
	## Um tratamento pausa o ciclo, que continua depois de onde parou
	HandlerAtividade.ref.pausa_alterada.connect(_on_pausa_alterada)
	## Para a barra superior poder mostrar e acionar a meditação
	HandlerAtividade.ref.registrar("meditacao", cartao)
	atualizar_info()


## Roda a cada quadro, só para preencher a barra
## Barra = quanto já passou do ciclo (0 = vazia, 1 = cheia)
func _process(_delta : float) -> void:
	if timer.is_stopped():
		progresso.value = 0.0
		return
	
	progresso.value = 1.0 - timer.time_left / timer.wait_time

## Energia gerada por ciclo (a conta fica em Scripts/calculos/ganhos.gd)
func ganho() -> float:
	return Ganhos.meditacao(upgrade_power.level)

## Cultivar e armazenar Energia Interna
func cultivar_interna() -> void:
	HandlerInterna.ref.cultivar_interna(ganho(), true)

## Gatilho de quando o botão é pressionado: liga ou desliga (signal "toggled")
## Ligado inicia o timer da geração, desligado para o timer
## Substitui o antigo "iniciar_gerador_interna", que desabilitava o botão
func _on_button_toggled(toggled_on : bool) -> void:
	if toggled_on:
		HandlerAtividade.ref.iniciar("meditacao")
		timer.start(upgrade_speed.interval())
		button.text = "PARAR"
		button.icon = ICONE_PARAR
	else:
		timer.stop()
		button.text = "MEDITAR"
		button.icon = ICONE_MEDITAR
	
	atualizar_info()

func _on_pausa_alterada() -> void:
	timer.paused = HandlerAtividade.ref.pausada

## Para a meditação quando o personagem começa outra coisa
## (desligar o botão já chama _on_button_toggled)
func _on_atividade_iniciada(nome : String) -> void:
	if nome != "meditacao":
		button.button_pressed = false

## Mostra o estado, o ganho e a análise detalhada
func atualizar_info() -> void:
	var estado : String = "Meditando" if button.button_pressed else "Em repouso"
	cartao.info.text = "%s: +%s a cada %.1f s" % [estado, Ganhos.numero(ganho()), upgrade_speed.interval()]
	if HandlerInterna.ref.transbordando():
		cartao.info.text += "\nTransbordando: rende metade"
	cartao.detalhes.text = Ganhos.analise_meditacao(upgrade_power.level, upgrade_speed)

## Gatilho de quando o Timer termina um ciclo de meditação
## Gera energia, recupera Vigor e trata ferimentos aos poucos
func _on_timer_timeout() -> void:
	cultivar_interna()
	HandlerRecursos.ref.contar_meditacao()
	HandlerFolego.ref.descansar()
	HandlerCorpo.ref.descansar()
	## Aplica a velocidade atual no próximo ciclo
	timer.start(upgrade_speed.interval())

## Aguarda pedido para ativar visão dessa Cena na Navegação
## A meditação continua rodando mesmo com a tela escondida
func _on_Pedido_Navegador(requested_view : Interface.Views) -> void:
	if requested_view == view:
		atualizar_info()
		visible = true
		return
	
	visible = false
