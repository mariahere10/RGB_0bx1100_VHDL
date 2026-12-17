library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity top_color is
    generic (
        -- Valores por defecto para la placa real (reloj de 100 MHz)
        DIV_PIXEL : positive := 4;           -- 100 MHz / 4 = 25 MHz (pixel VGA)
        DIV_DISP  : positive := 100_000;     -- 100 MHz / 100.000 = 1 kHz (displays)
        DIV_DECI  : positive := 10_000_000;  -- 100 MHz / 10.000.000 = 10 Hz (decimas)
        DB_N      : natural  := 1_000_000;   -- antirrebote: 10 ms a 100 MHz
        T_SHOW0   : natural  := 50;          -- memorizacion, dificultad 00: 5 s
        T_SHOW1   : natural  := 30;          -- dificultad 01: 3 s
        T_SHOW2   : natural  := 20;          -- dificultad 10: 2 s
        T_SHOW3   : natural  := 10;          -- dificultad 11: 1 s
        T_GUESS   : natural  := 100          -- tiempo para adivinar: 10 s
    );
    port (
        CLK100MHZ  : in  std_logic;
        CPU_RESETN : in  std_logic;                       -- activo a '0'
        BTNC       : in  std_logic;
        SW         : in  std_logic_vector(15 downto 0);
        VGA_R      : out std_logic_vector(3 downto 0);
        VGA_G      : out std_logic_vector(3 downto 0);
        VGA_B      : out std_logic_vector(3 downto 0);
        VGA_HS     : out std_logic;
        VGA_VS     : out std_logic;
        AN         : out std_logic_vector(7 downto 0);
        SEG        : out std_logic_vector(6 downto 0);
        DP         : out std_logic
    );
end top_color;

