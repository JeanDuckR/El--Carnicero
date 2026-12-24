// Los adornos en 3D de las pieles: cristales, brasas, huesos, gotas, cadenas. UV.y va de 0 en la base a 1 en la punta.
uniform vec3 base : source_color = vec3(0.5);
uniform vec3 punta : source_color = vec3(0.5);
uniform float aspereza = 0.5;
uniform float metal = 0.0;
uniform vec3 alumbra : source_color = vec3(0.0);
uniform float fuerza = 0.0;         // cuánto alumbra
uniform float late = 0.0;           // cuánto sube y baja
uniform float filo = 0.0;           // luz en los bordes
uniform float vidrio = 1.0;         // 1 = macizo
uniform float cerca = 1.0;
varying vec3 lugar;
