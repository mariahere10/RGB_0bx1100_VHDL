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
        1  => (x"0880",  88),
        2  => (x"0774",  77),
        3  => (x"0681",  68),
        4  => (x"0600",  60),
        5  => (x"0528",  53),
        6  => (x"0464",  46),
        7  => (x"0409",  41),
        8  => (x"0360",  36),
        9  => (x"0316",  32),
        10 => (x"0279",  28),
        11 => (x"0245",  25),
        12 => (x"0216",  22),
        13 => (x"0190",  19),
        14 => (x"0167",  17),
        15 => (x"0147",  15),
        16 => (x"0129",  13),
        17 => (x"0114",  11),
        18 => (x"0100",  10),
        19 => (x"0088",   9),
        20 => (x"0078",   8),
        21 => (x"0068",   7),
        22 => (x"0060",   6),
        23 => (x"0053",   5),
        24 => (x"0047",   5),
        25 => (x"0041",   4),
        26 => (x"0036",   4),
        27 => (x"0032",   3),
        28 => (x"0028",   3),
        29 => (x"0025",   2),
        30 => (x"0022",   2),
        31 => (x"0019",   2),
        32 => (x"0017",   2),
        33 => (x"0015",   1),
        34 => (x"0013",   1),
        35 => (x"0011",   1),
        36 => (x"0010",   1),
        37 => (x"0009",   1),
        38 => (x"0008",   1),
        39 => (x"0007",   1),
        40 => (x"0005",   1),
        41 => (x"0000",   0),
        42 => (x"0000",   0),
        43 => (x"0000",   0),
        44 => (x"0000",   0),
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