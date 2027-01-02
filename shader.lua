 Shader = [[
    extern vec2 camPos;      // posição (x, y) na textura (0..1)
    extern float camAngulo;  // rotação em radianos
    extern float horizonte;  // onde começa o chão (0..1)
    extern float escala;     // altura da câmara (ex: 0.08 - 0.18)
    extern float fov;        // abertura lateral (ex: 0.8 - 1.6)
    extern Image fundoFora;  // textura de areia para áreas fora da pista

    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {
        if (tc.y < horizonte) {
            return vec4(0.0, 0.0, 0.0, 0.0);
        }

        float dy = max(tc.y - horizonte, 0.0001);
        float z = escala / dy;

        float xLocal = (tc.x - 0.5) * z * fov;
        float yLocal = -z;

        float c = cos(camAngulo);
        float s = sin(camAngulo);
        vec2 rot = vec2(
            xLocal * c - yLocal * s,
            xLocal * s + yLocal * c
        );

        vec2 uv = camPos + rot;

        if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) {
            vec2 uvAreia = fract(uv * 16.0);
            return Texel(fundoFora, uvAreia) * color;
        }

        return Texel(tex, uv) * color;
    }
]]