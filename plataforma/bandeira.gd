extends Area2D

signal jogador_venceu

@onready var animacao: AnimatedSprite2D = $AnimatedSprite2D

var ja_pegou: bool = false

func _ready() -> void:
	animacao.play("default")

# Conecte o sinal "body_entered" AQUI
func _on_body_entered(body: Node2D) -> void:
	verificar_vitoria(body)

# Conecte o sinal "area_entered" AQUI TAMBÉM (Para garantir!)
func _on_area_entered(area: Area2D) -> void:
	verificar_vitoria(area)

func verificar_vitoria(objeto) -> void:
	if ja_pegou:
		return
		
	# Verifica se é o player OU se o pai é o player (caso HitBox)
	if "player" in objeto.name.to_lower() or (objeto.get_parent() and "player" in objeto.get_parent().name.to_lower()):
		ja_pegou = true
		animacao.play("conquistada")
		emit_signal("jogador_venceu")
