class_name HandlerReinos
extends Node
## Gerencia os Reinos de Cultivo, as camadas e o Progresso de Cultivo (PC)
## Todos os números ficam em res://Scripts/calculos/progressao.gd
##
## - Entre camadas do mesmo reino: "Avançar", só com o Progresso de Cultivo completo
## - Entre reinos: "Superar uma Barreira", que também exige o corpo repleto de
##   Energia Interna e gasta uma Capacidade inteira
## (a tribulação ainda NÃO foi criada: hoje a Barreira sempre é superada)

## Folga para contas com decimais
const FOLGA : float = 0.001

## A Referência única desse Handler
static var ref : HandlerReinos

## O Check único desse Handler
func _enter_tree() -> void:
	if not ref:
		ref = self
		return
	
	queue_free()

## Disparado quando o personagem muda de camada ("barreira" = mudou de reino)
signal estagio_alterado(barreira : bool)
## Disparado quando o Progresso de Cultivo aumenta
signal progresso_alterado

## Número do estágio atual (posição em Progressao.ESTAGIOS)
func estagio() -> int:
	return Jogo.ref.data.estagio

## Número do reino atual (0 = Mortal)
func reino() -> int:
	return Progressao.ESTAGIOS[estagio()]["reino"]

## Nome do reino atual
func nome() -> String:
	return Progressao.REINOS[reino()]

## Nome da camada atual
func nome_camada() -> String:
	return Progressao.ESTAGIOS[estagio()]["nome"]

## Dica da camada atual
func dica_camada() -> String:
	return Progressao.ESTAGIOS[estagio()]["dica"]

## Energia Interna que o corpo contém sem vazar
func capacidade() -> int:
	return Progressao.ESTAGIOS[estagio()]["capacidade"]

## Energia de um ciclo de meditação, antes de habilidades e penalidades
func ganho_base() -> float:
	return Progressao.ESTAGIOS[estagio()]["ganho"] * Progressao.RITMO

## Progresso de Cultivo atual
func pc() -> float:
	return Jogo.ref.data.pc

## Progresso de Cultivo que completa a camada atual
func pc_necessario() -> int:
	return Progressao.ESTAGIOS[estagio()]["pc"]

func progresso_completo() -> bool:
	return pc() >= pc_necessario() - FOLGA

## Soma Progresso de Cultivo (chamado pelo HandlerInterna ao gerar energia)
func progredir(quantity : float) -> void:
	if quantity <= 0.0 or progresso_completo():
		return
	
	Jogo.ref.data.pc = minf(pc() + quantity, pc_necessario())
	progresso_alterado.emit()

func no_ultimo_estagio() -> bool:
	return estagio() >= Progressao.ESTAGIOS.size() - 1

## Retorna se o próximo passo muda de reino
func barreira() -> bool:
	if no_ultimo_estagio():
		return false
	
	return Progressao.ESTAGIOS[estagio() + 1]["reino"] != reino()

## Retorna se o jogador pode avançar agora
func pode_avancar() -> bool:
	if no_ultimo_estagio() or not progresso_completo():
		return false
	
	return not barreira() or HandlerInterna.ref.interna() >= capacidade()

## Sobe uma camada (e, na Barreira, gasta a energia que o corpo continha)
func avancar() -> void:
	if not pode_avancar():
		return
	
	var era_barreira : bool = barreira()
	var custo : int = capacidade()
	Jogo.ref.data.estagio += 1
	Jogo.ref.data.pc = 0.0
	if era_barreira:
		HandlerInterna.ref.consumir_interna(custo)
	
	estagio_alterado.emit(era_barreira)
