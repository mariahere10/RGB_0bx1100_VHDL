-- Testbench automatically generated online
-- at https://vhdl.lapinoo.net
-- Generation date : Tue, 08 Dec 2026 20:04:49 GMT
-- Request id : cfwk-fed377c2-6b1862e12b1e2

library ieee;
use ieee.std_logic_1164.all;

entity tb_antirrebote is
end tb_antirrebote;

architecture tb of tb_antirrebote is

    component antirrebote
        generic (N : natural := 1_000_000);
        port (clk     : in std_logic;
              rst_n   : in std_logic;
              btn_in  : in std_logic;
              btn_out : out std_logic);
    end component;

    signal clk     : std_logic;
    signal rst_n   : std_logic;
    signal btn_in  : std_logic;
    signal btn_out : std_logic;

    constant TbPeriod : time := 10 ns;
    signal TbClock : std_logic := '0';
    signal TbSimEnded : std_logic := '0';

begin

    dut : antirrebote
    generic map (N => 5)
    port map (clk     => clk,
              rst_n   => rst_n,
              btn_in  => btn_in,
              btn_out => btn_out);

    -- Clock generation
    TbClock <= not TbClock after TbPeriod/2 when TbSimEnded /= '1' else '0';

    -- ***EDIT*** Check that clk is really your main clock signal
    clk <= TbClock;

    stimuli : process
    begin
        -- ***EDIT*** Adapt initialization as needed
        btn_in <= '0';

        -- Reset generation
        -- ***EDIT*** Check that rst_n is really your reset signal
        rst_n <= '0';
        wait for 100 ns;
        rst_n <= '1';
        wait for 100 ns;

        -- Pulso corto (menos de N ciclos): debe ignorarse
        btn_in <= '1';
        wait for 2*TbPeriod;
        btn_in <= '0';
        wait for 10*TbPeriod;
        assert btn_out = '0'
            report "ERROR: un pulso corto no debe activar btn_out" severity error;

        -- Pulsación mantenida (más de N ciclos): debe aceptarse
        btn_in <= '1';
        wait for 10*TbPeriod;
        assert btn_out = '1'
            report "ERROR: btn_out deberia valer 1 con la pulsacion mantenida" severity error;

        -- Se suelta: la salida vuelve a 0
        btn_in <= '0';
        wait for 10*TbPeriod;
        assert btn_out = '0'
            report "ERROR: btn_out deberia valer 0 al soltar" severity error;

        report "Simulacion terminada" severity note;

        -- Stop the clock and hence terminate the simulation
        TbSimEnded <= '1';
        wait;
    end process;

end tb;

-- Configuration block below is required by some simulators. Usually no need to edit.

configuration cfg_tb_antirrebote of tb_antirrebote is
    for tb
    end for;
end cfg_tb_antirrebote;