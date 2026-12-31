class_name BotaoComDica
extends Button
## Botão com a caixa de dica no padrão do jogo (veja dica.gd)
## O texto continua sendo escrito no "Tooltip Text" do Inspetor
##
## ÍCONES: o ícone de um botão fica na propriedade "Icon" do Inspetor.
## Para trocar, arraste outro arquivo de res://assets/Icons/ para "Icon".
## (lista completa em res://assets/Icons/GUIA_ICONES.md)

## Troca a dica padrão do Godot pela caixa personalizada
func _make_custom_tooltip(for_text : String) -> Object:
	## Botão sem dica: sem isto aparece uma caixa preta vazia
	if for_text.is_empty():
		return null
	
	return Dica.criar(for_text)
