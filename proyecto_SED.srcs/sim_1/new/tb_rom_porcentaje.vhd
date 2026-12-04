--------------------------------------------------------------------------------
-- Testbench generado con formato Lapinoo para: rom_porcentaje
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity rom_porcentaje_tb is
end rom_porcentaje_tb;

architecture behavior of rom_porcentaje_tb is

    -- Declaración del componente bajo prueba (UUT)
    component rom_porcentaje
        port (
            ERROR   : in  std_logic_vector(5 downto 0);
            PCT_BCD : out std_logic_vector(15 downto 0);
            PCT_INT : out std_logic_vector(6 downto 0)
        );
    end component;

    -- Señales de entrada
    signal ERROR : std_logic_vector(5 downto 0) := (others => '0');

    -- Señales de salida
    signal PCT_BCD : std_logic_vector(15 downto 0);
    signal PCT_INT : std_logic_vector(6 downto 0);

begin

    -- Instanciación de la Unit Under Test (UUT)
    uut : rom_porcentaje
        port map (
            ERROR   => ERROR,
            PCT_BCD => PCT_BCD,
            PCT_INT => PCT_INT
        );

    -- Proceso de estímulos
    stim_proc : process
        variable prev_int : integer := 101;
        variable prev_bcd : unsigned(15 downto 0) := x"1001";
        variable curr_int : integer;
    begin
        wait for 20 ns;

        -- 1. Recorrido completo de las 46 entradas (0 a 45)
        for e in 0 to 45 loop
            ERROR <= std_logic_vector(to_unsigned(e, 6));
            wait for 10 ns;

            curr_int := to_integer(unsigned(PCT_INT));

            -- Comprobar extremos exactos
            if e = 0 then
                assert curr_int = 100 and PCT_BCD = x"1000"
                    report "ERROR en E=0: debe ser 100% (x1000)" severity error;
            elsif e = 45 then
                assert curr_int = 0 and PCT_BCD = x"0000"
                    report "ERROR en E=45: debe ser 0% (x0000)" severity error;
            end if;

            -- Comprobar monotonicidad decreciente (cada paso <= anterior)
            assert curr_int <= prev_int
                report "ERROR de monotonicidad en PCT_INT para E = " & integer'image(e) severity error;
            assert unsigned(PCT_BCD) <= prev_bcd
                report "ERROR de monotonicidad en PCT_BCD para E = " & integer'image(e) severity error;

            prev_int := curr_int;
            prev_bcd := unsigned(PCT_BCD);
        end loop;

        -- 2. Comprobar protección ante entradas fuera de rango (E > 45)
        ERROR <= std_logic_vector(to_unsigned(50, 6));
        wait for 10 ns;
        assert unsigned(PCT_INT) = 0 and PCT_BCD = x"0000"
            report "ERROR: entrada fuera de rango (>45) no devuelve 0" severity error;

        report "FIN DE SIMULACION: rom_porcentaje_tb superado sin errores.";
        wait;
    end process;

end behavior;