class_name Opcoes
extends RefCounted
## Preferências do jogador (menu Configurações), separadas do jogo salvo
## Ficam guardadas em user://opcoes.cfg e valem entre uma sessão e outra
##
## OPÇÃO NOVA: crie um par de funções como o de baixo

const CAMINHO : String = "user://opcoes.cfg"

static var _arquivo : ConfigFile

static func _cfg() -> ConfigFile:
	if _arquivo == null:
		_arquivo = ConfigFile.new()
		## Na primeira vez o arquivo não existe: valem os padrões
		_arquivo.load(CAMINHO)
	
	return _arquivo

static func nao_pausar_no_dano() -> bool:
	return _cfg().get_value("jogabilidade", "nao_pausar_no_dano", false)

static func definir_nao_pausar_no_dano(valor : bool) -> void:
	_cfg().set_value("jogabilidade", "nao_pausar_no_dano", valor)
	_cfg().save(CAMINHO)
