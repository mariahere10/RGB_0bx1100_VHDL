----------------------------------------------------------------------------------
-- MODULO: timer_monoestable
--
-- QUE ES: una cuenta atras, como el temporizador de la cocina.
--   1) Le dices cuanto tiempo (LOAD_VAL) y pulsas START.
--   2) Cada vez que llega un TICK, resta 1.
--   3) Cuando llega a 0, avisa poniendo DONE a '1'.
--
-- UNIDADES: 1 TICK = 1 decima de segundo.  Ejemplo: 30 = 3 segundos.
--
-- INDICE (buscar con Ctrl+F):
--   [1] Librerias
--   [2] Entradas y salidas
--   [3] Memorias internas
--   [4] Proceso de la cuenta
--   [5] Salidas
----------------------------------------------------------------------------------

-- [1] LIBRERIAS -----------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;   -- tipos std_logic y std_logic_vector
use IEEE.NUMERIC_STD.ALL;      -- tipo unsigned, para poder sumar y restar

-- [2] ENTRADAS Y SALIDAS --------------------------------------------------------
entity timer_monoestable is
    port (
        CLK       : in  std_logic;   -- reloj de la placa (100 MHz)
        RESET     : in  std_logic;   -- reiniciar. OJO: actua cuando vale '0'
        TICK      : in  std_logic;   -- pulso cada 0,1 s (viene de clock_enable)
        START     : in  std_logic;   -- pulso de la FSM: "empieza a contar"
        LOAD_VAL  : in  std_logic_vector(7 downto 0);  -- tiempo a contar (0..255)
        DONE      : out std_logic;   -- '1' = se ha acabado el tiempo
        REMAINING : out std_logic_vector(7 downto 0)   -- tiempo que queda
    );
end entity;

architecture Behavioral of timer_monoestable is

    -- [3] MEMORIAS INTERNAS -----------------------------------------------------
    -- cnt guarda el numero que se va descontando.
    signal cnt    : unsigned(7 downto 0) := (others => '0');
    -- done_r recuerda si la cuenta ha terminado.
    signal done_r : std_logic := '0';

begin

    -- [4] PROCESO DE LA CUENTA --------------------------------------------------
    -- Se ejecuta cuando cambia CLK o RESET.
    process (CLK, RESET)
    begin
        -- [4a] RESET: manda sobre todo y no espera al reloj (asincrono)
        if RESET = '0' then
            cnt    <= (others => '0');   -- contador a cero
            done_r <= '0';               -- no hay ninguna cuenta terminada

        -- A partir de aqui solo se actua en el flanco de subida del reloj
        elsif rising_edge(CLK) then

            -- [4b] CARGAR: la FSM pide empezar una cuenta nueva
            if START = '1' then
                cnt <= unsigned(LOAD_VAL);         -- copia el tiempo pedido
                if unsigned(LOAD_VAL) = 0 then     -- si piden 0 decimas...
                    done_r <= '1';                 -- ...ya ha terminado
                else
                    done_r <= '0';                 -- cuenta en marcha
                end if;

            -- [4c] DESCONTAR: ha pasado 0,1 s y todavia queda tiempo
            elsif TICK = '1' and cnt /= 0 then     -- "/=" significa "distinto de"
                cnt <= cnt - 1;                    -- resta una decima
                -- Aqui cnt aun tiene el valor ANTIGUO (las senales se
                -- actualizan al final). Si valia 1, ahora pasa a 0.
                if cnt = 1 then
                    done_r <= '1';                 -- avisa: fin del tiempo
                end if;
            end if;
            -- Si no se cumple nada, cnt y done_r conservan su valor.
        end if;
    end process;

    -- [5] SALIDAS ---------------------------------------------------------------
    DONE      <= done_r;                           -- hacia la FSM
    REMAINING <= std_logic_vector(cnt);            -- hacia display y pantalla

end architecture;
