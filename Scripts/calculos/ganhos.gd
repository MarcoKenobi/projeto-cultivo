class_name Ganhos
extends RefCounted
## Único lugar que calcula quanto Treino e Meditação rendem, e explica o porquê
##
## Ordem da conta: base da camada x habilidade x penalidades
## A base de cada camada fica em progressao.gd
## Quem gera energia e quem mostra a análise usam as MESMAS funções daqui,
## então o número em tela é sempre o número recebido (acima da Capacidade, a
## Meditação rende metade: isso é feito no HandlerInterna e avisado em tela)
##
## Para criar um novo bônus ou penalidade: aplique na função do ganho
## e adicione a linha correspondente na função de análise

## Verde suave para bônus e vermelho escuro de alerta para penalidades
const COR_BONUS : String = "#8fbf8a"
const COR_PENALIDADE : String = "#c2453d"
## Âmbar dos avisos (vazamento)
const COR_AVISO : String = "#ebb873"

## Pinta um texto como bônus
static func bonus(texto : String) -> String:
	return "[color=%s]%s[/color]" % [COR_BONUS, texto]

## Pinta um texto como penalidade
static func penalidade(texto : String) -> String:
	return "[color=%s]%s[/color]" % [COR_PENALIDADE, texto]

## Escreve um número sem casas quando é inteiro, ou com até duas
## (a energia em tela é sempre inteira; as casas aparecem só nas taxas)
static func numero(valor : float) -> String:
	var curto : float = snappedf(valor, 0.01)
	if is_equal_approx(curto, roundf(curto)):
		return str(roundi(curto))
	
	return str(curto)

## Quanto os ferimentos dos braços tiram do treino, em % (0 = sem ferimentos)
static func perda_bracos() -> float:
	return (1.0 - HandlerCorpo.ref.eficiencia_bracos()) * 100.0

## Treino sem penalidades
static func _treino_cheio(nivel : int) -> float:
	return HandlerReinos.ref.ganho_base() * Progressao.TREINO_EM_CICLOS * (1.0 + UpgradeClicker01.BONUS_POR_NIVEL * nivel)

## Meditação sem penalidades
static func _meditacao_cheia(nivel : int) -> float:
	return HandlerReinos.ref.ganho_base() * (1.0 + UpgradeGerador01.BONUS_POR_NIVEL * nivel)

## Energia de um clique de treino (as frações se acumulam no HandlerInterna)
static func treino(nivel : int) -> float:
	return _treino_cheio(nivel) * HandlerCorpo.ref.eficiencia_bracos() * HandlerToxicidade.ref.fator_geracao()

## Energia de um ciclo de meditação (meditar é feito sentado: braços não interferem)
static func meditacao(nivel : int) -> float:
	return _meditacao_cheia(nivel) * HandlerToxicidade.ref.fator_geracao()

## Análise detalhada do Treino, uma fonte por linha
static func analise_treino(nivel : int) -> String:
	var linhas : PackedStringArray = PackedStringArray()
	linhas.append("Base (%s): +%s" % [HandlerReinos.ref.nome_camada(), numero(_treino_cheio(0))])
	
	if nivel > 0:
		linhas.append(bonus("Fortalecer Concentração (nível %s): +%s%%" % [nivel, roundi(UpgradeClicker01.BONUS_POR_NIVEL * nivel * 100.0)]))
	
	if perda_bracos() > 0.0:
		linhas.append(penalidade("Braços feridos: -%s%%" % numero(snappedf(perda_bracos(), 0.1))))
	
	for parte in HandlerCorpo.ref.bracos_inutilizados():
		linhas.append(penalidade("%s inutilizado" % HandlerCorpo.NOMES_PARTES[parte]))
	
	_linha_impurezas(linhas)
	linhas.append("Total: +%s por clique" % numero(treino(nivel)))
	if HandlerInterna.ref.transbordando():
		linhas.append(penalidade("Transbordando: o excesso está vazando"))
	linhas.append("Custo: %s de Vigor por clique" % HandlerFolego.CUSTO_TREINO)
	linhas.append("Preparo: +1 de Condicionamento Físico a cada %s cliques" % HandlerRecursos.CLIQUES_POR_CONDICIONAMENTO)
	linhas.append(penalidade("Risco: %s%% de ferir os braços" % roundi(HandlerCorpo.CHANCE_FERIMENTO_TREINO * 100.0)))
	
	return "[center]%s[/center]" % "\n".join(linhas)

