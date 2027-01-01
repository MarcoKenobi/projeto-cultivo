class_name TelaCorpo
extends Control
## Tela de Corpo e Saúde: mostra a durabilidade de cada parte do corpo
##
## As linhas são criadas sozinhas a partir de "NOMES_PARTES" (handler_corpo.gd),
## então uma parte nova aparece aqui sem editar a cena
## As regras de dano e cura ficam no HandlerCorpo e no HandlerCura
##
## Tratamentos: escolha um curativo e clique em "Aplicar" na parte ferida, ou
## escolha um item e clique em "Consumir". Nada vem escolhido
## O curativo só aparece quando há ferimento. A linha "Item" fica sempre em tela
## depois que o personagem tem o primeiro consumível (a quantidade vai no menu)

##Referência para Interface do Usuário
@export var user_interface : Interface
## Referência para Visão/Views na navegação
@export var view: Interface.Views

## Largura de cada lado da barra, e largura da barra por ponto de limite
const LARGURA_LADO : int = 200
const PIXELS_POR_PONTO : float = 2.4

## Lista onde as linhas entram
@onready var lista : VBoxContainer = $Centro/Layout/Partes
## Texto com os efeitos dos ferimentos
@onready var efeitos : RichTextLabel = $Centro/Layout/Efeitos

## Barra e número de cada parte, guardados pelo nome da parte
var _barras : Dictionary = {}
var _valores : Dictionary = {}
## Botão "Aplicar" de cada parte
var _botoes : Dictionary = {}
## Escolha do curativo e da bebida, e os itens de cada menu
var _linha_curativo : HBoxContainer
var _linha_bebida : HBoxContainer
var _seletor_curativo : OptionButton
var _seletor_bebida : OptionButton
var _curativos : Array[String] = []
var _bebidas : Array[String] = []
var _botao_beber : Button
## Andamento do tratamento
var _frase_tratamento : Label
var _barra_tratamento : ProgressBar
## Preenchimento vermelho usado nas partes feridas
var _barra_ferida : StyleBoxFlat

## Cria as linhas, ouve o corpo e Faz pedido da Navegação
func _ready() -> void:
	visible = false
	
	_barra_ferida = StyleBoxFlat.new()
	_barra_ferida.bg_color = Color(Ganhos.COR_PENALIDADE)
	
	for parte in HandlerCorpo.NOMES_PARTES:
		_criar_linha(parte)
	
	_criar_tratamentos()
	
	HandlerCorpo.ref.saude_alterada.connect(atualizar.unbind(2))
	HandlerInventario.ref.inventario_alterado.connect(atualizar.unbind(1))
	HandlerCura.ref.cura_alterada.connect(atualizar)
	HandlerToxicidade.ref.toxicidade_alterada.connect(atualizar)
	user_interface.Pedido_Navegador.connect(_on_Pedido_Navegador)
	atualizar()

## Uma linha: nome da parte, barra e "vida / limite"
## Os dois lados da barra têm a mesma largura, então ela fica no centro da tela
## e cresce para os dois lados quando o limite aumentar
func _criar_linha(parte : String) -> void:
	var linha : HBoxContainer = HBoxContainer.new()
	linha.add_theme_constant_override("separation", 12)
	linha.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	## Altura fixa: a linha não muda quando o botão aparece ou some
	linha.custom_minimum_size = Vector2(0, 30)
	
	var nome : Label = Label.new()
	nome.text = HandlerCorpo.NOMES_PARTES[parte]
	nome.custom_minimum_size = Vector2(LARGURA_LADO, 0)
	nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	linha.add_child(nome)
	
	var barra : ProgressBar = ProgressBar.new()
	barra.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	barra.show_percentage = false
	linha.add_child(barra)
	
	var lado : HBoxContainer = HBoxContainer.new()
	lado.custom_minimum_size = Vector2(LARGURA_LADO, 0)
	lado.add_theme_constant_override("separation", 10)
	linha.add_child(lado)
	
	var valor : Label = Label.new()
	valor.custom_minimum_size = Vector2(60, 0)
	lado.add_child(valor)
	
	var aplicar : Button = _criar_botao(130)
	aplicar.text = "Aplicar"
	aplicar.pressed.connect(_on_aplicar.bind(parte))
	lado.add_child(aplicar)
	_botoes[parte] = aplicar
	
	lista.add_child(linha)
	_barras[parte] = barra
	_valores[parte] = valor

