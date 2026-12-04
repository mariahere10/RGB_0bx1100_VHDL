-- Testbench automatically generated online
-- at https://vhdl.lapinoo.net
-- Generation date : Fri, 04 Dec 2026 11:33:17 GMT
-- Request id : cfwk-fed377c2-6b12a4fd6a19d

library ieee;
use ieee.std_logic_1164.all;

entity tb_edge_detector is
end tb_edge_detector;

architecture tb of tb_edge_detector is

    component edge_detector
        port (clk   : in std_logic;
              rst_n : in std_logic;
              din   : in std_logic;
              pulso : out std_logic);
    end component;

    signal clk   : std_logic;
    signal rst_n : std_logic;
    signal din   : std_logic;
    signal pulso : std_logic;

    constant TbPeriod : time := 10 ns; -- ***EDIT*** Put right period here
    signal TbClock : std_logic := '0';
    signal TbSimEnded : std_logic := '0';

begin

    dut : edge_detector
    port map (clk   => clk,
              rst_n => rst_n,
              din   => din,
              pulso => pulso);

    -- Clock generation
    TbClock <= not TbClock after TbPeriod/2 when TbSimEnded /= '1' else '0';

    -- ***EDIT*** Check that clk is really your main clock signal
    clk <= TbClock;

    stimuli : process
    begin
        -- ***EDIT*** Adapt initialization as needed
        din <= '0';

        -- Reset generation
        -- ***EDIT*** Check that rst_n is really your reset signal
        rst_n <= '0';
        wait for 100 ns;
        rst_n <= '1';
        wait for 100 ns;

        -- ***EDIT*** Add stimuli here
         assert pulso = '0'
            report "ERROR: pulso deberia ser 0 en reposo" severity error;

        -- Flanco de subida
        wait until rising_edge(clk);
        din <= '1';
        wait for 2 ns;
        assert pulso = '1'
            report "ERROR: pulso deberia ser 1 en el ciclo del flanco" severity error;

        -- Un ciclo despues el pulso ya ha bajado
        wait until rising_edge(clk);
        wait for 2 ns;
        assert pulso = '0'
            report "ERROR: pulso debe durar un solo ciclo" severity error;

        wait for 5*TbPeriod;
        assert pulso = '0'
            report "ERROR: pulso no debe repetirse mientras din sigue a 1" severity error;

        -- Flanco de bajada, no pulso
        wait until rising_edge(clk);
        din <= '0';
        wait for 2 ns;
        assert pulso = '0'
            report "ERROR: el flanco de bajada no debe dar pulso" severity error;
        wait for 3*TbPeriod;

        -- Segundo flanco de subida
        wait until rising_edge(clk);
        din <= '1';
        wait for 2 ns;
        assert pulso = '1'
            report "ERROR: el segundo flanco deberia dar pulso" severity error;
        wait until rising_edge(clk);
        wait for 2 ns;
        assert pulso = '0'
            report "ERROR: el segundo pulso debe durar un ciclo" severity error;

        report "Simulacion terminada" severity note;

        -- Stop the clock and hence terminate the simulation
        TbSimEnded <= '1';
        wait;
    end process;

end tb;

-- Configuration block below is required by some simulators. Usually no need to edit.

configuration cfg_tb_edge_detector of tb_edge_detector is
    for tb
    end for;
end cfg_tb_edge_detector;