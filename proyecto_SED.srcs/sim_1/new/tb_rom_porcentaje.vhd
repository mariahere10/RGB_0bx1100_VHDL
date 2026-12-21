--------------------------------------------------------------------------------
-- Testbench generado con formato Lapinoo para: rom_porcentaje
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity rom_porcentaje_tb is
end rom_porcentaje_tb;

architecture behavior of rom_porcentaje_tb is

    component rom_porcentaje
        port (
            ERROR   : in  std_logic_vector(5 downto 0);
            PCT_BCD : out std_logic_vector(15 downto 0);
            PCT_INT : out std_logic_vector(6 downto 0)
        );
    end component;

    signal ERROR_IN : std_logic_vector(5 downto 0) := (others => '0');
    signal PCT_BCD  : std_logic_vector(15 downto 0);
    signal PCT_INT  : std_logic_vector(6 downto 0);

begin

    uut : rom_porcentaje
        port map (
            ERROR   => ERROR_IN,
            PCT_BCD => PCT_BCD,
            PCT_INT => PCT_INT
        );

    stim_proc : process
    begin
        wait for 20 ns;

        -- 1. Acierto exacto (E = 0 -> 100.0%)
        ERROR_IN <= std_logic_vector(to_unsigned(0, 6));
        wait for 20 ns;
        assert (PCT_BCD = x"1000" and unsigned(PCT_INT) = 100)
            report "Fallo en E = 0: se esperaba 100.0% (x1000, 100)" severity error;

        -- 2. Error minimo (E = 1 -> 99.1%)
        ERROR_IN <= std_logic_vector(to_unsigned(1, 6));
        wait for 20 ns;
        assert (PCT_BCD = x"0991" and unsigned(PCT_INT) = 99)
            report "Fallo en E = 1: se esperaba 99.1% (x0991, 99)" severity error;

        -- 3. Puntos intermedios de la curva (E = 15 -> 82.0%, E = 30 -> 51.5%)
        ERROR_IN <= std_logic_vector(to_unsigned(15, 6));
        wait for 20 ns;
        assert (PCT_BCD = x"0820" and unsigned(PCT_INT) = 82)
            report "Fallo en E = 15: se esperaba 82.0% (x0820, 82)" severity error;

        ERROR_IN <= std_logic_vector(to_unsigned(30, 6));
        wait for 20 ns;
        assert (PCT_BCD = x"0515" and unsigned(PCT_INT) = 52)
            report "Fallo en E = 30: se esperaba 51.5% (x0515, 52)" severity error;

        -- 4. Error maximo valido (E = 45 -> 0.0%)
        ERROR_IN <= std_logic_vector(to_unsigned(45, 6));
        wait for 20 ns;
        assert (PCT_BCD = x"0000" and unsigned(PCT_INT) = 0)
            report "Fallo en E = 45: se esperaba 0.0% (x0000, 0)" severity error;

        -- 5. Fuera de rango (E = 46..63 -> saturacion a 0.0%)
        ERROR_IN <= std_logic_vector(to_unsigned(50, 6));
        wait for 20 ns;
        assert (PCT_BCD = x"0000" and unsigned(PCT_INT) = 0)
            report "Fallo en E = 50: se esperaba saturacion a 0" severity error;

        -- 6. Barrido completo de todo el rango de entrada (0 a 63)
        for e in 0 to 63 loop
            ERROR_IN <= std_logic_vector(to_unsigned(e, 6));
            wait for 10 ns;
            if e > 45 then
                assert (PCT_BCD = x"0000" and unsigned(PCT_INT) = 0)
                    report "Fallo de saturacion en E = " & integer'image(e) severity error;
            end if;
        end loop;

        report "FIN DE SIMULACION: rom_porcentaje_tb superado sin errores.";
        wait;
    end process;

end behavior;
