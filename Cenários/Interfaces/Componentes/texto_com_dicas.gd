class_name TextoComDicas
extends RichTextLabel
## Texto em que os termos marcados com [hint=chave] mostram uma explicação
## ao passar o mouse, na caixa padrão do jogo (veja glossario.gd e dica.gd)

func _make_custom_tooltip(for_text : String) -> Object:
	return Dica.criar(Glossario.texto(for_text))
