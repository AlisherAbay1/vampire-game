extends Node
## Шина событий: связывает системы, которым не нужно знать друг о друге.
## Отправитель вызывает EventBus.<сигнал>.emit(), подписчик делает connect().

@warning_ignore_start("unused_signal")

signal enemy_hurt(enemy: Enemy, hit: Hit)
## Замах кончился, враг бьёт.
signal enemy_struck(enemy: Enemy, attack: EnemyAttack)
## Враг бросается на вампира из-за спины.
signal enemy_crept_up(enemy: Enemy)
## Враг испугался и бежит.
signal enemy_frightened(enemy: Enemy)
signal player_wounded(hit: Hit)
signal enemy_defeated(enemy: Enemy, absorbed: bool)
## Что-то взорвалось или рухнуло. strength: 0.3 слабо, 1 очень сильно.
signal impact(point: Vector3, strength: float)
signal boss_appeared(boss: Boss)
signal boss_stage_changed(boss: Boss)
signal boss_defeated(boss: Boss)
## Район взят, его печать сломана.
signal seal_broken(place: Vector3)
## Владыка места свергнут.
signal land_taken
## Короткое сообщение в центре экрана.
signal notice(text: String, color: Color)
