----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 29.11.2026 17:37:01
-- Design Name: 
-- Module Name: clock_enable - Behavioral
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

entity clock_enable is
    generic (DIV: positive := 4);
    port(
        CLK : in std_logic;
        RESET : in std_logic;
        TICK : out std_logic
    );    
end entity;

architecture clock of clock_enable is
    signal count : integer range 0 to DIV-1 := 0;
begin
    process(CLK, RESET)
    begin
        if RESET = '0' then
            count <= 0;
        elsif rising_edge(CLK) then
            if count = DIV-1 then
                count <= 0;
            else 
                count <= count + 1;
            end if;
        end if;
    end process;

    TICK <= '1' when count = DIV-1 else '0';
end clock;
