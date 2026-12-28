class_name CartaoAcao
extends PanelContainer
## Cartão de UMA ação: botão, barra de andamento, texto e detalhes expansíveis
## As telas de ação dividem o espaço em 4 lugares, e cada lugar recebe um cartão
##
## AÇÃO NOVA: instancie esta cena em um dos lugares da "Grade", preencha o
## Inspetor abaixo, e ligue os sinais do botão no script da tela

## Texto do botão
@export var texto_botao : String
## Ícone do botão
@export var icone_botao : Texture2D
## Dica do botão (padrão de dica.gd)
@export_multiline var dica_botao : String
## Ligado = o botão liga e desliga (como MEDITAR); desligado = um clique por vez
@export var alternavel : bool = false
## Mostra a barra de andamento
@export var mostrar_progresso : bool = false
## Mostra o botão "Ver detalhes"
@export var mostrar_detalhes : bool = false

## Partes do cartão, usadas pelas telas
@onready var botao : Button = $Margem/Conteudo/Botao
@onready var progresso : ProgressBar = $Margem/Conteudo/Progresso
@onready var info : Label = $Margem/Conteudo/Info
@onready var alternar_detalhes : Button = $Margem/Conteudo/AlternarDetalhes
@onready var detalhes : RichTextLabel = $Margem/Conteudo/Detalhes

## Aplica o que foi preenchido no Inspetor
func _ready() -> void:
	botao.text = texto_botao
	botao.icon = icone_botao
	botao.tooltip_text = dica_botao
	botao.toggle_mode = alternavel
	progresso.visible = mostrar_progresso
	alternar_detalhes.visible = mostrar_detalhes
	detalhes.visible = false
	alternar_detalhes.toggled.connect(_on_alternar_detalhes)

## Abre ou fecha os detalhes (ficam abertos até clicar de novo)
func _on_alternar_detalhes(aberto : bool) -> void:
	detalhes.visible = aberto
	alternar_detalhes.text = "Ocultar detalhes" if aberto else "Ver detalhes"
