----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 13.12.2026 21:16:49
-- Design Name: 
-- Module Name: display_ctrl - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- Controlador combinacional de los 8 displays de 7 segmentos.
-- Decide que numeros se muestran, que displays se apagan (BLANK)
-- y donde se enciende el punto decimal (DP) segun la fase del juego.
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity display_ctrl is
    Port ( PHASE : in STD_LOGIC_VECTOR (1 downto 0); -- Fase actual de la FSM: "00"=IDLE, "01"=SHOW, "10"=GUESS, "11"=RESULT
           TIME_BCD : in STD_LOGIC_VECTOR (15 downto 0); -- Tiempo restante en BCD (4 digitos x 4 bits) desde bin2bcd
           PCT_BCD : in STD_LOGIC_VECTOR (15 downto 0); -- Porcentaje de acierto en BCD (4 digitos x 4 bits) desde rom_porcentaje
           DIGITS : out STD_LOGIC_VECTOR (31 downto 0); -- Bus de 32 bits hacia display_mux: 8 displays x 4 bits BCD cada uno
           BLANK : out STD_LOGIC_VECTOR (7 downto 0); -- Mascara de apagado: '1' = apaga ese display, '0' = lo enciende
           DP : out STD_LOGIC_VECTOR (7 downto 0)); -- Puntos decimales (logica negativa): '0' = enciende punto, '1' = apaga punto
end display_ctrl;

architecture Behavioral of display_ctrl is
-- Senales internas auxiliares para apagar ceros innecesarios a la izquierda
    signal blank_time : std_logic_vector(3 downto 0); -- Mascara de apagado para los 4 displays de la izquierda (AN7..AN4)
    signal blank_pct  : std_logic_vector(3 downto 0); -- Mascara de apagado para los 4 displays de la derecha (AN3..AN0)
begin
    -- 1. SUPRESION DE CEROS A LA IZQUIERDA (evita mostrar "003.0" o "097.8")
    -- Display AN7 (millares del tiempo): se apaga ('1') si su cifra BCD es 0 ("0000")
    blank_time(3) <= '1' when TIME_BCD(15 downto 12) = "0000" else '0';

    -- Display AN6 (centenas del tiempo = decenas de segundo): se apaga ('1') solo si AN7 y AN6 son 0
    blank_time(2) <= '1' when (TIME_BCD(15 downto 12) = "0000" and TIME_BCD(11 downto 8) = "0000") else '0';

    -- Display AN5 (unidades de segundo): siempre encendido ('0') en cuenta atras (para ver "0.0" al llegar a cero)
    blank_time(1) <= '0';

    -- Display AN4 (decimas de segundo): siempre encendido ('0') durante la cuenta atras
    blank_time(0) <= '0';

    -- Display AN3 (millares del porcentaje, el '1' de 100.0%): se apaga ('1') si es 0
    blank_pct(3)  <= '1' when PCT_BCD(15 downto 12) = "0000" else '0';

    -- Display AN2 (centenas del porcentaje = decenas de %): se apaga ('1') si AN3 y AN2 son 0 (ej. " 8.5")
    blank_pct(2)  <= '1' when (PCT_BCD(15 downto 12) = "0000" and PCT_BCD(11 downto 8) = "0000") else '0';

    -- Display AN1 (decenas del porcentaje = unidades de %): siempre encendido ('0') en RESULT (para ver "0.0")
    blank_pct(1)  <= '0';

    -- Display AN0 (decimas del porcentaje): siempre encendido ('0') en RESULT
    blank_pct(0)  <= '0';

    -- 2. CABLEADO FIJO DE LOS 32 BITS HACIA display_mux
    --    Mitad izquierda (bits 31..16 -> AN7..AN4) = Tiempo restante (TIME_BCD)
    --    Mitad derecha   (bits 15..0  -> AN3..AN0) = Porcentaje (PCT_BCD)
    --    (La senal BLANK decide luego que mitad se ve y cual permanece apagada)
    DIGITS(31 downto 16) <= TIME_BCD; -- AN7=TIME_BCD(15..12), AN6=TIME_BCD(11..8), AN5=TIME_BCD(7..4), AN4=TIME_BCD(3..0)
    DIGITS(15 downto 0)  <= PCT_BCD;  -- AN3=PCT_BCD(15..12),  AN2=PCT_BCD(11..8),  AN1=PCT_BCD(7..4),  AN0=PCT_BCD(3..0)

    -- 3. SELECTOR DE VISIBILIDAD SEGUN LA FASE DEL JUEGO (combinacional puro)
    process(PHASE, blank_time, blank_pct) -- Se actualiza al instante al cambiar PHASE o los ceros a apagar
    begin
        case PHASE is

            when "00" => -- FASE IDLE: esperando a que el jugador pulse BTNC para empezar
                BLANK <= "11111111"; -- Apaga los 8 displays ('1' = apagado) para dejar la placa limpia en reposo
                DP    <= "11111111"; -- Apaga los 8 puntos decimales ('1' = punto apagado)

            when "01" => -- FASE SHOW: mostrando el color objetivo para memorizar
                BLANK <= blank_time & "1111"; -- Izquierda (AN7..AN4) muestra el tiempo; derecha (AN3..AN0) apagada ("1111")
                DP    <= "11011111";          -- Enciende solo el punto decimal de AN5 (bit 5 = '0') -> formato " 3.0"

            when "10" => -- FASE GUESS: jugador ajustando switches dentro del tiempo limite
                BLANK <= blank_time & "1111"; -- Izquierda (AN7..AN4) muestra la cuenta atras; derecha (AN3..AN0) apagada
                DP    <= "11011111";          -- Enciende solo el punto decimal de AN5 (bit 5 = '0') -> formato "10.0"

            when "11" => -- FASE RESULT: partida terminada, mostrando el porcentaje de acierto
                BLANK <= "1111" & blank_pct;  -- Izquierda (AN7..AN4) apagada ("1111"); derecha (AN3..AN0) muestra el %
                DP    <= "11111101";          -- Enciende solo el punto decimal de AN1 (bit 1 = '0') -> formato " 97.8"

            when others => -- Rama de seguridad por si PHASE toma un valor desconocido en simulacion
                BLANK <= "11111111"; -- Apaga todos los displays por seguridad
                DP    <= "11111111"; -- Apaga todos los puntos decimales por seguridad

        end case;
    end process;

end Behavioral;