## Menus de curativo e bebida, e o andamento do tratamento
func _criar_tratamentos() -> void:
	_linha_curativo = _criar_linha_menu("Curativo:")
	_seletor_curativo = _criar_seletor(_linha_curativo)
	
	_linha_bebida = _criar_linha_menu("Item:")
	_seletor_bebida = _criar_seletor(_linha_bebida)
	_botao_beber = _criar_botao(100)
	_botao_beber.text = "Consumir"
	_botao_beber.pressed.connect(_on_beber)
	_linha_bebida.add_child(_botao_beber)
	
	_frase_tratamento = Label.new()
	_frase_tratamento.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_frase_tratamento.add_theme_font_size_override("font_size", 14)
	lista.add_child(_frase_tratamento)
	
	_barra_tratamento = ProgressBar.new()
	_barra_tratamento.custom_minimum_size = Vector2(260, 8)
	_barra_tratamento.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_barra_tratamento.max_value = 1.0
	_barra_tratamento.step = 0.001
	_barra_tratamento.show_percentage = false
	lista.add_child(_barra_tratamento)

func _criar_linha_menu(titulo : String) -> HBoxContainer:
	var linha : HBoxContainer = HBoxContainer.new()
	linha.add_theme_constant_override("separation", 10)
	linha.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var nome : Label = Label.new()
	nome.text = titulo
	nome.custom_minimum_size = Vector2(80, 0)
	nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	linha.add_child(nome)
	lista.add_child(linha)
	return linha

func _criar_seletor(linha : HBoxContainer) -> OptionButton:
	var seletor : OptionButton = OptionButton.new()
	seletor.focus_mode = Control.FOCUS_NONE
	seletor.custom_minimum_size = Vector2(280, 30)
	seletor.item_selected.connect(_on_item_escolhido)
	linha.add_child(seletor)
	return seletor

## Botão pequeno com a dica no padrão do jogo
func _criar_botao(largura : int) -> Button:
	var botao : Button = BotaoComDica.new()
	botao.custom_minimum_size = Vector2(largura, 30)
	botao.focus_mode = Control.FOCUS_NONE
	botao.add_theme_font_size_override("font_size", 13)
	return botao

## Item escolhido em um menu ("" se nenhum)
func _escolhido(seletor : OptionButton, itens : Array[String]) -> String:
	if seletor.selected < 0 or seletor.selected >= itens.size():
		return ""
	
	return itens[seletor.selected]

## Refaz um menu só quando a lista muda, mantendo a escolha
func _preencher(seletor : OptionButton, antigos : Array[String], novos : Array[String], convite : String) -> Array[String]:
	var anterior : String = _escolhido(seletor, antigos)
	if novos != antigos:
		seletor.clear()
		for item in novos:
			seletor.add_item(HandlerInventario.ref.nome(item))
		seletor.select(novos.find(anterior))
	
	## A quantidade aparece no próprio menu; a descrição fica no botão ao lado
	for i in novos.size():
		seletor.set_item_text(i, "%s  ×%s" % [HandlerInventario.ref.nome(novos[i]), HandlerInventario.ref.quantidade(novos[i])])
	
	seletor.disabled = novos.is_empty()
	if seletor.selected < 0:
		seletor.text = "Nada no inventário" if novos.is_empty() else convite
	
	return novos

func _on_item_escolhido(_indice : int) -> void:
	atualizar()

func _on_aplicar(parte : String) -> void:
	HandlerCura.ref.usar(_escolhido(_seletor_curativo, _curativos), parte)

func _on_beber() -> void:
	HandlerCura.ref.usar(_escolhido(_seletor_bebida, _bebidas))

## O andamento do tratamento muda a cada quadro
func _process(_delta : float) -> void:
	if HandlerCura.ref.ocupado():
		_barra_tratamento.value = HandlerCura.ref.andamento()

