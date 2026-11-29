----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 29.11.2026 18:33:02
-- Design Name: 
-- Module Name: vga_sync - Behavioral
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

entity vga_sync is
    port (
        CLK      : in  std_logic;
        RESET    : in  std_logic;   -- activo a '0', asincrono
        CE_PIXEL : in  std_logic;   -- pulso a 25 MHz
        HS       : out std_logic;
        VS       : out std_logic;
        VIDEO_ON : out std_logic;
        X        : out std_logic_vector(9 downto 0);
        Y        : out std_logic_vector(9 downto 0)
    );
end entity;

architecture rtl of vga_sync is

    -- Componente a instanciar (igual que la entity contador_mod)
    component contador_mod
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

    -- Horizontal (pixeles)
    constant H_VIS  : integer := 640;
    constant H_FP   : integer := 16;
    constant H_SYNC : integer := 96;
    constant H_BP   : integer := 48;
    constant H_TOT  : integer := H_VIS + H_FP + H_SYNC + H_BP;  -- 800
    -- Vertical (lineas)
    constant V_VIS  : integer := 480;
    constant V_FP   : integer := 10;
    constant V_SYNC : integer := 2;
    constant V_BP   : integer := 33;
    constant V_TOT  : integer := V_VIS + V_FP + V_SYNC + V_BP;  -- 525

    signal hq, vq : std_logic_vector(9 downto 0);
    signal h_wrap : std_logic;
    signal hx, vy : integer range 0 to 1023;

begin

    -- Columnas: avanza con cada pixel
    u_h : contador_mod
        generic map (MODULE => H_TOT, WIDTH => 10)
        port map (CLK   => CLK,
                  RESET => RESET,
                  EN    => CE_PIXEL,
                  Q     => hq,
                  WRAP  => h_wrap);

    -- Filas: avanza cuando termina una linea
    u_v : contador_mod
        generic map (MODULE => V_TOT, WIDTH => 10)
        port map (CLK   => CLK,
                  RESET => RESET,
                  EN    => h_wrap,
                  Q     => vq,
                  WRAP  => open);

    hx <= to_integer(unsigned(hq));
    vy <= to_integer(unsigned(vq));

    -- Sincronismos (activos a '0')
    HS <= '0' when (hx >= H_VIS + H_FP and hx < H_VIS + H_FP + H_SYNC) else '1';
    VS <= '0' when (vy >= V_VIS + V_FP and vy < V_VIS + V_FP + V_SYNC) else '1';

    -- Zona visible
    VIDEO_ON <= '1' when (hx < H_VIS and vy < V_VIS) else '0';

    X <= hq;
    Y <= vq;

end architecture;
