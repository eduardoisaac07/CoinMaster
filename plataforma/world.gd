extends Node2D

@onready var player = $player
@onready var canvas_modulate: CanvasModulate = $CanvasModulate

# --- HUD (Interface de Jogo) ---
@onready var label_moedas: Label = $CanvasLayer/ContadorMoedas

# --- MENU DE PAUSA ---
@onready var menu_pausa: Panel = $CanvasLayer/MenuPausa
@onready var menu_principal_box: VBoxContainer = $CanvasLayer/MenuPausa/MenuPrincipal
@onready var painel_opcoes: Control = $CanvasLayer/MenuPausa/PainelOpcoes
@onready var slider_volume: HSlider = $CanvasLayer/MenuPausa/PainelOpcoes/VBoxContainer/SliderVolume
@onready var slider_brilho: HSlider = $CanvasLayer/MenuPausa/PainelOpcoes/VBoxContainer/SliderBrilho
@onready var btn_continuar: Button = $CanvasLayer/MenuPausa/MenuPrincipal/BtnContinuar
@onready var btn_opcoes: Button = $CanvasLayer/MenuPausa/MenuPrincipal/BtnOpcoes
@onready var btn_sair: Button = $CanvasLayer/MenuPausa/MenuPrincipal/BtnSair
@onready var btn_voltar: Button = $CanvasLayer/MenuPausa/PainelOpcoes/VBoxContainer/BtnVoltar

var coins = 0
var jogo_pausado: bool = false
var jogo_acabou: bool = false # Impede de pausar durante a transição final

func _ready() -> void:
	# Configurações Iniciais
	menu_pausa.visible = false
	painel_opcoes.visible = false
	menu_principal_box.visible = true
	
	atualizar_interface_moedas()
	
	# --- CONECTAR AS MOEDAS ---
	if has_node("Coins"):
		for moeda in $Coins.get_children():
			moeda.moeda_coletada.connect(adicionar_moeda)

	# --- CONECTAR A BANDEIRA ---
	if has_node("Bandeira"):
		$Bandeira.jogador_venceu.connect(ganhar_jogo)
	else:
		print("AVISO: Nó 'Bandeira' não encontrado na cena World.")

	# Aplica brilho inicial
	if canvas_modulate:
		canvas_modulate.color = Color.WHITE * Global.brilho_global

	configurar_sliders()
	conectar_botoes()

func conectar_botoes() -> void:
	# Botões do Pause
	btn_continuar.pressed.connect(fechar_menu_pausa)
	btn_sair.pressed.connect(voltar_menu_principal)
	btn_opcoes.pressed.connect(abrir_opcoes)
	btn_voltar.pressed.connect(fechar_opcoes)
	
	# Sliders
	slider_volume.value_changed.connect(_on_volume_changed)
	slider_brilho.value_changed.connect(_on_brilho_changed)

# --- SISTEMA DE VITÓRIA (ATUALIZADO) ---

func ganhar_jogo() -> void:
	jogo_acabou = true
	# Espera um pouco
	await get_tree().create_timer(1.5).timeout
	# Troca para o MENU
	get_tree().change_scene_to_file("res://menu_inicial.tscn")
# --- Sistema de Moedas ---

func adicionar_moeda() -> void:
	coins += 1
	atualizar_interface_moedas()

func atualizar_interface_moedas() -> void:
	if label_moedas:
		label_moedas.text = "Moedas: " + str(coins)

# --- Sistema de Pausa ---

func _unhandled_input(event: InputEvent) -> void:
	# Só deixa pausar se o jogo NÃO acabou
	if event.is_action_pressed("ui_cancel") and not jogo_acabou:
		trocar_estado_pausa()

func trocar_estado_pausa() -> void:
	jogo_pausado = !jogo_pausado
	if jogo_pausado:
		get_tree().paused = true
		menu_pausa.visible = true
		menu_principal_box.visible = true
		painel_opcoes.visible = false
		atualizar_valores_sliders()
	else:
		fechar_menu_pausa()

func abrir_opcoes() -> void:
	menu_principal_box.visible = false
	painel_opcoes.visible = true

func fechar_opcoes() -> void:
	painel_opcoes.visible = false
	menu_principal_box.visible = true

func fechar_menu_pausa() -> void:
	jogo_pausado = false
	get_tree().paused = false
	menu_pausa.visible = false

func voltar_menu_principal() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://menu_inicial.tscn")

# --- Sliders ---

func configurar_sliders() -> void:
	slider_volume.min_value = 0.0
	slider_volume.max_value = 1.0
	slider_volume.step = 0.05
	
	slider_brilho.min_value = 0.5
	slider_brilho.max_value = 1.5
	slider_brilho.step = 0.1
	
	atualizar_valores_sliders()

func atualizar_valores_sliders() -> void:
	var indice_som = AudioServer.get_bus_index("Master")
	var vol_db = AudioServer.get_bus_volume_db(indice_som)
	slider_volume.value = db_to_linear(vol_db)
	slider_brilho.value = Global.brilho_global

func _on_volume_changed(valor: float) -> void:
	var indice_som = AudioServer.get_bus_index("Master")
	AudioServer.set_bus_volume_db(indice_som, linear_to_db(valor))

func _on_brilho_changed(valor: float) -> void:
	Global.brilho_global = valor
	if canvas_modulate:
		canvas_modulate.color = Color.WHITE * valor