architecture Structural of top_color is

    ---------------------------------------------------------------------
    -- COMPONENTES (con los mismos nombres de puerto que cada entidad)
    ---------------------------------------------------------------------
    component clock_enable
        generic (DIV : positive := 4);
        port (CLK   : in  std_logic;
              RESET : in  std_logic;
              TICK  : out std_logic);
    end component;

    component sincronizador
        port (clk     : in  std_logic;
              rst_n   : in  std_logic;
              btn_in  : in  std_logic;
              btn_out : out std_logic);
    end component;

    component antirrebote
        generic (N : natural := 1_000_000);
        port (clk     : in  std_logic;
              rst_n   : in  std_logic;
              btn_in  : in  std_logic;
              btn_out : out std_logic);
    end component;

    component edge_detector
        port (clk   : in  std_logic;
              rst_n : in  std_logic;
              din   : in  std_logic;
              pulso : out std_logic);
    end component;

    component fsm_color
        port (CLK         : in  std_logic;
              RESET       : in  std_logic;
              START       : in  std_logic;
              TIMER_DONE  : in  std_logic;
              TIMER_START : out std_logic;
              TIMER_SEL   : out std_logic;
              LATCH_ORIG  : out std_logic;
              LATCH_USER  : out std_logic;
              PHASE       : out std_logic_vector(1 downto 0));
    end component;

    component sel_tiempo
        generic (T_SHOW_0 : natural range 0 to 255 := 50;
                 T_SHOW_1 : natural range 0 to 255 := 30;
                 T_SHOW_2 : natural range 0 to 255 := 20;
                 T_SHOW_3 : natural range 0 to 255 := 10;
                 T_GUESS  : natural range 0 to 255 := 100);
        port (TIMER_SEL : in  std_logic;
              DIF       : in  std_logic_vector(1 downto 0);
              LOAD_VAL  : out std_logic_vector(7 downto 0));
    end component;

    component timer_monoestable
        port (CLK       : in  std_logic;
              RESET     : in  std_logic;
              TICK      : in  std_logic;
              START     : in  std_logic;
              LOAD_VAL  : in  std_logic_vector(7 downto 0);
              DONE      : out std_logic;
              REMAINING : out std_logic_vector(7 downto 0));
    end component;

    component contador_mod
        generic (MODULE : positive := 8;
                 WIDTH  : positive := 3);
        port (CLK   : in  std_logic;
              RESET : in  std_logic;
              EN    : in  std_logic;
              Q     : out std_logic_vector(WIDTH-1 downto 0);
              WRAP  : out std_logic);
    end component;

    component lfsr12
        port (clk   : in  std_logic;
              rst_n : in  std_logic;
              en    : in  std_logic;
              q     : out std_logic_vector(11 downto 0));
    end component;

    component reg_color
        port (clk   : in  std_logic;
              rst_n : in  std_logic;
              load  : in  std_logic;
              d     : in  std_logic_vector(11 downto 0);
              q     : out std_logic_vector(11 downto 0));
    end component;

    component calc_error
        port (ORIG  : in  std_logic_vector(11 downto 0);
              USER  : in  std_logic_vector(11 downto 0);
              ERROR : out std_logic_vector(5 downto 0));
    end component;

    component rom_porcentaje
        port (ERROR   : in  std_logic_vector(5 downto 0);
              PCT_BCD : out std_logic_vector(15 downto 0);
              PCT_INT : out std_logic_vector(6 downto 0));
    end component;

    component vga_sync
        port (CLK      : in  std_logic;
              RESET    : in  std_logic;
              CE_PIXEL : in  std_logic;
              HS       : out std_logic;
              VS       : out std_logic;
              VIDEO_ON : out std_logic;
              X        : out std_logic_vector(9 downto 0);
              Y        : out std_logic_vector(9 downto 0));
    end component;

    component pixel_gen
        port (X        : in  std_logic_vector(9 downto 0);
              Y        : in  std_logic_vector(9 downto 0);
              VIDEO_ON : in  std_logic;
              PHASE    : in  std_logic_vector(1 downto 0);
              BLINK    : in  std_logic;
              COL_ORIG : in  std_logic_vector(11 downto 0);
              COL_USER : in  std_logic_vector(11 downto 0);
              SW_LIVE  : in  std_logic_vector(11 downto 0);
              SW_NIVEL : in  std_logic_vector(1 downto 0);
              TIME_BAR : in  std_logic_vector(7 downto 0);
              PCT_INT  : in  std_logic_vector(6 downto 0);
              R        : out std_logic_vector(3 downto 0);
              G        : out std_logic_vector(3 downto 0);
              B        : out std_logic_vector(3 downto 0));
    end component;

    component bin2bcd
        port (BIN : in  std_logic_vector(7 downto 0);
              BCD : out std_logic_vector(15 downto 0));
    end component;

    component display_ctrl
        port (PHASE    : in  std_logic_vector(1 downto 0);
              TIME_BCD : in  std_logic_vector(15 downto 0);
              PCT_BCD  : in  std_logic_vector(15 downto 0);
              DIGITS   : out std_logic_vector(31 downto 0);
              BLANK    : out std_logic_vector(7 downto 0);
              DP       : out std_logic_vector(7 downto 0));
    end component;

    component display_mux
        port (CLK     : in  std_logic;
              RESET   : in  std_logic;
              TICK_1K : in  std_logic;
              DIGITS  : in  std_logic_vector(31 downto 0);
              BLANK   : in  std_logic_vector(7 downto 0);
              DP      : in  std_logic_vector(7 downto 0);
              AN      : out std_logic_vector(7 downto 0);
              SEG     : out std_logic_vector(6 downto 0);
              DP_OUT  : out std_logic);
    end component;

    ---------------------------------------------------------------------
    -- SENALES INTERNAS
    ---------------------------------------------------------------------
    -- Habilitaciones de reloj
    signal ce_pixel  : std_logic;                      -- 25 MHz
    signal ce_disp   : std_logic;                      -- 1 kHz
    signal ce_deci   : std_logic;                      -- 10 Hz

    -- Entradas acondicionadas
    signal btn_sync  : std_logic;                      -- BTNC sincronizado
    signal btn_clean : std_logic;                      -- BTNC sin rebotes
    signal btn_pulse : std_logic;                      -- pulso de 1 ciclo
    signal sw_sync   : std_logic_vector(15 downto 0);  -- switches sincronizados
    signal dif       : std_logic_vector(1 downto 0);   -- nivel elegido (0 a 3)

    -- FSM y tiempo
    signal phase       : std_logic_vector(1 downto 0);
    signal latch_orig  : std_logic;
    signal latch_user  : std_logic;
    signal timer_start : std_logic;
    signal timer_sel   : std_logic;
    signal t_load      : std_logic_vector(7 downto 0);
    signal time_rem    : std_logic_vector(7 downto 0);
    signal timer_done  : std_logic;

    -- Parpadeo de 1 Hz (dos contadores: modulo 5 y modulo 2)
    signal blink_q0    : std_logic_vector(2 downto 0);
    signal blink_wrap  : std_logic;                    -- pulso cada 0,5 s
    signal blink_q1    : std_logic_vector(0 downto 0);
    signal blink       : std_logic;

    -- Datos del juego
    signal lfsr_q      : std_logic_vector(11 downto 0);
    signal col_orig    : std_logic_vector(11 downto 0);
    signal col_user    : std_logic_vector(11 downto 0);
    signal err         : std_logic_vector(5 downto 0);
    signal pct_bcd     : std_logic_vector(15 downto 0);
    signal pct_int     : std_logic_vector(6 downto 0);

    -- VGA
    signal video_on    : std_logic;
    signal pix_x       : std_logic_vector(9 downto 0);
    signal pix_y       : std_logic_vector(9 downto 0);

    -- Displays
    signal time_bcd    : std_logic_vector(15 downto 0);
    signal digits_bus  : std_logic_vector(31 downto 0);
    signal blank_bus   : std_logic_vector(7 downto 0);
    signal dp_bus      : std_logic_vector(7 downto 0);

