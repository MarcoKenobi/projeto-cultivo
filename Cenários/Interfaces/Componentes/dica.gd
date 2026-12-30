class_name Dica
extends RefCounted
## Monta a caixa de dica (tooltip) no padrão do jogo
##
## COMO ESCREVER UMA DICA (no campo "Tooltip Text" do Inspetor):
##     Frase que explica a mecânica.
##     "Frase de alguém do mundo do jogo, entre aspas."
## A primeira linha que COMEÇA com aspas vira a frase em itálico, menor.
## Não precisa quebrar linhas longas à mão, isso é feito aqui.
##
## Para um nó usar esse padrão, o script dele precisa da função:
##     func _make_custom_tooltip(for_text : String) -> Object:
##         return Dica.criar(for_text)
## Botões: basta usar o script "botao_com_dica.gd"

## Largura máxima, em letras por linha (aumente para caixas mais largas)
const LETRAS_POR_LINHA : int = 46
## Tamanho da fonte da explicação
const TAMANHO_EXPLICACAO : int = 16
## Tamanho da fonte da frase entre aspas
const TAMANHO_FRASE : int = 15
## Fontes do sistema usadas na dica (a primeira que existir)
const FONTES : PackedStringArray = ["Segoe UI", "Noto Sans", "sans-serif"]
## Uma linha que começa com esta marca vira um rótulo (ex: "Consumível"),
## pequeno e azul, no canto de baixo da caixa
const MARCA_ROTULO : String = "§"
const TAMANHO_ROTULO : int = 12
const COR_ROTULO : Color = Color(0.55, 0.78, 1.0)

## Cria a caixa: explicação em cima, frase em itálico embaixo
static func criar(texto : String) -> Control:
	var explicacao : String = texto
	var frase : String = ""
	var rotulo : String = ""
	
	## Separa o rótulo, que fica sempre no fim do texto
	var marca : int = texto.find("\n" + MARCA_ROTULO)
	if marca >= 0:
		rotulo = texto.substr(marca + 2)
		texto = texto.substr(0, marca)
		explicacao = texto
	
	## Procura onde começa uma linha com aspas
	var corte : int = texto.find("\n\"")
	if corte >= 0:
		explicacao = texto.substr(0, corte)
		frase = texto.substr(corte + 1)
	
	var caixa : VBoxContainer = VBoxContainer.new()
	caixa.add_theme_constant_override("separation", 8)
	caixa.add_child(_texto(explicacao, TAMANHO_EXPLICACAO, Color(0.9, 0.9, 0.9)))
	
	if not frase.is_empty():
		var label : Label = _texto(frase, TAMANHO_FRASE, Color(0.65, 0.65, 0.65))
		label.add_theme_font_override("font", _fonte(true))
		caixa.add_child(label)
	
	if not rotulo.is_empty():
		var canto : Label = _texto(rotulo, TAMANHO_ROTULO, COR_ROTULO)
		canto.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		caixa.add_child(canto)
	
	return caixa

## Cria uma Label da dica com tamanho e cor
static func _texto(texto : String, tamanho : int, cor : Color) -> Label:
	var label : Label = Label.new()
	label.text = _quebrar_linhas(texto.strip_edges())
	label.add_theme_font_size_override("font_size", tamanho)
	label.add_theme_color_override("font_color", cor)
	label.add_theme_font_override("font", _fonte(false))
	return label

## Fonte da dica. "MSDF" mantém as letras nítidas mesmo com a tela redimensionada
static func _fonte(italico : bool) -> SystemFont:
	var fonte : SystemFont = SystemFont.new()
	fonte.font_names = FONTES
	fonte.font_italic = italico
	fonte.multichannel_signed_distance_field = true
	return fonte

## Quebra o texto entre palavras, para a dica não atravessar a tela
static func _quebrar_linhas(texto : String) -> String:
	var linhas : PackedStringArray = PackedStringArray()
	
	for paragrafo in texto.split("\n"):
		var linha : String = ""
		for palavra in paragrafo.split(" ", false):
			if linha.is_empty():
				linha = palavra
			elif linha.length() + 1 + palavra.length() <= LETRAS_POR_LINHA:
				linha += " " + palavra
			else:
				linhas.append(linha)
				linha = palavra
		linhas.append(linha)
	
	return "\n".join(linhas)
