
-- Testbench automatically generated online
-- at https://vhdl.lapinoo.net
-- Generation date : Fri, 04 Dec 2026 11:23:55 GMT
-- Request id : cfwk-fed377c2-6b12a2cb98e01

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

    constant TbPeriod : time := 10 ns; -- ***EDIT*** Put right period here
    signal TbClock : std_logic := '0';
    signal TbSimEnded : std_logic := '0';

begin

    dut : antirrebote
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

        -- ***EDIT*** Add stimuli here
        -- Tras el reset la salida está a 0
        assert btn_out = '0'
            report "ERROR: btn_out deberia ser 0 tras el reset" severity error;

        -- Rebotes cortos 
        btn_in <= '1'; wait for 2*TbPeriod;
        btn_in <= '0'; wait for 1*TbPeriod;
        btn_in <= '1'; wait for 2*TbPeriod;
        btn_in <= '0'; wait for 3*TbPeriod;
        assert btn_out = '0'
            report "ERROR: los rebotes cortos no deben activar btn_out" severity error;

        -- Pulsacion real
        btn_in <= '1';
        wait for 3*TbPeriod;
        assert btn_out = '0'
            report "ERROR: btn_out no debe subir antes de N ciclos" severity error;
        wait for 4*TbPeriod;
        assert btn_out = '1'
            report "ERROR: btn_out deberia valer 1 tras mantener la pulsacion" severity error;

        -- Rebote al soltar
        btn_in <= '0'; wait for 2*TbPeriod;
        btn_in <= '1'; wait for 1*TbPeriod;
        btn_in <= '0'; wait for 2*TbPeriod;

        -- Se suelta
        wait for 8*TbPeriod;
        assert btn_out = '0'
            report "ERROR: btn_out deberia volver a 0 al soltar" severity error;

        report "Simulacion terminada" severity note;
        TbSimEnded <= '1';
        wait;
    end process;

end tb;

-- Configuration block below is required by some simulators. Usually no need to edit.

configuration cfg_tb_antirrebote of tb_antirrebote is
    for tb
    end for;
end cfg_tb_antirrebote;