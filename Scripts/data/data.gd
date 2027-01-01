class_name Data
extends Resource
## Aqui estão dados usados para Salvar e Carregar

## Quantidade de recursos disponíveis no momento
@export var interna : int = 0
## Energia Inata que o personagem tem hoje
@export var energia_inata : int = 100
## Limite de Energia Inata, definido no nascimento
## A durabilidade máxima de todas as partes do corpo acompanha este número
@export var energia_inata_limite : int = 100
## Condicionamento Físico: ganho no Treino, gasto na Exploração
@export var condicionamento_fisico : int = 0
## Concentração: ganha na Meditação, gasta no Estudo
@export var concentracao : int = 0
## Toxicidade no sangue, em % (handler_toxicidade.gd)
@export var toxicidade : int = 0
## Camada de cultivo atual (posição em Progressao.ESTAGIOS; o reino sai dela)
@export var estagio : int = Progressao.ESTAGIO_INICIAL
## Progresso de Cultivo da camada atual
@export var pc : float = 0.0
## Se a energia já vazou alguma vez (libera a dica do vazamento)
@export var sentiu_vazamento : bool = false
## Recursos que já apareceram no menu lateral (painel_recursos.gd)
@export var recursos_revelados : Array = []
## Vigor atual (no código continua "folego"; máximo em handler_folego.gd)
@export var folego : int = 20
## Explorações feitas na etapa atual (handler_exploracao.gd)
@export var exploracoes : int = 0
## Quantas etapas de exploração já foram concluídas (cada uma libera uma ação)
@export var etapa_exploracao : int = 0
## Itens carregados pelo personagem (handler_inventario.gd)
@export var inventario : Dictionary = {"ervas": 0}
## Nível de estudo de cada item (handler_estudo.gd)
@export var estudos : Dictionary = {}
## Usos que restam nos itens com durabilidade (handler_inventario.gd)
@export var durabilidade : Dictionary = {}
## Receitas já descobertas (handler_preparo.gd)
@export var receitas : Array = []
## Itens que já passaram pelas mãos do personagem (aba Itens do Diário)
@export var itens_vistos : Array = []
## Criaturas encontradas: {"buggo": {"encontros": 1, "vitorias": 0}}
@export var bestiario : Dictionary = {}
## Efeitos já sentidos em itens incertos: {"cha_medicinal": ["cura", ...]}
@export var efeitos_vistos : Dictionary = {}
## Eventos do LOG, do mais novo para o mais antigo (handler_log.gd)
@export var eventos : Array = []
## Nome do personagem, digitado no topo do menu lateral
@export var nome_personagem : String = "Meu personagem"
## Vida atual de cada parte do corpo, usada pelo HandlerCorpo
@export var saude_corpo : Dictionary = {
	"cabeca": 50,
	"torso": 50,
	"abdomen": 50,
	"braco_esquerdo": 50,
	"braco_direito": 50,
	"perna_esquerda": 50,
	"perna_direita": 50,
}
## Quanto do potencial cada parte já alcançou, em % do limite de Energia Inata
## Começa em 50 e poderá subir até 100 (ervas, treino, descanso, alimentação...)
@export var teto_corpo : Dictionary = {
	"cabeca": 50,
	"torso": 50,
	"abdomen": 50,
	"braco_esquerdo": 50,
	"braco_direito": 50,
	"perna_esquerda": 50,
	"perna_direita": 50,
}
## Nível do Upgrade 01 do Clicker
@export var up_clicker_01 : int = 0
## Nível do Upgrade 01 do Gerador
@export var up_gerador_01 : int = 0
## Nível do Upgrade 02 do Gerador
@export var up_gerador_02 : int = 0
