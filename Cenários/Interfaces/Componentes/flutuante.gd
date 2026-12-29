class_name Flutuante
extends RefCounted
## Texto que aparece no lugar do mouse, anda um pouco, some e se apaga sozinho
## Cada chamada cria uma Label nova, por isso vários podem aparecer juntos
##
## Exemplo: Flutuante.mostrar(user_interface, "+2", Color.WHITE)
## Use como "pai" um nó que cubra a tela toda (a Interface), para o texto aparecer
## mesmo quando a ação é acionada pela barra superior

## "altura" desloca o texto para baixo, para avisos não se cobrirem
static func mostrar(pai : Control, texto : String, cor : Color, altura : float = 0.0) -> void:
	var numero : Label = Label.new()
	numero.text = texto
	numero.add_theme_font_size_override("font_size", 22)
	numero.add_theme_color_override("font_color", cor)
	numero.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pai.add_child(numero)
	
	## Posição do mouse, com um pequeno desvio para os números não se empilharem
	var mouse : Vector2 = pai.get_local_mouse_position()
	## Perto do topo o texto desce, para não sair da tela
	var no_topo : bool = mouse.y < 120.0
	var inicio : float = 20.0 if no_topo else -30.0
	numero.position = mouse + Vector2(randf_range(-30.0, 30.0), inicio + altura)
	
	## Tween = animação por código. "set_parallel" faz andar e sumir ao mesmo tempo
	var tween : Tween = numero.create_tween()
	tween.set_parallel(true)
	var destino : float = numero.position.y + (60.0 if no_topo else -60.0)
	tween.tween_property(numero, "position:y", destino, 0.8)
	## Transparência vai até 0 (invisível)
	tween.tween_property(numero, "modulate:a", 0.0, 0.8)
	## "chain" espera a animação acabar, então apaga a Label da memória
	tween.chain().tween_callback(numero.queue_free)
