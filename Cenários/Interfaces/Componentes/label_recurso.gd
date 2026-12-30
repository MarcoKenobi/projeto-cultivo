class_name LabelRecurso
extends Label
## Mostra a quantidade de um recurso (Energia Inata, Condicionamento, Concentração)
## Uma única script serve para todos: basta preencher no Inspetor

## Nome do campo em data.gd (ex: "energia_inata")
@export var recurso : String
## Nome mostrado em tela (ex: "Energia Inata")
@export var nome_em_tela : String
## Opcional: campo de data.gd com o limite do recurso (mostra "valor / limite")
@export var campo_limite : String

## Escreve o valor atual e passa a ouvir mudanças do HandlerRecursos
func _ready() -> void:
	atualizar()
	HandlerRecursos.ref.recurso_alterado.connect(atualizar)

## Atualiza o texto para a quantidade atual
func atualizar(_recurso_alterado : String = "") -> void:
	text = "%s : %s" % [nome_em_tela, HandlerRecursos.ref.quantidade(recurso)]
	var limite : int = HandlerRecursos.ref.limite(recurso)
	if not campo_limite.is_empty():
		limite = HandlerRecursos.ref.quantidade(campo_limite)
	if limite >= 0:
		text += " / %s" % limite

## Mostra a dica no padrão do jogo (veja dica.gd)
func _make_custom_tooltip(for_text : String) -> Object:
	return Dica.criar(for_text)
