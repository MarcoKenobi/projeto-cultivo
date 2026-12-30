class_name TelaClicker
extends Control
## Tela de Treino (clicker)
## Treino é a ação "ativa" do jogo: cada clique gasta Fôlego, gera Energia Interna
## e pode ferir um dos braços. Números flutuantes (Componentes/flutuante.gd)
## mostram o que aconteceu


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
	## Comprar habilidade gasta energia: atualiza depois que o nível subir
	HandlerInterna.ref.interna_consumida.connect(atualizar_info.unbind(1), CONNECT_DEFERRED)
	## Para a barra superior poder mostrar e acionar o treino
	HandlerAtividade.ref.registrar("treino", cartao)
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
		cartao.info.text = "Sem Fôlego. Descanse."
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
	HandlerRecursos.ref.contar_treino()
	Flutuante.mostrar(user_interface, "+%s" % recebido, Color(0.9, 0.9, 0.9))
	
	## Cada braço ferido ganha o seu aviso, um abaixo do outro
	var ferimentos : Dictionary = HandlerCorpo.ref.arriscar_treino()
	var altura : float = 34.0
	for parte in ferimentos:
		var aviso : String = "-%s %s" % [ferimentos[parte], HandlerCorpo.NOMES_PARTES[parte]]
		Flutuante.mostrar(user_interface, aviso, Color(Ganhos.COR_PENALIDADE), altura)
		altura += 28.0

## Funcão que Ativa a visão dessa Cena na Navegação
## Atualiza o texto antes de mostrar, pois o Upgrade pode ter sido comprado
func _on_Pedido_Navegador(requested_view : Interface.Views) -> void:
	if requested_view == view:
		atualizar_info()
		visible = true
		return
	
	visible = false