## Menus, botões e quem aparece
func _atualizar_tratamentos() -> void:
	_curativos = _preencher(_seletor_curativo, _curativos,
		HandlerCura.ref.disponiveis("curativo"), "Escolha um curativo")
	_bebidas = _preencher(_seletor_bebida, _bebidas,
		HandlerCura.ref.disponiveis("bebida"), "Escolha o que consumir")
	
	var ha_ferida : bool = HandlerCura.ref.ha_ferimento()
	var ocupado : bool = HandlerCura.ref.ocupado()
	var curativo : String = _escolhido(_seletor_curativo, _curativos)
	var bebida : String = _escolhido(_seletor_bebida, _bebidas)
	
	_linha_curativo.visible = ha_ferida and not _curativos.is_empty()
	_linha_bebida.visible = HandlerCura.ref.ja_teve("bebida")
	
	for parte in _botoes:
		var botao : Button = _botoes[parte]
		var tratando : bool = HandlerCura.ref.parte_tratada() == parte
		botao.visible = tratando or (HandlerCorpo.ref.ferida(parte) and not _curativos.is_empty())
		botao.text = "Aplicando..." if tratando else "Aplicar"
		botao.disabled = not HandlerCura.ref.pode_usar(curativo, parte)
		botao.tooltip_text = "Escolha um curativo abaixo." if curativo.is_empty() \
			else HandlerInventario.ref.dica(curativo)
	
	_botao_beber.disabled = not HandlerCura.ref.pode_usar(bebida)
	if _bebidas.is_empty():
		_botao_beber.tooltip_text = "Você não tem nada para consumir."
	elif bebida.is_empty():
		_botao_beber.tooltip_text = "Escolha um item ao lado."
	elif not ha_ferida and not HandlerCura.ref.incerto(bebida):
		_botao_beber.tooltip_text = "Sem ferimentos: seria um desperdício."
	else:
		_botao_beber.tooltip_text = HandlerInventario.ref.dica(bebida)
	
	_frase_tratamento.visible = ocupado
	_barra_tratamento.visible = ocupado
	_frase_tratamento.text = HandlerCura.ref.descricao()

## Atualiza barras, números e o resumo dos efeitos
## Partes feridas ficam em vermelho
func atualizar() -> void:
	_atualizar_tratamentos()
	
	for parte in _barras:
		var vida : int = HandlerCorpo.ref.vida(parte)
		var limite : int = HandlerCorpo.ref.limite(parte)
		var barra : ProgressBar = _barras[parte]
		var valor : Label = _valores[parte]
		
		## A largura da barra acompanha o limite da parte
		barra.custom_minimum_size = Vector2(limite * PIXELS_POR_PONTO, 10)
		barra.max_value = limite
		barra.value = vida
		valor.text = "%s / %s" % [vida, limite]
		
		if HandlerCorpo.ref.ferida(parte):
			barra.add_theme_stylebox_override("fill", _barra_ferida)
			valor.add_theme_color_override("font_color", Color(Ganhos.COR_PENALIDADE))
		else:
			barra.remove_theme_stylebox_override("fill")
			valor.remove_theme_color_override("font_color")
	
	var texto : String = "Nenhuma desvantagem ativa."
	if Ganhos.perda_bracos() > 0.0:
		texto = Ganhos.penalidade("Braços feridos: -%s%% de Energia Interna no Treino" % Ganhos.numero(Ganhos.perda_bracos()))
		for parte in HandlerCorpo.ref.bracos_inutilizados():
			texto += "\n" + Ganhos.penalidade("%s inutilizado" % HandlerCorpo.NOMES_PARTES[parte])
	
	## A toxicidade só aparece quando existe
	var toxico : int = HandlerToxicidade.ref.toxicidade()
	if toxico > 0:
		var linha : String = "Toxicidade no sangue: %s%%" % toxico
		if HandlerToxicidade.ref.impuro():
			linha = Ganhos.penalidade("%s — %s: -%s%% de Energia Interna" % [linha, HandlerToxicidade.NOME_ESTADO,
				roundi(HandlerToxicidade.PENALIDADE_GERACAO * 100.0)])
		else:
			linha += "  (meditar ajuda a expurgar)"
		texto = linha if texto == "Nenhuma desvantagem ativa." else texto + "\n" + linha
	
	efeitos.text = "[center]%s[/center]" % texto

## Funcão que Ativa a visão dessa Cena na Navegação
func _on_Pedido_Navegador(requested_view : Interface.Views) -> void:
	visible = requested_view == view
