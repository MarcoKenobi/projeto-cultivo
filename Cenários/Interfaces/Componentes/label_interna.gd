class_name LabelInterna
extends Label
## Mostra a quantidade atual de Energia Interna
## Enquanto transborda, fica em âmbar e avisa na linha de baixo. A Capacidade não é mostrada: o
## jogador a percebe pelo vazamento, e ganha a dica depois da primeira vez

const COR_TRANSBORDANDO : Color = Color(0.92, 0.72, 0.45)
const DICA_VAZAMENTO : String = "Parece que meu corpo não consegue conter mais energia que isso por enquanto, e está deixando ela transbordar... que desperdício."

## Dica escrita na cena, sem o aviso do vazamento
var _dica_base : String

## Conexão com os Signals do handler_interna
func _ready() -> void:
	_dica_base = tooltip_text
	HandlerInterna.ref.interna_cultivada.connect(update_text)
	HandlerInterna.ref.interna_consumida.connect(update_text)
	HandlerInterna.ref.interna_vazou.connect(update_text)
	HandlerInterna.ref.vazamento_sentido.connect(update_text)
	HandlerReinos.ref.estagio_alterado.connect(update_text.unbind(1))
	update_text()

## Atualiza o texto para a quantidade atual de Energia interna
func update_text(_quantity : int = -1) -> void:
	text = "Energia Interna : %s" % HandlerInterna.ref.interna()
	
	if HandlerInterna.ref.interna() > HandlerReinos.ref.capacidade():
		text += "\ntransbordando"
		add_theme_color_override("font_color", COR_TRANSBORDANDO)
	else:
		remove_theme_color_override("font_color")
	
	if Jogo.ref.data.sentiu_vazamento:
		## O aviso entra na explicação, antes da frase entre aspas
		var corte : int = _dica_base.find("\n\"")
		if corte >= 0:
			tooltip_text = _dica_base.substr(0, corte) + "\n" + DICA_VAZAMENTO + _dica_base.substr(corte)
		else:
			tooltip_text = _dica_base + "\n" + DICA_VAZAMENTO

## Mostra a dica no padrão do jogo (veja dica.gd)
func _make_custom_tooltip(for_text : String) -> Object:
	return Dica.criar(for_text)
