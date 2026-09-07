class_name Jogo
extends Node
## Nó Principal do jogo

## A Referência única do jogo 
static var ref : Jogo

## O Check único do jogo
func _singleton_check() -> void:
	if not ref:
		ref = self
		return
	
	queue_free()

## Aqui ficam os Dados para Salvar e Carregar
var data : Data

## Check único e inicialização de dados
func _enter_tree() -> void:
	_singleton_check()
	data = Data.new()