begin

    -- Nivel de dificultad con 4 switches: SW15 = nivel 1, SW14 = 2, SW13 = 3, SW12 = 4
    -- Si hay varios subidos gana el de nivel más alto; si no hay ninguno, nivel 1
    dif <= "11" when sw_sync(12) = '1' else
           "10" when sw_sync(13) = '1' else
           "01" when sw_sync(14) = '1' else
           "00";

    ---------------------------------------------------------------------
    -- 1. HABILITACIONES DE RELOJ
    ---------------------------------------------------------------------
    U_CE_PIXEL : clock_enable
        generic map (DIV => DIV_PIXEL)
        port map (CLK => CLK100MHZ, RESET => CPU_RESETN, TICK => ce_pixel);

    U_CE_DISP : clock_enable
        generic map (DIV => DIV_DISP)
        port map (CLK => CLK100MHZ, RESET => CPU_RESETN, TICK => ce_disp);

    U_CE_DECI : clock_enable
        generic map (DIV => DIV_DECI)
        port map (CLK => CLK100MHZ, RESET => CPU_RESETN, TICK => ce_deci);

    ---------------------------------------------------------------------
    -- 2. ENTRADAS: BTNC (sincronizador -> antirrebote -> flanco) y SW
    ---------------------------------------------------------------------
    U_SYNC_BTN : sincronizador
        port map (clk => CLK100MHZ, rst_n => CPU_RESETN,
                  btn_in => BTNC, btn_out => btn_sync);

    U_DEBOUNCE : antirrebote
        generic map (N => DB_N)
        port map (clk => CLK100MHZ, rst_n => CPU_RESETN,
                  btn_in => btn_sync, btn_out => btn_clean);

    U_EDGE : edge_detector
        port map (clk => CLK100MHZ, rst_n => CPU_RESETN,
                  din => btn_clean, pulso => btn_pulse);

    -- El sincronizador es de 1 bit: se repite una vez por cada switch
    G_SYNC_SW : for i in 0 to 15 generate
        U_SYNC_SW : sincronizador
            port map (clk => CLK100MHZ, rst_n => CPU_RESETN,
                      btn_in => SW(i), btn_out => sw_sync(i));
    end generate;

    ---------------------------------------------------------------------
    -- 3. CONTROL
    ---------------------------------------------------------------------
    U_FSM : fsm_color
        port map (CLK         => CLK100MHZ,
                  RESET       => CPU_RESETN,
                  START       => btn_pulse,
                  TIMER_DONE  => timer_done,
                  TIMER_START => timer_start,
                  TIMER_SEL   => timer_sel,
                  LATCH_ORIG  => latch_orig,
                  LATCH_USER  => latch_user,
                  PHASE       => phase);

    ---------------------------------------------------------------------
    -- 4. TIEMPO Y PARPADEO
    ---------------------------------------------------------------------
    U_SEL_TIEMPO : sel_tiempo
        generic map (T_SHOW_0 => T_SHOW0,
                     T_SHOW_1 => T_SHOW1,
                     T_SHOW_2 => T_SHOW2,
                     T_SHOW_3 => T_SHOW3,
                     T_GUESS  => T_GUESS)
        port map (TIMER_SEL => timer_sel,
                  DIF       => dif,
                  LOAD_VAL  => t_load);

    U_TIMER : timer_monoestable
        port map (CLK       => CLK100MHZ,
                  RESET     => CPU_RESETN,
                  TICK      => ce_deci,
                  START     => timer_start,
                  LOAD_VAL  => t_load,
                  DONE      => timer_done,
                  REMAINING => time_rem);

    -- Parpadeo: modulo 5 sobre decimas (0,5 s) y modulo 2 sobre ese pulso (1 Hz)
    U_BLINK0 : contador_mod
        generic map (MODULE => 5, WIDTH => 3)
        port map (CLK => CLK100MHZ, RESET => CPU_RESETN,
                  EN => ce_deci, Q => blink_q0, WRAP => blink_wrap);

    U_BLINK1 : contador_mod
        generic map (MODULE => 2, WIDTH => 1)
        port map (CLK => CLK100MHZ, RESET => CPU_RESETN,
                  EN => blink_wrap, Q => blink_q1, WRAP => open);

    blink <= blink_q1(0);

    ---------------------------------------------------------------------
    -- 5. DATOS DEL JUEGO
    ---------------------------------------------------------------------
    U_LFSR : lfsr12
        port map (clk => CLK100MHZ, rst_n => CPU_RESETN,
                  en => '1', q => lfsr_q);              -- gira siempre

    U_REG_ORIG : reg_color
        port map (clk => CLK100MHZ, rst_n => CPU_RESETN,
                  load => latch_orig, d => lfsr_q, q => col_orig);

    U_REG_USER : reg_color
        port map (clk => CLK100MHZ, rst_n => CPU_RESETN,
                  load => latch_user, d => sw_sync(11 downto 0), q => col_user);

    U_CALC_ERROR : calc_error
        port map (ORIG => col_orig, USER => col_user, ERROR => err);

    U_ROM_PCT : rom_porcentaje
        port map (ERROR => err, PCT_BCD => pct_bcd, PCT_INT => pct_int);

    ---------------------------------------------------------------------
    -- 6A. VGA
    ---------------------------------------------------------------------
    U_VGA_SYNC : vga_sync
        port map (CLK => CLK100MHZ, RESET => CPU_RESETN, CE_PIXEL => ce_pixel,
                  HS => VGA_HS, VS => VGA_VS, VIDEO_ON => video_on,
                  X => pix_x, Y => pix_y);

    U_PIXEL_GEN : pixel_gen
        port map (X        => pix_x,
                  Y        => pix_y,
                  VIDEO_ON => video_on,
                  PHASE    => phase,
                  BLINK    => blink,
                  COL_ORIG => col_orig,
                  COL_USER => col_user,
                  SW_LIVE  => sw_sync(11 downto 0),
                  SW_NIVEL => dif,
                  TIME_BAR => time_rem,
                  PCT_INT  => pct_int,
                  R        => VGA_R,
                  G        => VGA_G,
                  B        => VGA_B);

    ---------------------------------------------------------------------
    -- 6B. DISPLAYS DE 7 SEGMENTOS
    ---------------------------------------------------------------------
    U_BIN2BCD : bin2bcd
        port map (BIN => time_rem, BCD => time_bcd);

    U_DISP_CTRL : display_ctrl
        port map (PHASE    => phase,
                  TIME_BCD => time_bcd,
                  PCT_BCD  => pct_bcd,
                  DIGITS   => digits_bus,
                  BLANK    => blank_bus,
                  DP       => dp_bus);

    U_DISP_MUX : display_mux
        port map (CLK     => CLK100MHZ,
                  RESET   => CPU_RESETN,
                  TICK_1K => ce_disp,
                  DIGITS  => digits_bus,
                  BLANK   => blank_bus,
                  DP      => dp_bus,
                  AN      => AN,
                  SEG     => SEG,
                  DP_OUT  => DP);

end Structural;