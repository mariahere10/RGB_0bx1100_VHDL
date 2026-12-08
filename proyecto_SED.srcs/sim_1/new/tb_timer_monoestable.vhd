----------------------------------------------------------------------------------
-- TESTBENCH de timer_monoestable (plantilla de Lapinoo completada)
--
-- Necesita en el proyecto: timer_monoestable.vhd y clock_enable.vhd
--
-- El TICK lo genera el clock_enable de verdad. Para no esperar 0,1 s en
-- simulacion se usa DIV = 4: hay un TICK cada 4 ciclos de reloj.
--
-- INDICE (buscar con Ctrl+F):
--   [1] Componentes que se prueban
--   [2] Cables (senales)
--   [3] Conexiones y reloj
--   [4] Herramientas (comprobar, cargar, esperar_tick)
--   [5] PRUEBAS
--   [6] Resultado final
----------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;          -- para convertir entre numeros y bits

entity tb_timer_monoestable is     -- un testbench no tiene entradas ni salidas
end tb_timer_monoestable;

architecture tb of tb_timer_monoestable is

    -- [1] COMPONENTES QUE SE PRUEBAN --------------------------------------------
    component timer_monoestable
        port (CLK       : in std_logic;
              RESET     : in std_logic;
              TICK      : in std_logic;
              START     : in std_logic;
              LOAD_VAL  : in std_logic_vector (7 downto 0);
              DONE      : out std_logic;
              REMAINING : out std_logic_vector (7 downto 0));
    end component;

    component clock_enable          -- la "base reutilizable" del paso 1
        generic (DIV : positive := 4);
        port (CLK   : in  std_logic;
              RESET : in  std_logic;
              TICK  : out std_logic);
    end component;

    -- [2] CABLES ----------------------------------------------------------------
    signal CLK       : std_logic;
    signal RESET     : std_logic;
    signal TICK      : std_logic;
    signal START     : std_logic;
    signal LOAD_VAL  : std_logic_vector (7 downto 0);
    signal DONE      : std_logic;
    signal REMAINING : std_logic_vector (7 downto 0);

    constant TbPeriod : time := 10 ns;   -- 100 MHz, como la placa
    signal TbClock    : std_logic := '0';
    signal TbSimEnded : std_logic := '0';

begin

    -- [3] CONEXIONES Y RELOJ ----------------------------------------------------
    u_tick : clock_enable
        generic map (DIV => 4)
        port map (CLK => CLK, RESET => RESET, TICK => TICK);

    dut : timer_monoestable               -- dut = modulo que se esta probando
        port map (CLK       => CLK,
                  RESET     => RESET,
                  TICK      => TICK,
                  START     => START,
                  LOAD_VAL  => LOAD_VAL,
                  DONE      => DONE,
                  REMAINING => REMAINING);

    TbClock <= not TbClock after TbPeriod/2 when TbSimEnded /= '1' else '0';
    CLK <= TbClock;

    stimuli : process
        variable errores : natural := 0;  -- cuenta las pruebas que fallan

        -- [4] HERRAMIENTAS ------------------------------------------------------
        -- Compara las salidas con lo que deberian valer
        procedure comprobar(queda : natural; fin : std_logic; prueba : string) is
        begin
            if to_integer(unsigned(REMAINING)) /= queda or DONE /= fin then
                errores := errores + 1;
                report "FALLO en " & prueba & ": REMAINING = " &
                       integer'image(to_integer(unsigned(REMAINING))) &
                       ", DONE = " & std_logic'image(DONE) severity error;
            end if;
        end procedure;

        -- Espera a que llegue un TICK y a que el temporizador lo procese.
        -- Se mira en el flanco de BAJADA, cuando todo esta ya estable.
        procedure esperar_tick is
        begin
            wait until falling_edge(CLK) and TICK = '1';
            wait until falling_edge(CLK);
        end procedure;

        -- Da un pulso de START de 1 ciclo, justo despues de un TICK
        procedure cargar(valor : natural) is
        begin
            esperar_tick;
            LOAD_VAL <= std_logic_vector(to_unsigned(valor, 8));
            START    <= '1';
            wait until falling_edge(CLK);
            START    <= '0';
        end procedure;

    begin
        -- [5] PRUEBAS -----------------------------------------------------------
        -- Valores iniciales
        START    <= '0';
        LOAD_VAL <= (others => '0');

        -- PRUEBA 1: reset. OJO: se activa con '0' (Lapinoo lo pone al reves)
        RESET <= '0';
        wait for 30 ns;
        RESET <= '1';
        wait until falling_edge(CLK);
        comprobar(0, '0', "1 (reset)");

        -- PRUEBA 2: sin haber cargado nada, un TICK no hace nada
        esperar_tick;
        comprobar(0, '0', "2 (tick sin carga)");

        -- PRUEBA 3: cargar 5
        cargar(5);
        comprobar(5, '0', "3 (carga)");

        -- PRUEBA 4: mientras no llegue un TICK, no descuenta
        wait until falling_edge(CLK);
        comprobar(5, '0', "4 (sin tick)");

        -- PRUEBA 5: cuenta atras 4, 3, 2, 1
        for i in 4 downto 1 loop
            esperar_tick;
            comprobar(i, '0', "5 (cuenta atras)");
        end loop;

        -- PRUEBA 6: al llegar a 0 se activa DONE
        esperar_tick;
        comprobar(0, '1', "6 (fin de cuenta)");

        -- PRUEBA 7: se queda en 0 (no salta a 255)
        esperar_tick;
        comprobar(0, '1', "7 (se queda en 0)");

        -- PRUEBA 8: un nuevo START baja DONE
        cargar(3);
        comprobar(3, '0', "8 (nuevo START)");

        -- PRUEBA 9: se puede recargar a mitad de cuenta
        esperar_tick;
        cargar(10);
        comprobar(10, '0', "9 (recarga)");

        -- PRUEBA 10: START y TICK a la vez -> manda START
        wait until falling_edge(CLK) and TICK = '1';
        LOAD_VAL <= std_logic_vector(to_unsigned(7, 8));
        START    <= '1';
        wait until falling_edge(CLK);
        START    <= '0';
        comprobar(7, '0', "10 (START y TICK a la vez)");

        -- PRUEBA 11: cargar 0 -> termina al momento
        cargar(0);
        comprobar(0, '1', "11 (carga de 0)");

        -- PRUEBA 12: valor maximo
        cargar(255);
        comprobar(255, '0', "12 (carga de 255)");

        -- PRUEBA 13: reset en mitad de la cuenta, sin esperar al reloj
        RESET <= '0';
        wait for 1 ns;
        comprobar(0, '0', "13 (reset a mitad)");

        -- [6] RESULTADO FINAL ---------------------------------------------------
        if errores = 0 then
            report "TEST SUPERADO" severity note;
        else
            report "TEST NO SUPERADO: " & integer'image(errores) & " fallos"
                severity error;
        end if;

        TbSimEnded <= '1';   -- para el reloj
        wait;                -- fin
    end process;

end tb;

-- Bloque que genera Lapinoo; se deja igual
configuration cfg_tb_timer_monoestable of tb_timer_monoestable is
    for tb
    end for;
end cfg_tb_timer_monoestable;
end Behavioral;
