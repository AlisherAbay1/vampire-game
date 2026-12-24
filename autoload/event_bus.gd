extends Node
## Шина событий: связывает системы, которым не нужно знать друг о друге.
## Отправитель вызывает EventBus.<сигнал>.emit(), подписчик делает connect().

@warning_ignore_start("unused_signal")

signal enemy_hurt(enemy: Enemy, hit: Hit)
signal enemy_defeated(enemy: Enemy, absorbed: bool)
signal boss_appeared(boss: Boss)
signal boss_stage_changed(boss: Boss)
signal boss_defeated(boss: Boss)
## Короткое сообщение в центре экрана.
signal notice(text: String, color: Color)
