class_name Impulso
extends RefCounted
## Acelera uma ação gastando um recurso
## Cada ponto gasto vale SEGUNDOS_POR_PONTO de ação BONUS mais rápida
## Estudar e Analisar usam Concentração; Exploração usa Condicionamento Físico;
## Produzir usa Fôlego (nome "folego")

const BONUS : float = 0.5
const SEGUNDOS_POR_PONTO : float = 1.0

## Nome do campo em data.gd
var recurso : String
## Segundos que ainda restam do ponto já gasto
var _resta : float = 0.0

func _init(nome : String) -> void:
	recurso = nome

## Recebe o tempo real do quadro e devolve o tempo que a ação deve avançar
func avancar(delta : float) -> float:
	if _resta <= 0.0:
		if _gastar_ponto() != OK:
			_resta = 0.0
			return delta
		_resta += SEGUNDOS_POR_PONTO
	
	_resta -= delta
	return delta * (1.0 + BONUS)

## O Fôlego tem um Handler próprio, os outros ficam no HandlerRecursos
func _gastar_ponto() -> Error:
	if recurso == "folego":
		return HandlerFolego.ref.gastar(1)
	
	return HandlerRecursos.ref.consumir(recurso, 1)

## Retorna se a ação está acelerada agora
func ativo() -> bool:
	return _resta > 0.0
