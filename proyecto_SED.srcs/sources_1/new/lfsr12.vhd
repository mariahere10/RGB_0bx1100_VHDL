----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04.12.2026 18:49:37
-- Design Name: 
-- Module Name: lfsr12 - Behavioral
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

entity lfsr12 is
 port ( 
         clk   : in  std_logic;
         rst_n : in  std_logic;
         en    : in  std_logic;                       -- '1' = avanza un paso
         q     : out std_logic_vector(11 downto 0) ); -- valor pseudoaleatorio
end lfsr12;

architecture Behavioral of lfsr12 is
signal reg : std_logic_vector(11 downto 0) := x"001";  -- Distinta de 0
  signal fb  : std_logic;                                 -- Bit de realimentación
begin
-- Bits del registro que se usan para calcular el bit que entra
  fb <= reg(11) xor reg(10) xor reg(9) xor reg(3);

  process (clk, rst_n)
  begin
    if rst_n = '0' then
      reg <= x"001"; -- nunca todo ceros
    elsif rising_edge(clk) then
      if en = '1' then
        reg <= reg(10 downto 0) & fb;                     -- desplaza a la izquierda
      end if;
    end if;
  end process;

  q <= reg;
end Behavioral;
