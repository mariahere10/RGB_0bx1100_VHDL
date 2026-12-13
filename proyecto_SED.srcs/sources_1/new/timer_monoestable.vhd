----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 13.12.2026 20:27:53
-- Design Name: 
-- Module Name: timer_monoestable - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity timer_monoestable is
    Port ( CLK : in STD_LOGIC;
           RESET : in STD_LOGIC; -- activo a '0', asincrono
           TICK : in STD_LOGIC; -- pulso de 1 ciclo cada 0,1 s
           START : in STD_LOGIC; -- carga LOAD_VAL y arranca
           LOAD_VAL : in STD_LOGIC_VECTOR (7 downto 0); -- valor inicial en decimas
           DONE : out STD_LOGIC; -- '1' al llegar a 0; baja con START
           REMAINING : out STD_LOGIC_VECTOR (7 downto 0)); -- tiempo restante en decimas
end timer_monoestable;

architecture Behavioral of timer_monoestable is
    signal count    : unsigned(7 downto 0) := (others => '0');
    signal done_reg : std_logic := '1';
begin
process(CLK, RESET)
    begin
        if RESET = '0' then
            count    <= (others => '0');
            done_reg <= '1';
        elsif rising_edge(CLK) then
            if START = '1' then
                count    <= unsigned(LOAD_VAL);
                done_reg <= '0';
            elsif TICK = '1' then
                if count > 0 then
                    if count = 1 then
                        count    <= (others => '0');
                        done_reg <= '1';
                    else
                        count <= count - 1;
                    end if;
                else
                    done_reg <= '1';
                end if;
            end if;
        end if;
    end process;

    DONE      <= done_reg;
    REMAINING <= std_logic_vector(count);

end Behavioral;
