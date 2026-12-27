class_name UpgradeClicker01
## Upgrade 01 - Aumenta a Energia Interna gerada no Clicker


## Nível do Upgrade - Essa versão NÃO TEM nível máximo
var level : int
## Título ou "Nome" do Upgrade
var title : String = "Upgrade do Clicker"
## Custo inicial
var base_cost : int = 5

## Carrega a "data" do Upgrade
func _init() -> void:
	level = Jogo.ref.data.up_clicker_01

## Retorna na Descrição contendo Efeitos e Custos
func description() -> String:
	var _description : String = "Aumenta a quantidade de Energia Interna gerada ao Treinar"
	_description += "\nEfeitos : +1 Energia Interna / Nível"
	_description += "Custo: %s" %cost()
	
	return _description

## Retorna custo atual - Baseado em nivel e custo inicial
func cost() -> int:
	return int(base_cost * pow(1.5, level))

## Retorna se o jogador pode ou não adquirir o Upgrade
func can_afford() -> bool:
	if HandlerInterna.ref.interna() >= cost():
		return true
	
	return false
