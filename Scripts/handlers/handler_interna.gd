class_name HandlerInterna
extends Node
## Gerencia Energia interna, o vazamento e os Signals relacionados
##
## O corpo contém até a Capacidade da camada (HandlerReinos). Dá para passar dela,
## mas o excesso vaza, cada vez mais depressa (Progressao.vazamento_por_segundo)
## Em tela a energia é sempre um número inteiro; as frações ficam guardadas aqui

## A Referência única desse Handler
static var ref : HandlerInterna

## Parte quebrada da energia (entre 0 e 1), que ainda não aparece em tela
var _fracao : float = 0.0

## O Check único desse Handler
func _enter_tree() -> void:
	if not ref:
		ref = self
		return
	
	queue_free()

## Disparado quando Energia Interna é cultivada
signal interna_cultivada(quantity : int)
## Disparado quando Energia Interna é consumida
signal interna_consumida(quantity : int)
## Disparado quando o vazamento muda o número em tela
signal interna_vazou
## Disparado na primeira vez que a energia vaza
signal vazamento_sentido

## Retorna o valor de Energia Interna
func interna() -> int:
	return Jogo.ref.data.interna

## Valor com as frações
func exata() -> float:
	return Jogo.ref.data.interna + _fracao

## Retorna se o corpo está repleto (daí em diante a Meditação rende menos)
func transbordando() -> bool:
	return interna() >= HandlerReinos.ref.capacidade()

## Gera Energia Interna e Progresso de Cultivo. "calma" = veio da Meditação,
## que rende menos acima da Capacidade. Retorna quanto entrou no corpo
func cultivar_interna(quantity : float, calma : bool = false) -> float:
	if quantity <= 0.0:
		return 0.0
	
	var abaixo : float = clampf(HandlerReinos.ref.capacidade() - exata(), 0.0, quantity)
	var acima : float = quantity - abaixo
	var entrou : float = abaixo + acima * (Progressao.MEDITACAO_ACIMA if calma else 1.0)
	_definir(exata() + entrou)
	HandlerReinos.ref.progredir(abaixo + acima * Progressao.PC_ACIMA)
	interna_cultivada.emit(roundi(entrou))
	
	return entrou

## Consome uma quantidade específica de Energia Interna
func consumir_interna(quantity : int) -> Error:
	if quantity > Jogo.ref.data.interna:
		return Error.FAILED
	
	Jogo.ref.data.interna -= quantity
	interna_consumida.emit(quantity)
	
	return Error.OK

## O excesso vaza o tempo todo, até voltar à Capacidade
func _process(delta : float) -> void:
	var capacidade : int = HandlerReinos.ref.capacidade()
	var excesso : float = exata() - capacidade
	if excesso <= 0.0:
		return
	
	var antes : int = interna()
	var perda : float = minf(excesso, Progressao.vazamento_por_segundo(excesso, capacidade) * delta)
	_definir(exata() - perda)
	
	if excesso >= 1.0 and not Jogo.ref.data.sentiu_vazamento:
		Jogo.ref.data.sentiu_vazamento = true
		vazamento_sentido.emit()
	
	if interna() != antes:
		interna_vazou.emit()

func _definir(valor : float) -> void:
	Jogo.ref.data.interna = floori(valor + 0.0001)
	_fracao = maxf(0.0, valor - Jogo.ref.data.interna)
