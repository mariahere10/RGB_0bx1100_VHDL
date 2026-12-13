----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 13.12.2026 20:55:42
-- Design Name: 
-- Module Name: display_mux - Behavioral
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

entity display_mux is
    Port ( CLK : in STD_LOGIC;
           RESET : in STD_LOGIC; -- activo a '0', asincrono
           TICK_1K : in STD_LOGIC; -- pulso de 1 kHz (refresco)
           DIGITS : in STD_LOGIC_VECTOR (31 downto 0); -- 8 digitos x 4 bits BCD
           BLANK : in STD_LOGIC_VECTOR (7 downto 0); -- '1' = apagar ese digito
           DP : in STD_LOGIC_VECTOR (7 downto 0); -- '0' = encender punto decimal
           AN : out STD_LOGIC_VECTOR (7 downto 0); -- anodos activos a '0'
           SEG : out STD_LOGIC_VECTOR (6 downto 0); -- segmentos activos a '0'
           DP_OUT : out STD_LOGIC); -- punto decimal activo a '0'
end display_mux;

architecture Behavioral of display_mux is
component contador_mod is
        generic (
            MODULE : positive := 8;
            WIDTH  : positive := 3
        );
        port (
            CLK   : in  std_logic;
            RESET : in  std_logic;
            EN    : in  std_logic;
            Q     : out std_logic_vector(WIDTH-1 downto 0);
            WRAP  : out std_logic
        );
    end component;

    component dec7seg is
        port (
            BCD : in  std_logic_vector(3 downto 0);
            SEG : out std_logic_vector(6 downto 0)
        );
    end component;

    signal sel_dig      : std_logic_vector(2 downto 0);
    signal bcd_actual   : std_logic_vector(3 downto 0);
    signal blank_actual : std_logic;
    signal dp_actual    : std_logic;
    signal seg_dec      : std_logic_vector(6 downto 0);
begin
-- Contador modulo 8 que avanza cada 1 ms (TICK_1K)
    U_CONT_ANODO : contador_mod
        generic map (
            MODULE => 8,
            WIDTH  => 3
        )
        port map (
            CLK   => CLK,
            RESET => RESET,
            EN    => TICK_1K,
            Q     => sel_dig,
            WRAP  => open
        );

    -- Multiplexor: elige el digito, el anodo, el blank y el punto decimal activo
    process(sel_dig, DIGITS, BLANK, DP)
    begin
        case sel_dig is
            when "000" => -- Display 0 (derecha)
                AN           <= "11111110";
                bcd_actual   <= DIGITS(3 downto 0);
                blank_actual <= BLANK(0);
                dp_actual    <= DP(0);
            when "001" => -- Display 1
                AN           <= "11111101";
                bcd_actual   <= DIGITS(7 downto 4);
                blank_actual <= BLANK(1);
                dp_actual    <= DP(1);
            when "010" => -- Display 2
                AN           <= "11111011";
                bcd_actual   <= DIGITS(11 downto 8);
                blank_actual <= BLANK(2);
                dp_actual    <= DP(2);
            when "011" => -- Display 3
                AN           <= "11110111";
                bcd_actual   <= DIGITS(15 downto 12);
                blank_actual <= BLANK(3);
                dp_actual    <= DP(3);
            when "100" => -- Display 4
                AN           <= "11101111";
                bcd_actual   <= DIGITS(19 downto 16);
                blank_actual <= BLANK(4);
                dp_actual    <= DP(4);
            when "101" => -- Display 5
                AN           <= "11011111";
                bcd_actual   <= DIGITS(23 downto 20);
                blank_actual <= BLANK(5);
                dp_actual    <= DP(5);
            when "110" => -- Display 6
                AN           <= "10111111";
                bcd_actual   <= DIGITS(27 downto 24);
                blank_actual <= BLANK(6);
                dp_actual    <= DP(6);
            when others => -- Display 7 (izquierda)
                AN           <= "01111111";
                bcd_actual   <= DIGITS(31 downto 28);
                blank_actual <= BLANK(7);
                dp_actual    <= DP(7);
        end case;
    end process;

    -- Decodificador BCD a 7 segmentos
    U_DEC : dec7seg
        port map (
            BCD => bcd_actual,
            SEG => seg_dec
        );

    -- Si BLANK='1', apagamos todos los segmentos y el punto decimal
    SEG    <= "1111111" when blank_actual = '1' else seg_dec;
    DP_OUT <= '1'       when blank_actual = '1' else dp_actual;

end Behavioral;
