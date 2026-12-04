----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04.12.2026 12:08:54
-- Design Name: 
-- Module Name: edge_detector - Behavioral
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

entity edge_detector is
 port ( clk   : in  std_logic;
         rst_n : in  std_logic;
         din   : in  std_logic;
         pulso : out std_logic ); 
end edge_detector;

architecture Behavioral of edge_detector is
  signal prev : std_logic := '0';
begin
  process (clk, rst_n)
  begin
    if rst_n = '0' then
      prev <= '0';
    elsif rising_edge(clk) then
      prev <= din; -- valor del ciclo anterior
    end if;
  end process;

  pulso <= din and not prev;
end architecture;
