----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04.12.2026 16:43:38
-- Design Name: 
-- Module Name: rom_porcentaje - Behavioral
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

entity rom_porcentaje is
    port (
        ERROR   : in  std_logic_vector(5 downto 0);
        PCT_BCD : out std_logic_vector(15 downto 0); 
        PCT_INT : out std_logic_vector(6 downto 0)  
    );
end rom_porcentaje;

architecture Behavioral of rom_porcentaje is

    type rom_entry_t is record
        bcd : std_logic_vector(15 downto 0);
        int : natural range 0 to 100;
    end record;

    type rom_array_t is array (0 to 45) of rom_entry_t;

   
    constant ROM_TABLE : rom_array_t := (
        0  => (x"1000", 100), 
        1  => (x"0978",  98), 
        2  => (x"0956",  96), 
        3  => (x"0933",  93), 
        4  => (x"0911",  91),
        5  => (x"0889",  89), 
        6  => (x"0867",  87), 
        7  => (x"0844",  84), 
        8  => (x"0822",  82), 
        9  => (x"0800",  80), 
        10 => (x"0778",  78), 
        11 => (x"0756",  76), 
        12 => (x"0733",  73), 
        13 => (x"0711",  71),
        14 => (x"0689",  69), 
        15 => (x"0667",  67), 
        16 => (x"0644",  64), 
        17 => (x"0622",  62), 
        18 => (x"0600",  60), 
        19 => (x"0578",  58), 
        20 => (x"0556",  56), 
        21 => (x"0533",  53), 
        22 => (x"0511",  51), 
        23 => (x"0489",  49), 
        24 => (x"0467",  47), 
        25 => (x"0444",  44),
        26 => (x"0422",  42), 
        27 => (x"0400",  40), 
        28 => (x"0378",  38), 
        29 => (x"0356",  36), 
        30 => (x"0333",  33), 
        31 => (x"0311",  31), 
        32 => (x"0289",  29), 
        33 => (x"0267",  27), 
        34 => (x"0244",  24), 
        35 => (x"0222",  22),
        36 => (x"0200",  20), 
        37 => (x"0178",  18), 
        38 => (x"0156",  16), 
        39 => (x"0133",  13), 
        40 => (x"0111",  11), 
        41 => (x"0089",   9), 
        42 => (x"0067",   7), 
        43 => (x"0044",   4), 
        44 => (x"0022",   2), 
        45 => (x"0000",   0) 
    );

    signal err_idx : natural range 0 to 63;

begin

    err_idx <= to_integer(unsigned(ERROR));

    process(err_idx)
    begin
        if err_idx <= 45 then
            PCT_BCD <= ROM_TABLE(err_idx).bcd;
            PCT_INT <= std_logic_vector(to_unsigned(ROM_TABLE(err_idx).int, 7));
        else
            PCT_BCD <= x"0000";
            PCT_INT <= (others => '0');
        end if;
    end process;

end Behavioral;
