class_name MenuConfiguracoes
extends Control
## Janela de Configurações, aberta por cima do jogo
##
## Estrutura (menu_configuracoes.tscn):
## - "Escurecer": escurece o jogo atrás e bloqueia cliques
## - "Abas" (TabContainer): cada filho vira uma aba, e o NOME do nó é o título
##     - Áudio: controles provisórios (desligados) para músicas e efeitos
##     - Jogabilidade: criada por código aqui embaixo; as escolhas ficam salvas
##       (Scripts/data/opcoes.gd)
##     - Salvar e Carregar: botões provisórios (desligados)
##     - Créditos: nomes e licenças (textos editáveis no Inspetor)
## Para criar uma aba nova, basta adicionar um filho em "Abas"
##
## Ícones: propriedade "Texture" (imagens) ou "Icon" (botões) no Inspetor

## Começa escondida e preenche a licença do Godot
## (o texto vem do próprio motor, então fica sempre correto)
func _ready() -> void:
	visible = false
	$Centro/Janela/Margem/Lista/Abas/Créditos/Rolagem/Lista/LicencaGodot.text = Engine.get_license_text()
	_criar_aba_jogabilidade()

## Monta a aba "Jogabilidade", logo depois de "Áudio"
func _criar_aba_jogabilidade() -> void:
	var abas : TabContainer = $Centro/Janela/Margem/Lista/Abas
	var aba : MarginContainer = MarginContainer.new()
	## O nome do nó é o título da aba
	aba.name = "Jogabilidade"
	for lado in ["margin_left", "margin_top", "margin_right", "margin_bottom"]:
		aba.add_theme_constant_override(lado, 20)
	
	var lista : VBoxContainer = VBoxContainer.new()
	lista.add_theme_constant_override("separation", 8)
	aba.add_child(lista)
	
	var caixa : CheckBox = CheckBox.new()
	caixa.text = "Não pausar as ações ao tomar dano de ataques"
	caixa.focus_mode = Control.FOCUS_NONE
	caixa.button_pressed = Opcoes.nao_pausar_no_dano()
	caixa.toggled.connect(func(marcada : bool) -> void: Opcoes.definir_nao_pausar_no_dano(marcada))
	lista.add_child(caixa)
	
	var aviso : Label = Label.new()
	aviso.text = "A coleta e a caçada continuam depois de um ataque. No jogo completo isso será um risco."
	aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	aviso.add_theme_font_size_override("font_size", 14)
	aviso.add_theme_color_override("font_color", Color(0.55, 0.55, 0.55))
	lista.add_child(aviso)
	
	abas.add_child(aba)
	abas.move_child(aba, 1)
	abas.current_tab = 0

## Mostra a janela
func abrir() -> void:
	## Tira o foco de botões atrás da janela (evita ativá-los pelo teclado)
	get_viewport().gui_release_focus()
	visible = true

## Esconde a janela
func fechar() -> void:
	visible = false

## A tecla Esc também fecha
func _unhandled_input(event : InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		fechar()
		get_viewport().set_input_as_handled()

## Ativa quando se clica no "X"
func _on_botao_fechar_pressed() -> void:
	fechar()
