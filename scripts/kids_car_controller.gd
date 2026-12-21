extends RefCounted
## KidsCarController — física arcade amigável para crianças:
## assistência de direção, travagem inteligente antes das curvas,
## centro de gravidade baixo (nunca capota) e colisões macias sem danos.
## Equivalente ao VehicleMovement assistido (UE5 Chaos) / WheelCollider
## com assistências (Unity) / física arcade do protótipo Web.

## Assistência: mistura a direção da criança com a direção da pista.
## Sem input, o carro segue a pista sozinho; com input, ajuda a não sair.
static func assist_steer(player_steer: float, heading: float,
		track_forward: Vector3, lateral_error: float) -> float:
	var desired := atan2(-track_forward.x, -track_forward.z)
	# Corrige para o centro da pista proporcionalmente ao afastamento.
	desired -= clampf(lateral_error * 0.012, -0.35, 0.35)
	var diff := wrapf(desired - heading, -PI, PI)
	var auto := clampf(diff * 1.6, -1.0, 1.0)
	if absf(player_steer) < 0.05:
		return auto
	return clampf(player_steer * 0.72 + auto * 0.38, -1.0, 1.0)

## Travagem inteligente: devolve 0..1 de freio automático conforme a
## curva à frente (bend em radianos) e a velocidade atual.
static func smart_brake(speed: float, bend_ahead: float) -> float:
	var safe_speed := clampf(34.0 - bend_ahead * 46.0, 11.0, 34.0)
	if speed <= safe_speed:
		return 0.0
	return clampf((speed - safe_speed) / 16.0, 0.0, 1.0)

## Centro de gravidade baixo: a carroceria inclina só um pouquinho,
## mesmo num Monster Truck alto — sem capotar, sem susto.
static func clamp_roll(roll: float) -> float:
	return clampf(roll, -0.07, 0.07)

## Colisão macia: empurrãozinho elástico, sem dano nem perda de controle.
static func soft_bounce(vel: Vector3, away: Vector3) -> Vector3:
	if away.length() < 0.01:
		return vel
	return vel * 0.82 + away.normalized() * 3.2
