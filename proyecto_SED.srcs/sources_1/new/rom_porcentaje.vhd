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
        0  => (x"1000", 100), -- 100.0%
        1  => (x"0991",  99), --  99.1%
        2  => (x"0981",  98), --  98.1%
        3  => (x"0971",  97), --  97.1%
        4  => (x"0961",  96), --  96.1%
        5  => (x"0950",  95), --  95.0%
        6  => (x"0939",  94), --  93.9%
        7  => (x"0928",  93), --  92.8%
        8  => (x"0916",  92), --  91.6%
        9  => (x"0903",  90), --  90.3%
        10 => (x"0891",  89), --  89.1%
        11 => (x"0877",  88), --  87.7%
        12 => (x"0864",  86), --  86.4%
        13 => (x"0850",  85), --  85.0%
        14 => (x"0835",  84), --  83.5%
        15 => (x"0820",  82), --  82.0%
        16 => (x"0804",  80), --  80.4%
        17 => (x"0788",  79), --  78.8%
        18 => (x"0771",  77), --  77.1%
        19 => (x"0753",  75), --  75.3%
        20 => (x"0735",  74), --  73.5%
        21 => (x"0717",  72), --  71.7%
        22 => (x"0697",  70), --  69.7%
        23 => (x"0677",  68), --  67.7%
        24 => (x"0656",  66), --  65.6%
        25 => (x"0635",  64), --  63.5%
        26 => (x"0613",  61), --  61.3%
        27 => (x"0589",  59), --  58.9%
        28 => (x"0566",  57), --  56.6%
        29 => (x"0541",  54), --  54.1%
        30 => (x"0515",  52), --  51.5%
        31 => (x"0488",  49), --  48.8%
        32 => (x"0461",  46), --  46.1%
        33 => (x"0432",  43), --  43.2%
        34 => (x"0403",  40), --  40.3%
        35 => (x"0372",  37), --  37.2%
        36 => (x"0341",  34), --  34.1%
        37 => (x"0308",  31), --  30.8%
        38 => (x"0274",  27), --  27.4%
        39 => (x"0239",  24), --  23.9%
        40 => (x"0202",  20), --  20.2%
        41 => (x"0165",  17), --  16.5%
        42 => (x"0126",  13), --  12.6%
        43 => (x"0085",   9), --   8.5%
        44 => (x"0043",   4), --   4.3%
        45 => (x"0000",   0)  --   0.0%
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