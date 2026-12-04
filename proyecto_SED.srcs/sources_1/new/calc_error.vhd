----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04.12.2026 16:43:15
-- Design Name: 
-- Module Name: calc_error - Behavioral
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

entity calc_error is
    port (
        ORIG  : in  std_logic_vector(11 downto 0);
        USER  : in  std_logic_vector(11 downto 0);
        ERROR : out std_logic_vector(5 downto 0)
    );
end calc_error;

architecture Structural of calc_error is

    component abs_diff is
        port (
            A    : in  std_logic_vector(3 downto 0);
            B    : in  std_logic_vector(3 downto 0);
            DIFF : out std_logic_vector(3 downto 0)
        );
    end component;

    signal diff_r, diff_g, diff_b : std_logic_vector(3 downto 0);
    signal sum_err                : unsigned(5 downto 0);

begin

   
    DIFF_ROJO : abs_diff
        port map (
            A    => ORIG(11 downto 8),
            B    => USER(11 downto 8),
            DIFF => diff_r
        );

    
    DIFF_VERDE : abs_diff
        port map (
            A    => ORIG(7 downto 4),
            B    => USER(7 downto 4),
            DIFF => diff_g
        );

    
    DIFF_AZUL : abs_diff
        port map (
            A    => ORIG(3 downto 0),
            B    => USER(3 downto 0),
            DIFF => diff_b
        );

   
    sum_err <= resize(unsigned(diff_r), 6) +
               resize(unsigned(diff_g), 6) +
               resize(unsigned(diff_b), 6);

    ERROR <= std_logic_vector(sum_err);

end Structural;