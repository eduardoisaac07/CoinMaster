extends Node2D

signal moeda_coletada

# Nota: Se você conectou o sinal "area_entered" ou "body_entered", 
# essa função vai tentar resolver para os dois casos.
func _on_area_2d_body_entered(body: Node2D) -> void:
	verificar_coleta(body)

# Caso você tenha conectado o sinal "area_entered" também
func _on_area_2d_area_entered(area: Area2D) -> void:
	verificar_coleta(area)

func verificar_coleta(objeto) -> void:
	# 1. Verifica se o próprio objeto é o player
	if "player" in objeto.name.to_lower():
		pegar_moeda()
		return # Encerra aqui se já achou
		
	# 2. Verifica se o PAI do objeto é o player (Caso tenha batido no HitBox)
	# O get_parent() pega quem está acima na hierarquia
	if objeto.get_parent() and "player" in objeto.get_parent().name.to_lower():
		pegar_moeda()

func pegar_moeda() -> void:
	print("Moeda pega!") # Debug para confirmar
	emit_signal("moeda_coletada")
	queue_free()
