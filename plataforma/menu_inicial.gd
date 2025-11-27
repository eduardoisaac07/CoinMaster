extends Control

# Referências
@onready var painel_opcoes: Panel = $PainelOpcoes
@onready var slider_volume: HSlider = $PainelOpcoes/VBoxContainer/SliderVolume
@onready var slider_brilho: HSlider = $PainelOpcoes/VBoxContainer/SliderBrilho
@onready var menu_botoes: VBoxContainer = $VBoxContainer
@onready var canvas_modulate: CanvasModulate = $CanvasModulate

const CENA_DO_JOGO = "res://world.tscn"

func _ready() -> void:

	painel_opcoes.visible = false
	menu_botoes.visible = true
	

	$VBoxContainer/BtnJogar.pressed.connect(_on_jogar_pressed)
	$VBoxContainer/BtnOpcoes.pressed.connect(_on_opcoes_pressed)
	$VBoxContainer/BtnSair.pressed.connect(_on_sair_pressed)
	$PainelOpcoes/VBoxContainer/BtnVoltar.pressed.connect(_on_voltar_pressed)
	
	# Conexões de sliders
	slider_volume.value_changed.connect(_on_volume_changed)
	slider_brilho.value_changed.connect(_on_brilho_changed)
	
	# --- Inicializar valores ---
	
	# 1. Volume
	var indice_som = AudioServer.get_bus_index("Master")
	var volume_atual_db = AudioServer.get_bus_volume_db(indice_som)
	slider_volume.value = db_to_linear(volume_atual_db)
	slider_volume.min_value = 0.0
	slider_volume.max_value = 1.0
	
	# 2. Brilho (Pega do Global)
	slider_brilho.min_value = 0.5
	slider_brilho.max_value = 1.5
	slider_brilho.step = 0.1
	slider_brilho.value = Global.brilho_global 
	

	aplicar_brilho(Global.brilho_global)

# --- Funções dos Botões ---

func _on_jogar_pressed() -> void:
	get_tree().change_scene_to_file(CENA_DO_JOGO)

func _on_opcoes_pressed() -> void:
	menu_botoes.visible = false
	painel_opcoes.visible = true

func _on_sair_pressed() -> void:
	get_tree().quit()

func _on_voltar_pressed() -> void:
	painel_opcoes.visible = false
	menu_botoes.visible = true



func _on_volume_changed(valor: float) -> void:
	var indice_som = AudioServer.get_bus_index("Master")
	AudioServer.set_bus_volume_db(indice_som, linear_to_db(valor))


func _on_brilho_changed(valor: float) -> void:
	# Salva na variável Global
	Global.brilho_global = valor
	# Aplica visualmente na hora
	aplicar_brilho(valor)

func aplicar_brilho(valor: float) -> void:

	if canvas_modulate:
		canvas_modulate.color = Color.WHITE * valor
