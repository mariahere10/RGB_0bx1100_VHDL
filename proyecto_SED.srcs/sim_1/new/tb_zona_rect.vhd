
-- Testbench automatically generated online
-- at https://vhdl.lapinoo.net
-- Generation date : Wed, 09 Dec 2026 17:40:19 GMT
-- Request id : cfwk-fed377c2-6b199283965fb

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_zona_rect is
end tb_zona_rect;

architecture tb of tb_zona_rect is

    component zona_rect
      generic (X_MIN : natural;
                 X_MAX : natural;
                 Y_MIN : natural;
                 Y_MAX : natural);
        port (X         : in std_logic_vector (9 downto 0);
              Y         : in std_logic_vector (9 downto 0);
              IN_REGION : out std_logic);
    end component;

    signal X         : std_logic_vector (9 downto 0);
    signal Y         : std_logic_vector (9 downto 0);
    signal IN_REGION : std_logic;

begin

    dut : zona_rect
    generic map (X_MIN => 10,
                 X_MAX => 20,
                 Y_MIN => 5,
                 Y_MAX => 15)
    port map (X         => X,
              Y         => Y,
              IN_REGION => IN_REGION);

 stimuli : process
    begin
        -- Fuera
        X <= std_logic_vector(to_unsigned(0, 10));
        Y <= std_logic_vector(to_unsigned(0, 10));
        wait for 10 ns;
        assert IN_REGION = '0' report "Error: (0,0) deberia estar fuera" severity error;

        -- Dentro
        X <= std_logic_vector(to_unsigned(15, 10));
        Y <= std_logic_vector(to_unsigned(10, 10));
        wait for 10 ns;
        assert IN_REGION = '1' report "Error: (15,10) deberia estar dentro" severity error;
     report "Simulacion terminada";
    wait;
    end process;

end tb;

-- Configuration block below is required by some simulators. Usually no need to edit.

configuration cfg_tb_zona_rect of tb_zona_rect is
    for tb
    end for;
end cfg_tb_zona_rect;