class_name TesteClicker
extends Control
## O primeiro teste de clicker
## Treino é a ação "ativa" do jogo: cada clique gera Energia Interna
## e mostra um número flutuante como resposta visual


## Botão de treino
@export var button : Button

##Referência para Interface do Usuário
@export var user_interface : TesteInterface
## Referência para Visão/Views na navegação
@export var view: TesteInterface.Views

## Upgrade que define a força do treino
var upgrade : UpgradeClicker01



## Atualiza a Label se ao inicia e Faz pedido da Navegação
## Também cria o Upgrade e escreve o ganho por clique
func _ready() -> void:
	
	## EX: NENHUM visível primeiro - é só trocar pra true
	visible = false
	
	upgrade = UpgradeClicker01.new()
	user_interface.Pedido_Navegador.connect(_on_Pedido_Navegador)
	atualizar_info()


## Cultivar 1 Energia Interna e
## somar o bônus do Upgrade (1 + nível, calculado em power())
func cultivar_interna() -> void:
	HandlerInterna.ref.cultivar_interna(upgrade.power())

## Mostra quanto cada clique gera (Label "Info", abaixo do botão)
func atualizar_info() -> void:
	$Info.text = "+%s Energia Interna por clique" % upgrade.power()

## Ativa quando o Botão é pressionado
func _on_button_pressed() -> void:
	cultivar_interna()
	mostrar_numero_flutuante(upgrade.power())

## Cria um "+N" no lugar do mouse, que sobe, some e se apaga sozinho
## Cada clique cria uma Label nova, por isso vários podem aparecer juntos
func mostrar_numero_flutuante(quantity : int) -> void:
	var numero : Label = Label.new()
	numero.text = "+%s" % quantity
	numero.add_theme_font_size_override("font_size", 22)
	add_child(numero)
	
	## Posição do mouse, com um pequeno desvio para os números não se empilharem
	numero.position = get_local_mouse_position() + Vector2(randf_range(-30.0, 30.0), -30.0)
	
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
func _on_Pedido_Navegador(requested_view : TesteInterface.Views) -> void:
	if requested_view == view:
		atualizar_info()
		visible = true
		return
	
	visible = false
