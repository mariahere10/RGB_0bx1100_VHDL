--------------------------------------------------------------------------------
-- Testbench generado con formato Lapinoo para: calc_error
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity calc_error_tb is
end calc_error_tb;

architecture behavior of calc_error_tb is

    -- Declaración del componente bajo prueba (UUT)
    component calc_error
        port (
            ORIG  : in  std_logic_vector(11 downto 0);
            USER  : in  std_logic_vector(11 downto 0);
            ERROR : out std_logic_vector(5 downto 0)
        );
    end component;

    -- Señales de entrada
    signal ORIG : std_logic_vector(11 downto 0) := (others => '0');
    signal USER : std_logic_vector(11 downto 0) := (others => '0');

    -- Señal de salida (renombrada para no chocar con 'severity error')
    signal ERROR_OUT : std_logic_vector(5 downto 0);

begin

    -- Instanciación de la Unit Under Test (UUT)
    uut : calc_error
        port map (
            ORIG  => ORIG,
            USER  => USER,
            ERROR => ERROR_OUT
        );

    -- Proceso de estímulos
    stim_proc : process
    begin
        -- Espera inicial de estabilización
        wait for 20 ns;

        -- 1. Colores iguales -> ERROR = 0
        ORIG <= x"000";
        USER <= x"000";
        wait for 20 ns;
        assert unsigned(ERROR_OUT) = 0
            report "ERROR en caso iguales (000 vs 000): se esperaba 0" severity error;

        ORIG <= x"C5E";
        USER <= x"C5E";
        wait for 20 ns;
        assert unsigned(ERROR_OUT) = 0
            report "ERROR en caso iguales (C5E vs C5E): se esperaba 0" severity error;

        -- 2. Colores opuestos -> ERROR = 45
        ORIG <= x"FFF";
        USER <= x"000";
        wait for 20 ns;
        assert unsigned(ERROR_OUT) = 45
            report "ERROR en caso opuestos (FFF vs 000): se esperaba 45" severity error;

        ORIG <= x"000";
        USER <= x"FFF";
        wait for 20 ns;
        assert unsigned(ERROR_OUT) = 45
            report "ERROR en caso opuestos (000 vs FFF): se esperaba 45" severity error;

        -- 3. Ejemplo del documento: (12,5,14) vs (11,6,13) -> ERROR = 3
        ORIG <= std_logic_vector(to_unsigned(12, 4)) &
                std_logic_vector(to_unsigned(5, 4))  &
                std_logic_vector(to_unsigned(14, 4));
        USER <= std_logic_vector(to_unsigned(11, 4)) &
                std_logic_vector(to_unsigned(6, 4))  &
                std_logic_vector(to_unsigned(13, 4));
        wait for 20 ns;
        assert unsigned(ERROR_OUT) = 3
            report "ERROR en ejemplo del documento: se esperaba 3" severity error;

        -- 4. Barrido completo de E = 0 a 45
        for e in 0 to 45 loop
            if e <= 15 then
                ORIG <= std_logic_vector(to_unsigned(e, 4)) & x"00";
            elsif e <= 30 then
                ORIG <= x"F" & std_logic_vector(to_unsigned(e - 15, 4)) & x"0";
            else
                ORIG <= x"FF" & std_logic_vector(to_unsigned(e - 30, 4));
            end if;
            USER <= x"000";
            wait for 10 ns;
            assert unsigned(ERROR_OUT) = e
                report "ERROR en barrido para E = " & integer'image(e) severity error;
        end loop;

        report "FIN DE SIMULACION: calc_error_tb superado sin errores.";
        wait;
    end process;

end behavior;
