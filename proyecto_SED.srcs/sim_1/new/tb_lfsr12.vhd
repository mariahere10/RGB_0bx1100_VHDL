-- Testbench automatically generated online
-- at https://vhdl.lapinoo.net
-- Generation date : Fri, 04 Dec 2026 17:57:13 GMT
-- Request id : cfwk-fed377c2-6b12fef9174d8

library ieee;
use ieee.std_logic_1164.all;

entity tb_lfsr12 is
end tb_lfsr12;

architecture tb of tb_lfsr12 is

    component lfsr12
        port (clk   : in std_logic;
              rst_n : in std_logic;
              en    : in std_logic;
              q     : out std_logic_vector (11 downto 0));
    end component;

    signal clk   : std_logic;
    signal rst_n : std_logic;
    signal en    : std_logic;
    signal q     : std_logic_vector (11 downto 0);

    constant TbPeriod : time := 10 ns;           -- 100 MHz
    signal TbClock    : std_logic := '0';
    signal TbSimEnded : std_logic := '0';

begin

    dut : lfsr12
    port map (clk   => clk,
              rst_n => rst_n,
              en    => en,
              q     => q);

    -- Generación del reloj
    TbClock <= not TbClock after TbPeriod/2 when TbSimEnded /= '1' else '0';
    clk <= TbClock;

    stimuli : process
        variable v : std_logic_vector (11 downto 0);
    begin
        en <= '0';

        -- Reset
        rst_n <= '0';
        wait for 100 ns;
        rst_n <= '1';
        wait for 100 ns;

        -- Tras el reset vale la semilla
        assert q = x"001"
            report "ERROR: tras el reset q deberia valer 001" severity error;

        -- Con en = 0 no avanza
        wait for 5*TbPeriod;
        assert q = x"001"
            report "ERROR: con en=0 q no debe cambiar" severity error;

        -- Con en = 1 recorre 4095 estados sin repetir la semilla ni caer en 000
        wait until rising_edge(clk);
        en <= '1';
        for i in 1 to 4094 loop
            wait until rising_edge(clk);
            wait for 1 ns;
            assert q /= x"001"
                report "ERROR: la semilla se repite antes de 4095 pasos" severity error;
            assert q /= x"000"
                report "ERROR: el LFSR ha caido en 000" severity error;
        end loop;

        -- Al paso 4095 vuelve a la semilla (periodo maximo)
        wait until rising_edge(clk);
        wait for 1 ns;
        assert q = x"001"
            report "ERROR: tras 4095 pasos deberia volver a 001" severity error;

        -- Con en = 0 se queda quieto
        wait until rising_edge(clk);
        wait for 1 ns;                      -- un paso mas: q cambia
        en <= '0';
        wait for 2*TbPeriod;
        v := q;
        wait for 5*TbPeriod;
        assert q = v
            report "ERROR: con en=0 q debe mantenerse" severity error;

        report "Simulacion terminada" severity note;
        TbSimEnded <= '1';
        wait;
    end process;

end tb;