class_name HandlerAtividade
extends Node
## Garante que o personagem faça uma coisa de cada vez
##
## Toda ação avisa quando começa (iniciar), e as ações demoradas ouvem o aviso
## para parar. Ex: treinar interrompe a meditação e a exploração
## Ação nova: chame iniciar() com um nome novo, e pare a sua quando ouvir outro nome
##
## Cada ação também registra o seu cartão (registrar), para a barra superior
## poder mostrar e acionar as ações recentes de qualquer tela

## A Referência única desse Handler
static var ref : HandlerAtividade

## O Check único desse Handler
func _enter_tree() -> void:
	if not ref:
		ref = self
		return
	
	queue_free()

## Disparado quando uma ação começa ("treino", "meditacao", "explorar", "coletar",
## "agua", "estudo")
signal atividade_iniciada(nome : String)

## Cartão de cada ação, guardado pelo nome
var _cartoes : Dictionary = {}

## Guarda o cartão de uma ação
func registrar(nome : String, novo : CartaoAcao) -> void:
	_cartoes[nome] = novo

## Retorna o cartão de uma ação (null se não existir)
func cartao(nome : String) -> CartaoAcao:
	return _cartoes.get(nome)

## Avisa que uma ação começou
func iniciar(nome : String) -> void:
	atividade_iniciada.emit(nome)
