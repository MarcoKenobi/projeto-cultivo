class_name MenuConfiguracoes
extends Control
## Janela de Configurações, aberta por cima do jogo
##
## Estrutura (menu_configuracoes.tscn):
## - "Escurecer": escurece o jogo atrás e bloqueia cliques
## - "Abas" (TabContainer): cada filho vira uma aba, e o NOME do nó é o título
##     - Áudio: controles provisórios (desligados) para músicas e efeitos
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
