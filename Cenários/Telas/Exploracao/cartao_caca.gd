class_name CartaoCaca
extends CartaoAcao
## Cartão "Caçar": o personagem procura Buggos por conta própria
## Liberado ao analisar a carcaça por completo. Funciona como a meditação
## Cada ciclo pode terminar em um encontro (regras no HandlerBuggos)
## Gasta Condicionamento Físico para ir mais rápido

## Segundos de cada ciclo de caçada
const DURACAO : float = 6.0

const ICONE_CACAR : Texture2D = preload("res://assets/Icons/bug.svg")
const ICONE_PAUSA : Texture2D = preload("res://assets/Icons/pause.svg")

## Segundos já passados do ciclo atual
var _andamento : float = 0.0
## Aceleração por Condicionamento Físico
var _impulso : Impulso = Impulso.new("condicionamento_fisico")
## Houve um encontro (a frase avisa até o próximo ciclo)
var _encontrou : bool = false

func _ready() -> void:
	super._ready()
	botao.toggled.connect(_on_alternado)
	HandlerEstudo.ref.estudo_alterado.connect(_on_estudo_alterado)
	HandlerInventario.ref.inventario_alterado.connect(atualizar.unbind(1))
	HandlerRecursos.ref.recurso_alterado.connect(atualizar.unbind(1))
	HandlerAtividade.ref.atividade_iniciada.connect(_on_atividade_iniciada)
	HandlerAtividade.ref.registrar("cacar", self)
	atualizar()

## Avança a caçada em andamento; a barra mostra o ciclo atual
func _process(delta : float) -> void:
	super._process(delta)
	if botao.button_pressed and not HandlerAtividade.ref.pausada:
		_andamento += _impulso.avancar(delta)
		if _andamento >= DURACAO:
			_andamento = 0.0
			_on_ciclo_completo()
	
	progresso.value = _andamento / DURACAO

func _on_alternado(ligado : bool) -> void:
	if ligado:
		HandlerAtividade.ref.iniciar("cacar")
		_encontrou = false
	
	_andamento = 0.0
	atualizar()

func _on_atividade_iniciada(nome : String) -> void:
	if nome != "cacar":
		botao.button_pressed = false

func _on_ciclo_completo() -> void:
	_encontrou = HandlerBuggos.ref.cacar()
	var parar : bool = _encontrou and not Opcoes.nao_pausar_no_dano()
	if parar or HandlerInventario.ref.cheio("carcaca_buggo"):
		botao.button_pressed = false
	else:
		atualizar()

func _on_estudo_alterado(item : String) -> void:
	if item == "carcaca_buggo" and HandlerBuggos.ref.caca_liberada():
		var interface : Control = get_tree().current_scene.find_child("Interface", true, false)
		if interface != null:
			Flutuante.mostrar(interface, "Nova função: Caçar", Color(Ganhos.COR_BONUS), 34.0)
	
	atualizar()

## Atualiza o texto, o botão e a janela de detalhes
func atualizar() -> void:
	visible = HandlerBuggos.ref.caca_liberada()
	var cheio : bool = HandlerInventario.ref.cheio("carcaca_buggo")
	
	botao.disabled = cheio and not botao.button_pressed
	botao.text = "PARAR" if botao.button_pressed else texto_botao
	botao.icon = ICONE_PAUSA if botao.button_pressed else ICONE_CACAR
	detalhes.text = Ganhos.analise_impulso("Condicionamento",
		HandlerRecursos.ref.quantidade("condicionamento_fisico"), DURACAO)
	
	if _encontrou:
		info.text = "Encontro com um Buggo! Veja o Diário."
	elif cheio:
		info.text = "Sem espaço para mais carcaças."
	else:
		info.text = "Carcaças: %s / %s" % [HandlerInventario.ref.quantidade("carcaca_buggo"),
			HandlerInventario.ref.maximo("carcaca_buggo")]
