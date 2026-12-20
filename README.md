# FPS Booster para Roblox

Script pensado para que la gente con PC o celular de pocos recursos pueda jugar más fluido. No da ventajas en el juego ni sirve para hacer trampa: solo mejora el rendimiento.

## Modos

**Leve (sin bajar calidad)**
Se ve casi igual, pero rinde un poco mejor.
- Apaga sombras globales
- Desactiva Bloom, Blur, SunRays y profundidad de campo
- Quita las olas del agua

**Mega patata**
Para equipos muy limitados. Hace todo lo del modo Leve y además:
- Baja la calidad gráfica al nivel mínimo
- Pone los materiales en plástico liso
- Quita sombras y reflejos
- Desactiva partículas, humo, fuego y efectos
- Oculta texturas y decals del mapa

## Qué NO toca

- La interfaz (UI) del juego
- Los personajes (caras, ropa y accesorios se siguen viendo)
- Scripts, sonidos y mecánicas
- No borra nada: solo apaga propiedades visuales

## Cómo usarlo

1. Abrí tu ejecutor (por ejemplo Delta) y entrá a un juego.
2. Pegá esta línea y tocá **Execute**:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/TUUSUARIO/fps-booster/main/fps.lua"))()
```

3. Elegí **Leve** o **Mega patata** en el menú que aparece.

## Notas

- En Mega patata puede desaparecer algún cartel o dibujo hecho con decals.
- Es cliente: los cambios son solo para vos y se reinician al salir del juego.
- Usar ejecutores va contra los términos de Roblox y hay riesgo de ban. Usalo bajo tu responsabilidad.

## Reportar problemas

Si algo falla en algún juego, abrí un **Issue** y contame el nombre del juego y el error.
