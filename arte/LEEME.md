# Arte de Vigilia del Ojo Ahogado

La carpeta `arte` tiene que quedar en la raíz del proyecto de Godot, junto a `project.godot` (`res://arte`).
Para verlo todo junto, abre `arte/demo_arte.tscn` y ejecuta esa escena.
La demo está pensada para una ventana de 640x360 (Proyecto > Configuración > Pantalla > Ventana), con el modo de estirado `canvas_items`.

## Poner un personaje
1. Añade un `AnimatedSprite2D` y asígnale el script `arte/personaje.gd`.
2. En `Hoja`, elige un PNG de `jugador`, `velados` o `enemigos`.
3. Usa `play("andar_der")`, `play("atacar_izq")`, etc.

El origen del nodo queda en los pies. Activa `y_sort_enabled` en el nodo padre para la profundidad del 2.5D.

## Animaciones
- Todos: `quieto_*`, `andar_*`, `atacar_*`, `bloquear_*`.
- Solo jugador: `parry_*`, `rodar_*`, `sentado`.
- La lista exacta de cada personaje está en el `.json` que acompaña a su PNG.

## Colores del jugador
`pintar("piel", Color("#b07848"))`. Zonas: `piel`, `pelo`, `abrigo`, `bufanda`. Con `Color(0, 0, 0, 0)` vuelve el original.

## Fondo
Instancia `arte/fondo.tscn`. Está dibujado a 640x360.
