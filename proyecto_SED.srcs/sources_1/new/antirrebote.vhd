----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 03.12.2026 18:32:45
-- Design Name: 
-- Module Name: antirrebote - Behavioral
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

entity antirrebote is
generic ( 
         N : natural := 1_000_000 );   -- 10 ms a 100 MHz
  port ( 
         clk     : in  std_logic;
         rst_n   : in  std_logic;
         btn_in  : in  std_logic;         
         btn_out : out std_logic );
end antirrebote;

architecture Behavioral of antirrebote is
  signal estable : std_logic := '0';
  signal cnt     : natural range 0 to N := 0;
begin
  process (clk, rst_n)
  begin
    if rst_n = '0' then
      estable <= '0';
      cnt     <= 0;
    elsif rising_edge(clk) then
      if btn_in /= estable then  -- la entrada difiere de lo aceptado
        if cnt = N then
          estable <= btn_in; -- lleva N ciclos distinta -> la acepto
          cnt     <= 0;
        else
          cnt <= cnt + 1;
        end if;
      else
        cnt <= 0; -- vuelve a coincidir: reinicio
      end if;
    end if;
  end process;

  btn_out <= estable;
end architecture;
