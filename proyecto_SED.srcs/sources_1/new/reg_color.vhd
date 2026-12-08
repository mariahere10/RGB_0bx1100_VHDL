----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04.12.2026 18:54:06
-- Design Name: 
-- Module Name: reg_color - Behavioral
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

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity reg_color is
 port ( 
         clk   : in  std_logic;
         rst_n : in  std_logic;
         load  : in  std_logic;                        -- '1' = guarda d
         d     : in  std_logic_vector(11 downto 0);    -- color a guardar
         q     : out std_logic_vector(11 downto 0) );  -- color guardado
end reg_color;

architecture Behavioral of reg_color is
signal reg : std_logic_vector(11 downto 0) := (others => '0');
begin
  process (clk, rst_n)
  begin
    if rst_n = '0' then
      reg <= (others => '0');
    elsif rising_edge(clk) then
      if load = '1' then
        reg <= d;                                      
      end if;
    end if;
  end process;

  q <= reg;
end Behavioral;
