----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 29.11.2026 17:53:23
-- Design Name: 
-- Module Name: contador_mod - Behavioral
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

entity contador_mod is
    generic (
        MODULE : positive := 8;
        WIDTH  : positive := 3
    );
    port (
        CLK   : in  std_logic;
        RESET : in  std_logic;   -- activo a '0', asincrono
        EN    : in  std_logic;
        Q     : out std_logic_vector(WIDTH-1 downto 0);
        WRAP  : out std_logic
    );
end entity;

architecture contador of contador_mod is
    signal cnt : unsigned(WIDTH-1 downto 0) := (others => '0');
begin
    process (CLK, RESET)
    begin
        if RESET = '0' then
            cnt <= (others => '0');
        elsif rising_edge(CLK) then
            if EN = '1' then
                if cnt = MODULE-1 then
                    cnt <= (others => '0');
                else
                    cnt <= cnt + 1;
                end if;
            end if;
        end if;
    end process;

    Q    <= std_logic_vector(cnt);
    WRAP <= '1' when (EN = '1' and cnt = MODULE-1) else '0';
    
end contador;