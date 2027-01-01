class_name PainelRecursos
extends VBoxContainer
## Organiza os recursos do menu lateral
## - Cada um só aparece quando passa a existir para o personagem, e fica
## - A ordem em tela é a de ORDEM (a ordem em que são liberados)
## - Os que passam de LINHAS_INTEIRAS dividem a linha em duas colunas, quando
##   há pelo menos dois deles (só ícone e número; o nome vai para a dica)
## - Na primeira vez que a energia vaza, abre o pensamento do personagem
##
## RECURSO NOVO: crie a linha na cena, ponha o nome do nó em ORDEM e o campo de
## data.gd em CHAVES. Se só aparece depois de algo especial, ajuste _surgiu()

## Nomes dos nós, na ordem em tela
const ORDEM : Array[String] = ["Inata", "Folego", "Energia", "Concentracao", "Condicionamento"]
## Campo de data.gd de cada linha
const CHAVES : Dictionary = {
	"Inata": "energia_inata",
	"Folego": "folego",
	"Energia": "interna",
	"Concentracao": "concentracao",
	"Condicionamento": "condicionamento_fisico",
}
## Quantas posições do começo de ORDEM sempre ocupam a linha toda
## (com a Saciedade, passe para 4)
const LINHAS_INTEIRAS : int = 3

var _linhas : Dictionary = {}
## Grade das linhas divididas
var _pares : GridContainer

func _ready() -> void:
	for nome in ORDEM:
		_linhas[nome] = get_node(nome)
	
	_pares = GridContainer.new()
	_pares.columns = 2
	_pares.add_theme_constant_override("h_separation", 12)
	_pares.add_theme_constant_override("v_separation", 4)
	add_child(_pares)
	
	HandlerFolego.ref.folego_alterado.connect(atualizar)
	HandlerRecursos.ref.recurso_alterado.connect(atualizar.unbind(1))
	HandlerInterna.ref.interna_cultivada.connect(atualizar.unbind(1))
	HandlerInterna.ref.interna_consumida.connect(atualizar.unbind(1))
	HandlerInterna.ref.vazamento_sentido.connect(_on_vazamento_sentido)
	atualizar()

## Retorna se o recurso já passou a existir para o personagem
func _surgiu(chave : String) -> bool:
	match chave:
		"energia_inata":
			## Nasce com o personagem
			return true
		"folego":
			return HandlerFolego.ref.folego() < HandlerFolego.ref.maximo()
	
	return Jogo.ref.data.get(chave) > 0

## Revela o que surgiu e arruma a ordem e as colunas
func atualizar() -> void:
	var revelados : Array = Jogo.ref.data.recursos_revelados
	var divididos : Array[String] = []
	for i in ORDEM.size():
		var nome : String = ORDEM[i]
		var chave : String = CHAVES[nome]
		var linha : Control = _linhas[nome]
		var novo : bool = not chave in revelados and _surgiu(chave)
		if novo:
			revelados.append(chave)
		linha.visible = chave in revelados
		if novo:
			## Aparece aos poucos, para o jogador notar
			linha.modulate.a = 0.0
			linha.create_tween().tween_property(linha, "modulate:a", 1.0, 0.8)
		if linha.visible and i >= LINHAS_INTEIRAS:
			divididos.append(nome)
	
	var usar_colunas : bool = divididos.size() >= 2
	_pares.visible = usar_colunas
	for nome in ORDEM:
		var linha : Control = _linhas[nome]
		var em_par : bool = usar_colunas and nome in divididos
		var destino : Node = _pares if em_par else self
		if linha.get_parent() != destino:
			linha.reparent(destino)
		## Cada um vai para o fim, o que deixa todos na ordem certa
		destino.move_child(linha, -1)
		for filho in linha.get_children():
			if filho is LabelRecurso and filho.compacto != em_par:
				filho.compacto = em_par
	
	move_child(_pares, -1)

## Acontece uma única vez
func _on_vazamento_sentido() -> void:
	CaixaPensamento.mostrar(owner if owner != null else self,
		"\"%s\"" % LabelInterna.DICA_VAZAMENTO,
		"A Energia Interna acima do que o corpo contém vaza, cada vez mais depressa.")
