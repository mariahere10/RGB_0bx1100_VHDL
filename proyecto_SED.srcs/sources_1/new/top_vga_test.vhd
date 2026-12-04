library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity top_vga_test is
    port (
        CLK100MHZ  : in  std_logic;
        CPU_RESETN : in  std_logic; -- activo a cero
        BTNC       : in  std_logic;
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

    component sincronizador
        port (
            clk     : in  std_logic;
            rst_n   : in  std_logic;
            btn_in  : in  std_logic;
            btn_out : out std_logic
        );
    end component;

    component antirrebote
        generic (N : natural := 1_000_000);
        port (
            clk     : in  std_logic;
            rst_n   : in  std_logic;
            btn_in  : in  std_logic;
            btn_out : out std_logic
        );
    end component;

    component edge_detector
        port (
            clk   : in  std_logic;
            rst_n : in  std_logic;
            din   : in  std_logic;
            pulso : out std_logic
        );
    end component;
    
    component calc_error is
    port (
        ORIG  : in  std_logic_vector(11 downto 0);
        USER  : in  std_logic_vector(11 downto 0);
        ERROR : out std_logic_vector(5 downto 0)
    );
end component;

component rom_porcentaje is
    port (
        ERROR   : in  std_logic_vector(5 downto 0);
        PCT_BCD : out std_logic_vector(15 downto 0);
        PCT_INT : out std_logic_vector(6 downto 0)
    );
end component;

    signal tick_pix : std_logic;
    signal von      : std_logic;
    signal vx, vy   : std_logic_vector(9 downto 0);
    signal rgb      : std_logic_vector(11 downto 0);

    signal btnc_s, btnc_a, btnc_p : std_logic;
    signal invertir : std_logic := '0';
    
    signal col_orig_s : std_logic_vector(11 downto 0); 
signal col_user_s : std_logic_vector(11 downto 0); 
signal error_s    : std_logic_vector(5 downto 0); 
signal pct_bcd_s  : std_logic_vector(15 downto 0); 
signal pct_int_s  : std_logic_vector(6 downto 0);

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

    -- Cadena del botón: sincronizador -> antirrebote -> detector de flanco
    u_sync : sincronizador
        port map (clk => CLK100MHZ, rst_n => CPU_RESETN, btn_in => BTNC,   btn_out => btnc_s);

    u_ar : antirrebote
        port map (clk => CLK100MHZ, rst_n => CPU_RESETN, btn_in => btnc_s, btn_out => btnc_a);

    u_edge : edge_detector
        port map (clk => CLK100MHZ, rst_n => CPU_RESETN, din => btnc_a, pulso => btnc_p);
        
    U_CALC_ERROR : calc_error
        port map (ORIG  => col_orig_s, USER  => col_user_s, ERROR => error_s);

    U_ROM_PCT : rom_porcentaje
        port map (ERROR   => error_s,PCT_BCD => pct_bcd_s,PCT_INT => pct_int_s);

    -- Cada pulso de BTNC alterna "invertir"
    process (CLK100MHZ, CPU_RESETN)
    begin
        if CPU_RESETN = '0' then
            invertir <= '0';
        elsif rising_edge(CLK100MHZ) then
            if btnc_p = '1' then
                invertir <= not invertir;
            end if;
        end if;
    end process;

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

    -- Negro fuera de la zona visible; colores invertidos si invertir = '1'
    VGA_R <= "0000" when von = '0' else
             rgb(11 downto 8) when invertir = '0' else not rgb(11 downto 8);
    VGA_G <= "0000" when von = '0' else
             rgb(7 downto 4)  when invertir = '0' else not rgb(7 downto 4);
    VGA_B <= "0000" when von = '0' else
             rgb(3 downto 0)  when invertir = '0' else not rgb(3 downto 0);

end architecture;