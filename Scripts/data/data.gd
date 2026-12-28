class_name Data
extends Resource
## Aqui estão dados usados para Salvar e Carregar

## Quantidade de recursos disponíveis no momento
@export var interna : int = 0
## Energia Inata disponível (ainda não é gerada)
@export var energia_inata : int = 0
## Condicionamento Físico disponível (ainda não é gerado)
@export var condicionamento_fisico : int = 0
## Concentração disponível (ainda não é gerada)
@export var concentracao : int = 0
## Reino de Cultivo atual (número da lista em handler_reinos.gd, 0 = Mortal)
@export var reino : int = 0
## Fôlego atual, gasto no treino e recuperado na meditação (máximo em handler_folego.gd)
@export var folego : int = 20
## Explorações dos campos já feitas (handler_exploracao.gd)
@export var exploracoes : int = 0
## Itens carregados pelo personagem (handler_inventario.gd)
@export var inventario : Dictionary = {"ervas": 0}
## Nome do personagem, digitado no topo do menu lateral
@export var nome_personagem : String = "Meu personagem"
## Saúde de cada parte do corpo (0 a 100), usada pelo HandlerCorpo
@export var saude_corpo : Dictionary = {
	"cabeca": 100,
	"torso": 100,
	"abdomen": 100,
	"braco_esquerdo": 100,
	"braco_direito": 100,
	"perna_esquerda": 100,
	"perna_direita": 100,
}
## Nível do Upgrade 01 do Clicker
@export var up_clicker_01 : int = 0
## Nível do Upgrade 01 do Gerador
@export var up_gerador_01 : int = 0
## Nível do Upgrade 02 do Gerador
@export var up_gerador_02 : int = 0
