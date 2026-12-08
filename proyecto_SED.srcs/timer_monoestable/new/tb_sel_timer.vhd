----------------------------------------------------------------------------------
-- TESTBENCH de sel_tiempo (plantilla de Lapinoo completada)
--
-- sel_tiempo es COMBINACIONAL: no tiene reloj ni reset. Solo hay que ponerle
-- unas entradas, esperar un poco y mirar la salida.
--
-- Tiempos en decimas de segundo: 50 = 5 s, 100 = 10 s
----------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;      -- para convertir los bits en un numero

entity tb_sel_tiempo is        -- un testbench no tiene entradas ni salidas
end tb_sel_tiempo;

architecture tb of tb_sel_tiempo is

    -- Modulo que se va a probar
    component sel_tiempo
        port (TIMER_SEL : in std_logic;
              DIF       : in std_logic_vector (1 downto 0);
              LOAD_VAL  : out std_logic_vector (7 downto 0));
    end component;

    -- Cables conectados al modulo
    signal TIMER_SEL : std_logic;
    signal DIF       : std_logic_vector (1 downto 0);
    signal LOAD_VAL  : std_logic_vector (7 downto 0);

begin

    dut : sel_tiempo           -- dut = modulo que se esta probando
    port map (TIMER_SEL => TIMER_SEL,
              DIF       => DIF,
              LOAD_VAL  => LOAD_VAL);

    stimuli : process
        variable errores : natural := 0;   -- cuenta las pruebas que fallan

        -- Herramienta: pone las entradas, espera y comprueba la salida
        procedure probar(sel      : std_logic;
                         dific    : std_logic_vector(1 downto 0);
                         esperado : natural) is
        begin
            TIMER_SEL <= sel;
            DIF       <= dific;
            wait for 10 ns;    -- tiempo para que la salida cambie
            if to_integer(unsigned(LOAD_VAL)) /= esperado then
                errores := errores + 1;
                report "FALLO: se esperaba " & integer'image(esperado) &
                       " y ha salido " &
                       integer'image(to_integer(unsigned(LOAD_VAL)))
                       severity error;
            end if;
        end procedure;

    begin
        -- FASE MEMORIZAR (TIMER_SEL = '0'): el tiempo depende de la dificultad
        probar('0', "00", 50);     -- 5 s
        probar('0', "01", 30);     -- 3 s
        probar('0', "10", 20);     -- 2 s
        probar('0', "11", 10);     -- 1 s

        -- FASE ADIVINAR (TIMER_SEL = '1'): siempre 10 s
        probar('1', "00", 100);
        probar('1', "01", 100);
        probar('1', "10", 100);
        probar('1', "11", 100);

        -- RESULTADO FINAL
        if errores = 0 then
            report "TEST SUPERADO" severity note;
        else
            report "TEST NO SUPERADO: " & integer'image(errores) & " fallos"
                severity error;
        end if;

        wait;                  -- fin de la simulacion
    end process;

end tb;

-- Bloque que genera Lapinoo; se deja igual
configuration cfg_tb_sel_tiempo of tb_sel_tiempo is
    for tb
    end for;
end cfg_tb_sel_tiempo;
