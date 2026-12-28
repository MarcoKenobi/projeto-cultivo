class_name TelaClicker
extends Control
## Tela de Treino (clicker)
## Treino é a ação "ativa" do jogo: cada clique gasta Fôlego, gera Energia Interna
## e pode ferir um dos braços. Números flutuantes mostram o que aconteceu


## Cartão da ação TREINAR (primeiro lugar da grade)
@onready var cartao : CartaoAcao = $Grade/Acao1
## Botão de treino (fica dentro do cartão)
@onready var button : Button = cartao.botao

##Referência para Interface do Usuário
@export var user_interface : Interface
## Referência para Visão/Views na navegação
@export var view: Interface.Views

## Upgrade que define a força do treino
var upgrade : UpgradeClicker01



## Atualiza a Label se ao inicia e Faz pedido da Navegação
## Também cria o Upgrade e escreve o ganho por clique
func _ready() -> void:
	
	## EX: NENHUM visível primeiro - é só trocar pra true
	visible = false
	
	upgrade = UpgradeClicker01.new()
	user_interface.Pedido_Navegador.connect(_on_Pedido_Navegador)
	button.pressed.connect(_on_button_pressed)
	## A tela muda ao romper de reino, ferir/tratar o corpo ou gastar/recuperar Fôlego
	HandlerReinos.ref.reino_rompido.connect(atualizar_info.unbind(1))
	HandlerCorpo.ref.saude_alterada.connect(atualizar_info.unbind(2))
	HandlerFolego.ref.folego_alterado.connect(atualizar_info)
	atualizar_info()


## Energia gerada por clique (a conta fica em Scripts/calculos/ganhos.gd)
func ganho() -> int:
	return Ganhos.treino(upgrade.level)

## Cultiva a Energia Interna de um treino (valor calculado em ganho())
func cultivar_interna() -> void:
	HandlerInterna.ref.cultivar_interna(ganho())

## Mostra o ganho, a análise detalhada e trava o botão sem Fôlego
func atualizar_info() -> void:
	button.disabled = not HandlerFolego.ref.pode_treinar()
	
	if button.disabled:
		cartao.info.text = "Sem Fôlego. Medite para recuperar."
	else:
		cartao.info.text = "+%s Energia Interna por clique" % ganho()
	
	cartao.detalhes.text = Ganhos.analise_treino(upgrade.level)

## Ativa quando o Botão é pressionado: um treino completo
## 1. gasta Fôlego e interrompe outras ações  2. gera energia  3. arrisca ferimentos
func _on_button_pressed() -> void:
	if HandlerFolego.ref.gastar_treino() != OK:
		return
	
	HandlerAtividade.ref.iniciar("treino")
	var recebido : int = ganho()
	cultivar_interna()
	mostrar_numero_flutuante("+%s" % recebido, Color(0.9, 0.9, 0.9))
	
	## Cada braço ferido ganha o seu aviso, um abaixo do outro
	var ferimentos : Dictionary = HandlerCorpo.ref.arriscar_treino()
	var altura : float = 34.0
	for parte in ferimentos:
		var aviso : String = "-%s %s" % [ferimentos[parte], HandlerCorpo.NOMES_PARTES[parte]]
		mostrar_numero_flutuante(aviso, Color(Ganhos.COR_PENALIDADE), altura)
		altura += 28.0

## Cria um texto no lugar do mouse, que sobe, some e se apaga sozinho
## Cada clique cria uma Label nova, por isso vários podem aparecer juntos
## "altura" desloca o texto para baixo, para o dano não cobrir o ganho
func mostrar_numero_flutuante(texto : String, cor : Color, altura : float = 0.0) -> void:
	var numero : Label = Label.new()
	numero.text = texto
	numero.add_theme_font_size_override("font_size", 22)
	numero.add_theme_color_override("font_color", cor)
	numero.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(numero)
	
	## Posição do mouse, com um pequeno desvio para os números não se empilharem
	numero.position = get_local_mouse_position() + Vector2(randf_range(-30.0, 30.0), -30.0 + altura)
	
	## Tween = animação por código. "set_parallel" faz subir e sumir ao mesmo tempo
	var tween : Tween = numero.create_tween()
	tween.set_parallel(true)
	## Sobe 60 pixels em 0.8 segundo
	tween.tween_property(numero, "position:y", numero.position.y - 60.0, 0.8)
	## Transparência vai até 0 (invisível)
	tween.tween_property(numero, "modulate:a", 0.0, 0.8)
	## "chain" espera a animação acabar, então apaga a Label da memória
	tween.chain().tween_callback(numero.queue_free)

## Funcão que Ativa a visão dessa Cena na Navegação
## Atualiza o texto antes de mostrar, pois o Upgrade pode ter sido comprado
func _on_Pedido_Navegador(requested_view : Interface.Views) -> void:
	if requested_view == view:
		atualizar_info()
		visible = true
		return
	
	visible = false
