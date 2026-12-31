class_name TelaExploracao
extends Control
## Tela de Estudo e Exploração
##
## Mesma grade de 4 lugares das outras telas de ação (mantém a aparência igual)
## - Em cima, à esquerda (campos): as ações ao ar livre, uma abaixo da outra
##   - "Explorar os campos": a cada etapa concluída libera uma ação nova
##   - "Coletar ervas": aparece na 1ª etapa
##   - "Tomar água fresca": aparece na 2ª etapa, recupera Vigor rápido
##   As três funcionam como a meditação: liga e desliga, e a barra mostra o andamento
## - Em cima, à direita (ofícios): "Caçar" e "Produzir" (cartao_caca.gd, cartao_preparo.gd)
## - Embaixo, lado a lado: "Estudar" e "Analisar" (cartao_estudo.gd, cartao_analise.gd)
##
## Explorar e coletar gastam Condicionamento Físico para andar mais rápido
## (Scripts/calculos/impulso.gd). Tomar água não gasta

## Segundos de cada ciclo, por ação
const DURACOES : Dictionary = {"explorar": 4.0, "coletar": 3.0, "agua": 1.0}
## Vigor recuperado a cada ciclo tomando água
const FOLEGO_POR_AGUA : int = 5

## Ícones dos botões
const ICONES : Dictionary = {
	"explorar": preload("res://assets/Icons/compass.svg"),
	"coletar": preload("res://assets/Icons/sprout.svg"),
	"agua": preload("res://assets/Icons/glass-water.svg"),
}
const ICONE_PARAR : Texture2D = preload("res://assets/Icons/pause.svg")

##Referência para Interface do Usuário
@export var user_interface : Interface
## Referência para Visão/Views na navegação
@export var view: Interface.Views

## Cartões das ações, guardados pelo nome da ação
@onready var _cartoes : Dictionary = {
	"explorar": $Grade/Campos/Lista/Explorar,
	"coletar": $Grade/Campos/Lista/Coletar,
	"agua": $Grade/Campos/Lista/Agua,
}
## Segundos já passados do ciclo atual (só uma ação acontece por vez)
var _andamento : float = 0.0
## Aceleração por Condicionamento Físico
var _impulso : Impulso = Impulso.new("condicionamento_fisico")

## Ação em andamento ("" = nenhuma)
var _ativa : String = ""
## Um ataque aconteceu (a frase avisa até a próxima coleta)
var _atacado : bool = false

## Liga os sinais, registra os cartões e Faz pedido da Navegação
func _ready() -> void:
	visible = false
	
	user_interface.Pedido_Navegador.connect(_on_Pedido_Navegador)
	for nome in _cartoes:
		var cartao : CartaoAcao = _cartoes[nome]
		cartao.botao.toggled.connect(_on_botao_alternado.bind(nome))
		HandlerAtividade.ref.registrar(nome, cartao)
	
	HandlerAtividade.ref.atividade_iniciada.connect(_on_atividade_iniciada)
	HandlerFolego.ref.folego_alterado.connect(atualizar_info)
	HandlerInventario.ref.inventario_alterado.connect(atualizar_info.unbind(1))
	HandlerEstudo.ref.estudo_alterado.connect(_on_estudo_alterado)
	HandlerEstudo.ref.tema_estudado.connect(_on_tema_estudado)
	## A janela de detalhes mostra quanto Condicionamento resta
	HandlerRecursos.ref.recurso_alterado.connect(atualizar_info.unbind(1))
	atualizar_info()

## Avança a ação em andamento e preenche a barra dela
func _process(delta : float) -> void:
	if not _ativa.is_empty() and not HandlerAtividade.ref.pausada:
		_andamento += delta if _ativa == "agua" else _impulso.avancar(delta)
		if _andamento >= DURACOES[_ativa]:
			_andamento = 0.0
			_on_ciclo_completo()
	
	for nome in _cartoes:
		var andamento : float = 0.0
		if nome == _ativa:
			andamento = _andamento / DURACOES[nome]
		_cartoes[nome].progresso.value = andamento

## Liga ou desliga uma ação
func _on_botao_alternado(ligado : bool, nome : String) -> void:
	if ligado:
		## Primeiro avisa (isso desliga a ação anterior), depois começa a nova
		HandlerAtividade.ref.iniciar(nome)
		_ativa = nome
		if nome == "coletar":
			_atacado = false
		_andamento = 0.0
	elif _ativa == nome:
		_ativa = ""
		_andamento = 0.0
	
	atualizar_info()

## Para quando o personagem começa outra coisa
func _on_atividade_iniciada(iniciada : String) -> void:
	for nome in _cartoes:
		if nome != iniciada:
			_cartoes[nome].botao.button_pressed = false

