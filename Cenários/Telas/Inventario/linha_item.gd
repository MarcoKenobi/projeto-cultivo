class_name LinhaItem
extends HBoxContainer
## Uma linha do Inventário: ícone, nome e "quantidade / máximo", com dica

## Monta a linha para um item de HandlerInventario.ITENS
func montar(item : String) -> void:
	var dados : Dictionary = HandlerInventario.ITENS[item]
	add_theme_constant_override("separation", 12)
	mouse_filter = Control.MOUSE_FILTER_STOP
	
	## A dica já traz tags, toxicidade e a versão depois do estudo
	tooltip_text = HandlerInventario.ref.dica(item)
	
	var icone : TextureRect = TextureRect.new()
	icone.texture = dados["icone"]
	## Os ícones são brancos: modulate os pinta sem precisar de outro arquivo
	icone.modulate = HandlerInventario.ref.cor(item)
	icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icone.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icone.custom_minimum_size = Vector2(20, 20)
	icone.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(icone)
	
	var nome : Label = Label.new()
	nome.text = dados["nome"]
	nome.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(nome)
	
	var valor : Label = Label.new()
	valor.text = "%s / %s" % [HandlerInventario.ref.quantidade(item), HandlerInventario.ref.maximo(item)]
	add_child(valor)

## Mostra a dica no padrão do jogo (veja dica.gd)
func _make_custom_tooltip(for_text : String) -> Object:
	return Dica.criar(for_text)
