class_name Ganhos
extends RefCounted
## Único lugar que calcula quanto Treino e Meditação rendem, e explica o porquê
##
## Ordem da conta: (base + habilidade) x reino x penalidades
## Quem gera energia e quem mostra a análise usam as MESMAS funções daqui,
## então o número em tela é sempre o número recebido
##
## Para criar um novo bônus ou penalidade: aplique na função do ganho
## e adicione a linha correspondente na função de análise

## Verde suave para bônus e vermelho escuro de alerta para penalidades
const COR_BONUS : String = "#8fbf8a"
const COR_PENALIDADE : String = "#c2453d"

## Pinta um texto como bônus
static func bonus(texto : String) -> String:
	return "[color=%s]%s[/color]" % [COR_BONUS, texto]

## Pinta um texto como penalidade
static func penalidade(texto : String) -> String:
	return "[color=%s]%s[/color]" % [COR_PENALIDADE, texto]

## Escreve um número sem casas quando é inteiro, ou com uma casa
static func numero(valor : float) -> String:
	if is_equal_approx(valor, roundf(valor)):
		return str(roundi(valor))
	
	return "%.1f" % valor

## Quanto os ferimentos dos braços tiram do treino, em % (0 = sem ferimentos)
static func perda_bracos() -> float:
	return (1.0 - HandlerCorpo.ref.eficiencia_bracos()) * 100.0

## Energia de um clique de treino (arredondada, nunca menor que 1)
static func treino(nivel : int) -> int:
	var total : float = (UpgradeClicker01.GANHO_BASE + nivel) * HandlerReinos.ref.multiplicador()
	return maxi(1, roundi(total * HandlerCorpo.ref.eficiencia_bracos() * HandlerToxicidade.ref.fator_geracao()))

## Energia de um ciclo de meditação (meditar é feito sentado: braços não interferem)
static func meditacao(nivel : int) -> int:
	return maxi(1, roundi((1 + nivel) * HandlerReinos.ref.multiplicador() * HandlerToxicidade.ref.fator_geracao()))

## Análise detalhada do Treino, uma fonte por linha
static func analise_treino(nivel : int) -> String:
	var linhas : PackedStringArray = PackedStringArray()
	linhas.append("Base: +%s" % UpgradeClicker01.GANHO_BASE)
	
	if nivel > 0:
		linhas.append(bonus("Fortalecer Concentração (nível %s): +%s" % [nivel, nivel]))
	
	_linha_reino(linhas)
	
	if perda_bracos() > 0.0:
		var antes : int = (UpgradeClicker01.GANHO_BASE + nivel) * HandlerReinos.ref.multiplicador()
		linhas.append(penalidade("Braços feridos: -%s%% (-%s)" % [numero(perda_bracos()), antes - treino(nivel)]))
	
	for parte in HandlerCorpo.ref.bracos_inutilizados():
		linhas.append(penalidade("%s inutilizado" % HandlerCorpo.NOMES_PARTES[parte]))
	
	_linha_impurezas(linhas)
	linhas.append("Total: +%s por clique" % treino(nivel))
	linhas.append("Custo: %s de Fôlego por clique" % HandlerFolego.CUSTO_TREINO)
	linhas.append("Preparo: +1 de Condicionamento Físico a cada %s cliques" % HandlerRecursos.CLIQUES_POR_CONDICIONAMENTO)
	linhas.append(penalidade("Risco: %s%% de ferir os braços" % roundi(HandlerCorpo.CHANCE_FERIMENTO_TREINO * 100.0)))
	
	return "[center]%s[/center]" % "\n".join(linhas)

## Análise detalhada da Meditação, uma fonte por linha
static func analise_meditacao(nivel : int, velocidade : UpgradeGerador02) -> String:
	var linhas : PackedStringArray = PackedStringArray()
	linhas.append("Base: +1 a cada %.1f s" % UpgradeGerador02.INTERVALO_BASE)
	
	if nivel > 0:
		linhas.append(bonus("Respiração da Tartaruga (nível %s): +%s" % [nivel, nivel]))
	
	_linha_reino(linhas)
	
	if velocidade.level > 0:
		var reducao : float = UpgradeGerador02.INTERVALO_BASE - velocidade.interval()
		linhas.append(bonus("Circulação dos Meridianos (nível %s): -%.1f s" % [velocidade.level, reducao]))
	
	_linha_impurezas(linhas)
	linhas.append("Total: +%s a cada %.1f s" % [meditacao(nivel), velocidade.interval()])
	linhas.append("Descanso: +%s de Fôlego por ciclo" % HandlerFolego.RECUPERACAO_POR_CICLO)
	linhas.append("Foco: +1 de Concentração a cada %s ciclos" % HandlerRecursos.CICLOS_POR_CONCENTRACAO)
	
	if HandlerCorpo.CICLOS_POR_RECUPERACAO > 0:
		linhas.append("Cura: +1 no ferimento mais grave a cada %s ciclos" % HandlerCorpo.CICLOS_POR_RECUPERACAO)
	
	return "[center]%s[/center]" % "\n".join(linhas)

## Linha da habilidade de Treino, na tela de Habilidades
static func analise_habilidade_treino(nivel : int) -> String:
	var mult : int = HandlerReinos.ref.multiplicador()
	var eficiencia : float = HandlerCorpo.ref.eficiencia_bracos()
	var texto : String = "Rende agora: +%s (+%s por nível)" % [numero(nivel * mult * eficiencia), numero(mult * eficiencia)]
	
	if mult > 1:
		texto += "  " + bonus("Reino x%s" % mult)
	
	if perda_bracos() > 0.0:
		texto += "  " + penalidade("Braços -%s%%" % numero(perda_bracos()))
	
	return texto

## Linha da habilidade de Meditação, na tela de Habilidades
static func analise_habilidade_meditacao(nivel : int) -> String:
	var mult : int = HandlerReinos.ref.multiplicador()
	var texto : String = "Rende agora: +%s (+%s por nível)" % [nivel * mult, mult]
	
	if mult > 1:
		texto += "  " + bonus("Reino x%s" % mult)
	
	return texto

## Penalidade por toxicidade (só aparece com o sangue impuro)
static func _linha_impurezas(linhas : PackedStringArray) -> void:
	if HandlerToxicidade.ref.impuro():
		linhas.append(penalidade("%s: -%s%%" % [HandlerToxicidade.NOME_ESTADO, roundi(HandlerToxicidade.PENALIDADE_GERACAO * 100.0)]))

## Janela de detalhes das ações que um recurso acelera (veja impulso.gd)
static func analise_impulso(recurso : String, em_maos : int, duracao : float) -> String:
	var linhas : PackedStringArray = PackedStringArray()
	linhas.append("Normal: %.1f s por ciclo" % duracao)
	linhas.append(bonus("Com %s: %.1f s por ciclo" % [recurso, duracao / (1.0 + Impulso.BONUS)]))
	linhas.append("Custo: 1 de %s por segundo, gasto sozinho enquanto houver" % recurso)
	linhas.append("Em mãos: %s" % em_maos)
	return "\n".join(linhas)

## Adiciona a linha do multiplicador de Reino (só quando existe bônus)
static func _linha_reino(linhas : PackedStringArray) -> void:
	var mult : int = HandlerReinos.ref.multiplicador()
	if mult > 1:
		linhas.append(bonus("%s: x%s" % [HandlerReinos.ref.nome(), mult]))
