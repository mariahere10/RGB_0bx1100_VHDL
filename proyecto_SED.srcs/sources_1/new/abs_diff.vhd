----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04.12.2026 16:40:18
-- Design Name: 
-- Module Name: abs_diff - Behavioral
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

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity abs_diff is
    port (
        A    : in  std_logic_vector(3 downto 0);
        B    : in  std_logic_vector(3 downto 0);
        DIFF : out std_logic_vector(3 downto 0)
    );
end abs_diff;

architecture Behavioral of abs_diff is
    signal a_u, b_u, res_u : unsigned(3 downto 0);
begin
    a_u <= unsigned(A);
    b_u <= unsigned(B);

    res_u <= (a_u - b_u) when (a_u >= b_u) else (b_u - a_u);

    DIFF <= std_logic_vector(res_u);
end Behavioral;