## Análise detalhada da Meditação, uma fonte por linha
static func analise_meditacao(nivel : int, velocidade : UpgradeGerador02) -> String:
	var linhas : PackedStringArray = PackedStringArray()
	linhas.append("Base (%s): +%s a cada %.1f s" % [HandlerReinos.ref.nome_camada(), numero(_meditacao_cheia(0)), UpgradeGerador02.INTERVALO_BASE])
	
	if nivel > 0:
		linhas.append(bonus("Respiração da Tartaruga (nível %s): +%s%%" % [nivel, roundi(UpgradeGerador01.BONUS_POR_NIVEL * nivel * 100.0)]))
	
	if velocidade.level > 0:
		var reducao : float = UpgradeGerador02.INTERVALO_BASE - velocidade.interval()
		linhas.append(bonus("Circulação dos Meridianos (nível %s): -%.1f s" % [velocidade.level, reducao]))
	
	_linha_impurezas(linhas)
	linhas.append("Total: +%s a cada %.1f s" % [numero(meditacao(nivel)), velocidade.interval()])
	if HandlerInterna.ref.transbordando():
		linhas.append(penalidade("Transbordando: rende só %s%%, e o excesso vaza" % roundi(Progressao.MEDITACAO_ACIMA * 100.0)))
	linhas.append("Descanso: +%s de Vigor por ciclo, além de +1 a cada %s s" % [HandlerFolego.RECUPERACAO_POR_CICLO, numero(HandlerFolego.SEGUNDOS_POR_PONTO)])
	linhas.append("Foco: +1 de Concentração a cada %s ciclos" % HandlerRecursos.CICLOS_POR_CONCENTRACAO)
	
	if HandlerCorpo.CICLOS_POR_RECUPERACAO > 0:
		linhas.append("Cura: +1 no ferimento mais grave a cada %s ciclos" % HandlerCorpo.CICLOS_POR_RECUPERACAO)
	
	return "[center]%s[/center]" % "\n".join(linhas)

## Linha da habilidade de Treino, na tela de Habilidades
static func analise_habilidade_treino(nivel : int) -> String:
	var texto : String = "Rende agora: +%s por clique" % numero(treino(nivel))
	
	if perda_bracos() > 0.0:
		texto += "  " + penalidade("Braços -%s%%" % numero(snappedf(perda_bracos(), 0.1)))
	
	return texto + _aviso_impurezas()

## Linha da habilidade de Meditação, na tela de Habilidades
static func analise_habilidade_meditacao(nivel : int) -> String:
	return "Rende agora: +%s por ciclo" % numero(meditacao(nivel)) + _aviso_impurezas()

## Aviso curto para as linhas de habilidade
static func _aviso_impurezas() -> String:
	if not HandlerToxicidade.ref.impuro():
		return ""
	
	return "  " + penalidade("Impurezas -%s%%" % roundi(HandlerToxicidade.PENALIDADE_GERACAO * 100.0))

## Penalidade por toxicidade (só aparece com o sangue impuro)
static func _linha_impurezas(linhas : PackedStringArray) -> void:
	if HandlerToxicidade.ref.impuro():
		linhas.append(penalidade("%s: -%s%%" % [HandlerToxicidade.NOME_ESTADO, roundi(HandlerToxicidade.PENALIDADE_GERACAO * 100.0)]))

## Frase única para o custo das ações aceleradas (veja impulso.gd)
## Os tooltips escritos nas cenas (dica_botao) usam a mesma frase
static func frase_impulso(recurso : String) -> String:
	return "Esta ação gasta %s para acelerar em %s%% quando possível." % [recurso, roundi(Impulso.BONUS * 100.0)]

## Janela de detalhes das ações que um recurso acelera
static func analise_impulso(recurso : String, em_maos : int, duracao : float) -> String:
	var linhas : PackedStringArray = PackedStringArray()
	linhas.append(frase_impulso(recurso))
	linhas.append("Ciclo normal: %.1f s" % duracao)
	linhas.append(bonus("Acelerado: %.1f s" % (duracao / (1.0 + Impulso.BONUS))))
	linhas.append("Consumo: 1 por segundo  •  No inventário: %s" % em_maos)
	return "\n".join(linhas)
