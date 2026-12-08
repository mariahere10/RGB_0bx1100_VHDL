----------------------------------------------------------------------------------
-- MODULO: sel_tiempo
--
-- QUE ES: un selector. No cuenta ni recuerda nada: solo elige que numero
--         se le va a cargar al temporizador.
--
--   TIMER_SEL = '0'  -> fase de MEMORIZAR (depende de la dificultad)
--   TIMER_SEL = '1'  -> fase de ADIVINAR  (siempre el mismo tiempo)
--
--   SW13 SW12 | tiempo para memorizar
--    0    0   |  5 s  (facil)
--    0    1   |  3 s
--    1    0   |  2 s
--    1    1   |  1 s  (dificil)
--
-- INDICE (buscar con Ctrl+F):
--   [1] Librerias
--   [2] Tiempos configurables  <-- AQUI se cambian los segundos
--   [3] Entradas y salidas
--   [4] Elegir segun dificultad
--   [5] Elegir segun la fase
----------------------------------------------------------------------------------

-- [1] LIBRERIAS -----------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;   -- tipos std_logic y std_logic_vector
use IEEE.NUMERIC_STD.ALL;      -- para convertir numeros a bits

entity sel_tiempo is
    -- [2] TIEMPOS CONFIGURABLES (en decimas de segundo: 50 = 5 s) ---------------
    generic (
        T_SHOW_0 : natural range 0 to 255 := 50;    -- memorizar, dificultad "00"
        T_SHOW_1 : natural range 0 to 255 := 30;    -- memorizar, dificultad "01"
        T_SHOW_2 : natural range 0 to 255 := 20;    -- memorizar, dificultad "10"
        T_SHOW_3 : natural range 0 to 255 := 10;    -- memorizar, dificultad "11"
        T_GUESS  : natural range 0 to 255 := 100    -- adivinar: 10 s
    );
    -- [3] ENTRADAS Y SALIDAS ----------------------------------------------------
    port (
        TIMER_SEL : in  std_logic;                     -- fase (lo dice la FSM)
        DIF       : in  std_logic_vector(1 downto 0);  -- SW13 y SW12
        LOAD_VAL  : out std_logic_vector(7 downto 0)   -- va al temporizador
    );
end entity;

architecture Dataflow of sel_tiempo is

    -- Cable interno: tiempo de memorizar ya elegido
    signal t_show : natural range 0 to 255;

begin

    -- [4] ELEGIR SEGUN DIFICULTAD -----------------------------------------------
    with DIF select
        t_show <= T_SHOW_0 when "00",
                  T_SHOW_1 when "01",
                  T_SHOW_2 when "10",
                  T_SHOW_3 when others;   -- "11" y cualquier otro caso

    -- [5] ELEGIR SEGUN LA FASE --------------------------------------------------
    -- to_unsigned(numero, 8) convierte el numero a 8 bits
    LOAD_VAL <= std_logic_vector(to_unsigned(T_GUESS, 8)) when TIMER_SEL = '1' else
                std_logic_vector(to_unsigned(t_show, 8));

end architecture;