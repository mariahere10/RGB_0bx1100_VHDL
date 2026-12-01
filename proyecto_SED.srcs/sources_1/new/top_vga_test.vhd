library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity top_vga_test is
    port (
        CLK100MHZ  : in  std_logic;
        CPU_RESETN : in  std_logic; -- activo a cero                      
        VGA_R      : out std_logic_vector(3 downto 0);
        VGA_G      : out std_logic_vector(3 downto 0);
        VGA_B      : out std_logic_vector(3 downto 0);
        VGA_HS     : out std_logic;
        VGA_VS     : out std_logic
    );
end entity;

architecture struct of top_vga_test is

    -- Declaración de componentes
    component clock_enable
        generic (DIV : positive := 4);
        port (
            CLK   : in  std_logic;
            RESET : in  std_logic;
            TICK  : out std_logic
        );
    end component;

    component vga_sync
        port (
            CLK      : in  std_logic;
            RESET    : in  std_logic;
            CE_PIXEL : in  std_logic;
            HS       : out std_logic;
            VS       : out std_logic;
            VIDEO_ON : out std_logic;
            X        : out std_logic_vector(9 downto 0);
            Y        : out std_logic_vector(9 downto 0)
        );
    end component;

    signal tick_pix : std_logic;
    signal von      : std_logic;
    signal vx, vy   : std_logic_vector(9 downto 0);
    signal rgb      : std_logic_vector(11 downto 0);

begin

    -- Reloj de píxel
    u_ce : clock_enable
        generic map (DIV => 4)
        port map (CLK => CLK100MHZ, RESET => CPU_RESETN, TICK => tick_pix);

    -- Sincronismos y coordenadas
    u_vga : vga_sync
        port map (CLK      => CLK100MHZ,
                  RESET    => CPU_RESETN,
                  CE_PIXEL => tick_pix,
                  HS       => VGA_HS,
                  VS       => VGA_VS,
                  VIDEO_ON => von,
                  X        => vx,
                  Y        => vy);

    -- Barras de color según la columna
    process (vx)
        variable xi : natural range 0 to 1023;
    begin
        xi := to_integer(unsigned(vx));
        if    xi < 80  then rgb <= x"FFF"; -- blanco
        elsif xi < 160 then rgb <= x"FF0"; -- amarillo
        elsif xi < 240 then rgb <= x"0FF"; -- cian
        elsif xi < 320 then rgb <= x"0F0"; -- verde
        elsif xi < 400 then rgb <= x"F0F"; -- magenta
        elsif xi < 480 then rgb <= x"F00"; -- rojo
        elsif xi < 560 then rgb <= x"00F"; -- azul
        else                rgb <= x"000"; -- negro
        end if;
    end process;

    -- Negro fuera de la zona visible
    VGA_R <= rgb(11 downto 8) when von = '1' else "0000";
    VGA_G <= rgb(7 downto 4)  when von = '1' else "0000";
    VGA_B <= rgb(3 downto 0)  when von = '1' else "0000";

end architecture;