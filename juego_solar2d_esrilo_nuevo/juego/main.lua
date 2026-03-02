-- Ocultar barra de estado
display.setStatusBar(display.HiddenStatusBar)

-- ======================
-- VARIABLES GENERALES
-- ======================
local estado = "menu" -- menu | jugando | gameOver
local puntuacion = 0
local velocidad = 2
local direccionX = 1
local direccionY = 1
local tiempoRestante = 30

-- ======================
-- FONDO
-- ======================
local fondo = display.newImageRect("leveling.png", display.contentWidth, display.contentHeight)
fondo.x = display.contentCenterX
fondo.y = display.contentCenterY

-- ======================
-- TEXTO MENU
-- ======================
local textoMenu = display.newText("TAP BALLON\nToca para iniciar", 
    display.contentCenterX, 
    display.contentCenterY, 
    native.systemFont, 
    40)

-- ======================
-- MARCADOR Y TIEMPO (HUD)
-- ======================
local marcador = display.newText("Puntos: 0", display.contentCenterX, 40, native.systemFont, 30)
marcador.isVisible = false

local temporizadorTexto = display.newText("Tiempo: 30", display.contentCenterX, 80, native.systemFont, 25)
temporizadorTexto.isVisible = false

-- ======================
-- OBJETO (ESPADA / PELOTA)
-- ======================
local circulo = display.newImageRect("Circulo.png", 80, 80)
circulo.isVisible = false
circulo.rotation = 0

-- ======================
-- FUNCION MOVIMIENTO
-- ======================
local function moverCirculo(event)
    if estado ~= "jugando" then return end

    circulo.x = circulo.x + (velocidad * direccionX)
    circulo.y = circulo.y + (velocidad * direccionY)

    if circulo.x >= display.contentWidth - 40 or circulo.x <= 40 then
        direccionX = -direccionX
    end

    if circulo.y >= display.contentHeight - 40 or circulo.y <= 40 then
        direccionY = -direccionY
    end
end

-- ======================
-- FUNCION GAME OVER
-- ======================
local function terminarJuego()
    estado = "gameOver"
    circulo.isVisible = false
    marcador.isVisible = false
    temporizadorTexto.isVisible = false

    textoMenu.text = "GAME OVER\nPuntos: "..puntuacion.."\nToca para reiniciar"
    textoMenu.isVisible = true
end

-- ======================
-- TEMPORIZADOR
-- ======================
local function actualizarTiempo()
    if estado ~= "jugando" then return end

    tiempoRestante = tiempoRestante - 1
    temporizadorTexto.text = "Tiempo: "..tiempoRestante

    if tiempoRestante <= 0 then
        terminarJuego()
    end
end

-- ======================
-- TOCAR OBJETO (CON ROTACION PROGRESIVA)
-- ======================
local function tocarCirculo(event)
    if estado ~= "jugando" then return end

    if event.phase == "began" then
        
        puntuacion = puntuacion + 1
        marcador.text = "Puntos: "..puntuacion

        -- ==========================
        -- ROTACION PROGRESIVA
        -- ==========================
        local vueltas = 1 + math.floor(puntuacion / 5)
        local grados = 360 * vueltas

        local tiempoRotacion = 300 - (puntuacion * 5)

        if tiempoRotacion < 80 then
            tiempoRotacion = 80
        end

        transition.to(circulo, {
            rotation = circulo.rotation + grados,
            time = tiempoRotacion
        })

        -- Reposicionar objeto
        circulo.x = math.random(80, display.contentWidth - 80)
        circulo.y = math.random(80, display.contentHeight - 80)

        -- Dificultad progresiva en movimiento
        if puntuacion % 10 == 0 then
            velocidad = velocidad + 1
        end
    end
end

-- ======================
-- INICIAR JUEGO
-- ======================
local function iniciarJuego()
    estado = "jugando"
    puntuacion = 0
    velocidad = 2
    tiempoRestante = 30

    textoMenu.isVisible = false
    marcador.isVisible = true
    temporizadorTexto.isVisible = true
    circulo.isVisible = true

    marcador.text = "Puntos: 0"
    temporizadorTexto.text = "Tiempo: 30"

    circulo.x = display.contentCenterX
    circulo.y = display.contentCenterY
    circulo.rotation = 0
end

-- ======================
-- TOCAR PANTALLA (MENU / REINICIO)
-- ======================
local function tocarPantalla(event)
    if event.phase == "began" then
        if estado == "menu" or estado == "gameOver" then
            iniciarJuego()
        end
    end
end

-- ======================
-- EVENTOS
-- ======================
Runtime:addEventListener("enterFrame", moverCirculo)
Runtime:addEventListener("touch", tocarPantalla)
circulo:addEventListener("touch", tocarCirculo)

timer.performWithDelay(1000, actualizarTiempo, 0)