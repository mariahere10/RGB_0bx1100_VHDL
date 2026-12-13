-- Testbench automatically generated online
-- at https://vhdl.lapinoo.net
-- Generation date : 13.12.2026 12:36:00 UTC

library ieee;
use ieee.std_logic_1164.all;

entity tb_fsm_color is
end tb_fsm_color;

architecture tb of tb_fsm_color is

    component fsm_color
        port (CLK         : in std_logic;
              RESET       : in std_logic;
              START       : in std_logic;
              TIMER_DONE  : in std_logic;
              TIMER_START : out std_logic;
              TIMER_SEL   : out std_logic;
              LATCH_ORIG  : out std_logic;
              LATCH_USER  : out std_logic;
              PHASE       : out std_logic_vector (1 downto 0));
    end component;

    signal CLK         : std_logic;
    signal RESET       : std_logic;
    signal START       : std_logic;
    signal TIMER_DONE  : std_logic;
    signal TIMER_START : std_logic;
    signal TIMER_SEL   : std_logic;
    signal LATCH_ORIG  : std_logic;
    signal LATCH_USER  : std_logic;
    signal PHASE       : std_logic_vector (1 downto 0);

    constant TbPeriod : time := 10 ns; -- Reloj 100 MHz
    signal TbClock : std_logic := '0';
    signal TbSimEnded : std_logic := '0';

begin

    dut : fsm_color
    port map (CLK         => CLK,
              RESET       => RESET,
              START       => START,
              TIMER_DONE  => TIMER_DONE,
              TIMER_START => TIMER_START,
              TIMER_SEL   => TIMER_SEL,
              LATCH_ORIG  => LATCH_ORIG,
              LATCH_USER  => LATCH_USER,
              PHASE       => PHASE);

    -- Clock generation
    TbClock <= not TbClock after TbPeriod/2 when TbSimEnded /= '1' else '0';
    CLK <= TbClock;

    stimuli : process
    begin
        -- Inicialización de entradas
        START <= '0';
        TIMER_DONE <= '0';

        -- Reset inicial activo a nivel bajo
        RESET <= '0';
        wait for 30 ns;
        assert PHASE = "00"
            report "ERROR: Tras reset inicial debe estar en IDLE (00)" severity error;
        RESET <= '1';
        wait for 2 * TbPeriod;

        -- =========================================================
        -- 1. PARTIDA COMPLETA NORMAL (por fin de tiempo)
        -- =========================================================
        -- Pulso START -> pasa a GEN (1 ciclo) y luego a SHOW ("01")
        START <= '1';
        wait for TbPeriod;
        START <= '0';
        wait for TbPeriod;
        assert PHASE = "01"
            report "ERROR: Debe estar en fase SHOW (01)" severity error;

        -- Fin del tiempo de memorización -> pasa a START_GUESS y luego a GUESS ("10")
        wait for 3 * TbPeriod;
        TIMER_DONE <= '1';
        wait for TbPeriod;
        TIMER_DONE <= '0';
        wait for TbPeriod;
        assert PHASE = "10"
            report "ERROR: Debe estar en fase GUESS (10)" severity error;

        -- Fin del tiempo de juego -> pasa a CALC y luego a RESULT ("11")
        wait for 3 * TbPeriod;
        TIMER_DONE <= '1';
        wait for TbPeriod;
        TIMER_DONE <= '0';
        wait for TbPeriod;
        assert PHASE = "11"
            report "ERROR: Debe estar en fase RESULT (11)" severity error;

        -- Pulso START para salir de RESULT y volver a IDLE ("00")
        wait for 3 * TbPeriod;
        START <= '1';
        wait for TbPeriod;
        START <= '0';
        assert PHASE = "00"
            report "ERROR: Debe volver a IDLE (00) tras pulsar START en RESULT" severity error;

        -- =========================================================
        -- 2. CONFIRMAR ANTES DE TIEMPO EN GUESS
        -- =========================================================
        wait for 2 * TbPeriod;
        START <= '1'; -- IDLE -> GEN -> SHOW
        wait for TbPeriod;
        START <= '0';
        wait for 2 * TbPeriod;

        TIMER_DONE <= '1'; -- SHOW -> START_GUESS -> GUESS
        wait for TbPeriod;
        TIMER_DONE <= '0';
        wait for 2 * TbPeriod;

        -- En GUESS ("10"), pulsamos START con TIMER_DONE = '0'
        START <= '1';
        wait for TbPeriod;
        START <= '0';
        wait for TbPeriod;
        assert PHASE = "11"
            report "ERROR: Confirmar antes de tiempo no paso a RESULT (11)" severity error;

        -- =========================================================
        -- 3. RESET EN MITAD DE LA PARTIDA
        -- =========================================================
        wait for 2 * TbPeriod;
        RESET <= '0';
        wait for 2 * TbPeriod;
        assert PHASE = "00"
            report "ERROR: El reset no devolvio la maquina a IDLE (00)" severity error;
        RESET <= '1';
        wait for 2 * TbPeriod;

        report "FIN DE SIMULACION: tb_fsm_color (Lapinoo) superado sin errores.";

        -- Stop the clock and hence terminate the simulation
        TbSimEnded <= '1';
        wait;
    end process;

end tb;