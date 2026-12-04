----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 03.12.2026 18:31:17
-- Design Name: 
-- Module Name: sincronizador - Behavioral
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

entity sincronizador is
  port ( 
         clk     : in  std_logic;
         rst_n   : in  std_logic;
         btn_in  : in  std_logic; 
         btn_out : out std_logic ); 
end entity;

architecture behavioral of sincronizador is
  signal s0, s1 : std_logic := '0';
begin
  process (clk, rst_n) --Reset asíncrono
  begin
    if rst_n = '0' then
      s0 <= '0';
      s1 <= '0';
    elsif rising_edge(clk) then
      s0 <= btn_in;
      s1 <= s0;
    end if;
  end process;

  btn_out <= s1;
end architecture;