## Fim de um ciclo: cada ação faz a sua parte e decide se continua
func _on_ciclo_completo() -> void:
	var continuar : bool = true
	match _ativa:
		"explorar":
			## Ao descobrir algo novo, para, para o jogador ver a ação nova
			continuar = not HandlerExploracao.ref.registrar_exploracao()
		"coletar":
			## Um Buggo pode aparecer: o personagem larga a coleta para correr ou lutar
			## (a opção de Jogabilidade permite continuar colhendo)
			if HandlerBuggos.ref.arriscar_ataque():
				_atacado = true
				_flutuar("Buggos!", Color(Ganhos.COR_PENALIDADE))
				continuar = Opcoes.nao_pausar_no_dano()
			else:
				_atacado = false
				var item : String = HandlerExploracao.ref.coletar()
				if not item.is_empty():
					_flutuar("+1 %s" % HandlerInventario.ref.nome(item), HandlerInventario.ref.cor(item))
				continuar = HandlerExploracao.ref.pode_coletar()
		"agua":
			HandlerFolego.ref.recuperar(FOLEGO_POR_AGUA)
			continuar = not HandlerFolego.ref.cheio()
		_:
			return
	
	if continuar:
		atualizar_info()
	else:
		_cartoes[_ativa].botao.button_pressed = false

## Texto que sobe, como os números do Treino: no botão de coletar, ou perto da
## barra superior quando esta tela está escondida
func _flutuar(texto : String, cor : Color) -> void:
	var botao : Button = _cartoes["coletar"].botao
	var ponto : Vector2 = botao.global_position + Vector2(botao.size.x / 2.0 - 40.0, 0.0)
	if not botao.is_visible_in_tree():
		var barra : Control = user_interface.get_node("BarraAcoes")
		ponto = barra.global_position + Vector2(90.0, barra.size.y)
	
	Flutuante.mostrar_em(user_interface, texto, cor, ponto)

## Ajusta botões, frases e o que já está liberado
func atualizar_info() -> void:
	_atualizar_explorar()
	_atualizar_coletar()
	_atualizar_agua()
	
	for nome in ["explorar", "coletar"]:
		_cartoes[nome].detalhes.text = Ganhos.analise_impulso("Condicionamento",
			HandlerRecursos.ref.quantidade("condicionamento_fisico"), DURACOES[nome])

func _atualizar_explorar() -> void:
	var acabou : bool = HandlerExploracao.ref.concluida()
	_atualizar_botao("explorar", "Explorar os campos", acabou)
	
	var info : Label = _cartoes["explorar"].info
	if acabou:
		info.text = "Nada novo por aqui, por enquanto."
	else:
		info.text = "Explorações: %s / %s" % [HandlerExploracao.ref.exploracoes(), HandlerExploracao.ref.meta()]

func _atualizar_coletar() -> void:
	_cartoes["coletar"].visible = HandlerExploracao.ref.ervas_descobertas()
	var sem_espaco : bool = not HandlerExploracao.ref.pode_coletar()
	_atualizar_botao("coletar", "Coletar ervas", sem_espaco)
	
	var info : Label = _cartoes["coletar"].info
	var so_medicinais : bool = not HandlerEstudo.ref.completo("ervas")
	if _atacado:
		info.text = "Ataque de Buggos! Veja o Diário."
	elif sem_espaco and so_medicinais:
		info.text = "Já há ervas o bastante para analisar."
	elif sem_espaco:
		info.text = "Sem espaço no inventário."
	elif not so_medicinais:
		info.text = "Agora você sabe separar o que colhe."
	else:
		var em_maos : int = HandlerInventario.ref.quantidade("ervas")
		info.text = "Ervas: %s / %s" % [em_maos, em_maos + HandlerExploracao.ref.ervas_que_faltam()]

func _atualizar_agua() -> void:
	_cartoes["agua"].visible = HandlerExploracao.ref.agua_descoberta()
	var cheio : bool = HandlerFolego.ref.cheio()
	_atualizar_botao("agua", "Tomar água fresca", cheio)
	
	var info : Label = _cartoes["agua"].info
	if cheio:
		info.text = "Vigor cheio."
	else:
		info.text = "Riacho: +%s de Vigor por segundo" % FOLEGO_POR_AGUA

## Texto, ícone e trava de um botão. Em andamento nunca fica travado
func _atualizar_botao(nome : String, texto : String, travado : bool) -> void:
	var botao : Button = _cartoes[nome].botao
	botao.disabled = travado and not botao.button_pressed
	botao.text = "PARAR" if botao.button_pressed else texto
	botao.icon = ICONE_PARAR if botao.button_pressed else ICONES[nome]

## Avisa quando os Princípios Básicos liberam o "Analisar"
func _on_tema_estudado(tema : String) -> void:
	if tema == "basicos" and HandlerEstudo.ref.completo(tema):
		Flutuante.mostrar(user_interface, "Nova função: Analisar", Color(Ganhos.COR_BONUS))

## Avisa quando uma análise termina, pois coisas podem mudar
func _on_estudo_alterado(item : String) -> void:
	if HandlerEstudo.ref.completo(item):
		var aviso : String = "Análise completa: %s" % HandlerInventario.ref.nome(item)
		Flutuante.mostrar(user_interface, aviso, Color(Ganhos.COR_BONUS))
	
	atualizar_info()

## Aguarda pedido para ativar visão dessa Cena na Navegação
## As ações continuam rodando mesmo com a tela escondida
func _on_Pedido_Navegador(requested_view : Interface.Views) -> void:
	if requested_view == view:
		atualizar_info()
		visible = true
		return
	
	visible = false
