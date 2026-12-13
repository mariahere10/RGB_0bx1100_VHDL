----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 13.12.2026 21:05:53
-- Design Name: 
-- Module Name: bin2bcd - Behavioral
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

entity bin2bcd is
    Port ( BIN : in STD_LOGIC_VECTOR (7 downto 0);
           BCD : out STD_LOGIC_VECTOR (15 downto 0)); -- [miles(4)][centenas(4)][decenas(4)][unidades(4)]
end bin2bcd;

architecture Behavioral of bin2bcd is

begin
-- Algoritmo Double Dabble (Shift-and-Add-3) combinacional
    process(BIN)
        variable shift_reg : unsigned(23 downto 0);
    begin
        shift_reg := (others => '0');
        shift_reg(7 downto 0) := unsigned(BIN);

        for i in 0 to 7 loop
            -- Si alguna cifra BCD es >= 5, sumamos 3 antes de desplazar
            if shift_reg(11 downto 8) >= 5 then
                shift_reg(11 downto 8) := shift_reg(11 downto 8) + 3;
            end if;
            if shift_reg(15 downto 12) >= 5 then
                shift_reg(15 downto 12) := shift_reg(15 downto 12) + 3;
            end if;
            if shift_reg(19 downto 16) >= 5 then
                shift_reg(19 downto 16) := shift_reg(19 downto 16) + 3;
            end if;
            if shift_reg(23 downto 20) >= 5 then
                shift_reg(23 downto 20) := shift_reg(23 downto 20) + 3;
            end if;

            -- Desplazamiento a la izquierda de 1 bit
            shift_reg := shift_reg(22 downto 0) & '0';
        end loop;

        BCD <= std_logic_vector(shift_reg(23 downto 8));
    end process;

end Behavioral;
