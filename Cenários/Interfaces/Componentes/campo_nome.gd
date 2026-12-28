class_name CampoNome
extends LineEdit
## Nome do personagem no topo do menu lateral
## Só pode ser editado depois de clicar no lápis; Enter (ou clicar fora) confirma
## O nome fica em Data.nome_personagem, pronto para o futuro Salvar e Carregar
##
## O campo começa com "Editable" desligado e "Focus Mode" em None (no Inspetor)

## Nome usado quando o campo é deixado vazio
const NOME_PADRAO : String = "Meu personagem"

## Botão do lápis, que libera a edição
@export var botao_editar : Button

## Mostra o nome guardado e liga os Signals
func _ready() -> void:
	text = Jogo.ref.data.nome_personagem
	botao_editar.pressed.connect(_editar)
	text_changed.connect(_on_text_changed)
	text_submitted.connect(_on_text_submitted)
	editing_toggled.connect(_on_editing_toggled)
	focus_exited.connect(_confirmar)

## Clique no lápis: libera o campo e seleciona o nome inteiro
func _editar() -> void:
	editable = true
	focus_mode = Control.FOCUS_ALL
	mouse_filter = Control.MOUSE_FILTER_STOP
	edit()
	select_all()

## Guarda o nome a cada letra digitada
func _on_text_changed(novo_nome : String) -> void:
	Jogo.ref.data.nome_personagem = novo_nome

## Enter: confirma
func _on_text_submitted(_nome : String) -> void:
	_confirmar()

## Esc também encerra a edição
func _on_editing_toggled(editando : bool) -> void:
	if not editando:
		_confirmar()

## Trava o campo de novo, sem deixar o nome vazio
func _confirmar() -> void:
	if not editable:
		return
	
	editable = false
	deselect()
	release_focus()
	focus_mode = Control.FOCUS_NONE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	var nome : String = text.strip_edges()
	if nome.is_empty():
		nome = NOME_PADRAO
	
	text = nome
	Jogo.ref.data.nome_personagem = nome

## Clicar em qualquer lugar fora do campo também confirma
func _input(event : InputEvent) -> void:
	if editable and event is InputEventMouseButton and event.pressed:
		if not get_global_rect().has_point(event.global_position):
			_confirmar()
