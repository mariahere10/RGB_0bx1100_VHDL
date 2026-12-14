----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 13.12.2026 20:16:26
-- Design Name: 
-- Module Name: sel_tiempo - Behavioral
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

entity sel_tiempo is
    generic(
        T_SHOW : natural := 50; -- 3,0 segundos (30 decimas) por defecto
        T_GUESS : natural := 100 -- 10,0 segundos (100 decimas) en dificultad normal
    );
    Port ( TIMER_SEL : in STD_LOGIC;
           DIF : in STD_LOGIC_VECTOR (1 downto 0);
           LOAD_VAL : out STD_LOGIC_VECTOR (7 downto 0));
end sel_tiempo;

architecture Behavioral of sel_tiempo is
    signal val_int : natural range 0 to 255;
begin
-- Circuito puramente combinacional (como los decodificadores de clase)
    process(TIMER_SEL, DIF)
    begin
        if TIMER_SEL = '0' then
            -- Fase SHOW: tiempo para memorizar el color
            case DIF is
                when "00"   => val_int <= 100;     -- Facil: 10,0 s
                when "01"   => val_int <= T_SHOW; -- Normal: 5,0 s
                when "10"   => val_int <= 20;     -- Dificil: 2,0 s
                when others => val_int <= 15;     -- Experto: 1,5 s
            end case;
        else
            -- Fase GUESS: tiempo para ajustar los switches
            case DIF is
                when "00"   => val_int <= 150;     -- Facil: 15,0 s
                when "01"   => val_int <= T_GUESS; -- Normal: 10,0 s
                when "10"   => val_int <= 70;      -- Dificil: 7,0 s
                when others => val_int <= 50;      -- Experto: 5,0 s
            end case;
        end if;
    end process;

    LOAD_VAL <= std_logic_vector(to_unsigned(val_int, 8));

end Behavioral;
