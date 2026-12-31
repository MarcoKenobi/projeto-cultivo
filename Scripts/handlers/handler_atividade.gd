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
## "agua", "estudo", "analise", "preparo", "cacar")
signal atividade_iniciada(nome : String)
## Disparado quando o personagem para para se tratar, e quando volta
signal pausa_alterada

## Ligado durante um tratamento (handler_cura.gd): as ações continuam ligadas,
## mas não avançam, e retomam de onde pararam. Toda ação precisa respeitar
var pausada : bool = false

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

func pausar(valor : bool) -> void:
	if pausada == valor:
		return
	
	pausada = valor
	pausa_alterada.emit()

## Nome da ação contínua ligada agora ("" = nenhuma)
func em_andamento() -> String:
	for nome in _cartoes:
		var atual : CartaoAcao = _cartoes[nome]
		if atual.botao.toggle_mode and atual.botao.button_pressed:
			return nome
	
	return ""
