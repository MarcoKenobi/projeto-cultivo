class_name TelaUpgrades
extends Control
## Tela de Habilidades
##
## Cada habilidade é um nó dentro de "Margem/Layout/Rolagem/Lista" (upgrades.tscn),
## e cada nó é uma LinhaUpgrade, que cuida da própria compra (linha_upgrade.gd)
## A ordem dos nós é a ordem em tela
## Ao rodar, os cartões são agrupados por "categoria" (definida no script de cada
## Upgrade), em duas colunas. Categoria nova vira uma seção nova sozinha
##
## PARA CRIAR UMA HABILIDADE:
## 1. Em res://Scripts/upgrades/, duplique um script e troque o "class_name" e os valores
## 2. Em data.gd, crie um campo com o mesmo nome do "data_key"
## 3. Em upgrades.tscn, selecione uma linha, aperte Ctrl+D e renomeie
## 4. No Inspetor, arraste o novo script para "Upgrade Script"
## (e preencha a "categoria" no _init() do script)
## 5. Use o efeito dele onde for preciso (ex: power() em clicker.gd)

##Referência para Interface do Usuário
@export var user_interface : Interface
## Referência para Visão/Views na navegação
@export var view: Interface.Views

## Colunas de cartões em cada seção
const COLUNAS : int = 2

@onready var lista : VBoxContainer = $Margem/Layout/Rolagem/Lista

## Atualiza a visibilidade ao inicia e Faz pedido da Navegação
func _ready() -> void:
	
	## EX: NENHUM visível primeiro - é só trocar pra true
	visible = false
	
	user_interface.Pedido_Navegador.connect(_on_Pedido_Navegador)
	_agrupar()

## Move cada cartão para a grade da sua categoria
func _agrupar() -> void:
	var grades : Dictionary = {}
	for linha in lista.get_children():
		if not linha is LinhaUpgrade:
			continue
		var categoria : String = linha.upgrade.categoria
		if not grades.has(categoria):
			grades[categoria] = _criar_secao(categoria)
		lista.remove_child(linha)
		grades[categoria].add_child(linha)

## Título da categoria e a grade onde os cartões entram
func _criar_secao(categoria : String) -> GridContainer:
	var titulo : Label = Label.new()
	titulo.text = categoria.to_upper()
	titulo.add_theme_font_size_override("font_size", 13)
	titulo.add_theme_color_override("font_color", Color(0.62, 0.62, 0.62))
	lista.add_child(titulo)
	
	var grade : GridContainer = GridContainer.new()
	grade.columns = COLUNAS
	grade.add_theme_constant_override("h_separation", 8)
	grade.add_theme_constant_override("v_separation", 8)
	lista.add_child(grade)
	return grade

## Funcão que Ativa a visão dessa Cena na Navegação
func _on_Pedido_Navegador(requested_view : Interface.Views) -> void:
	if requested_view == view:
		visible = true
		return
	
	visible = false
