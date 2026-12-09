----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 09.12.2026 18:35:06
-- Design Name: 
-- Module Name: zona_rect - Behavioral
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

entity zona_rect is
  generic ( X_MIN : natural := 0;
            X_MAX : natural := 639;
            Y_MIN : natural := 0;
            Y_MAX : natural := 479 );
  port ( X         : in  std_logic_vector(9 downto 0);   -- columna actual
         Y         : in  std_logic_vector(9 downto 0);   -- fila actual
         IN_REGION : out std_logic );                    -- '1' si está dentro
end zona_rect;

architecture Behavioral of zona_rect is

begin
IN_REGION <= '1' when (unsigned(X) >= X_MIN and unsigned(X) <= X_MAX and
                         unsigned(Y) >= Y_MIN and unsigned(Y) <= Y_MAX)
               else '0';
end Behavioral;
