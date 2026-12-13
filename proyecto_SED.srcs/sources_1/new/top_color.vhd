----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 13.12.2026 21:50:59
-- Design Name: 
-- Module Name: top_color - Structural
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

entity top_color is
    generic (
        -- Valores por defecto para el reloj real de 100 MHz de la Nexys 4 DDR
        DIV_PIXEL : positive := 4;          -- 100 MHz / 4 = 25 MHz (reloj de pixel VGA)
        DIV_DISP  : positive := 100_000;    -- 100 MHz / 100.000 = 1 kHz (refresco displays)
        DIV_DECI  : positive := 10_000_000; -- 100 MHz / 10.000.000 = 10 Hz (decimas de segundo)
        T_SHOW    : natural  := 30          -- Tiempo de memorizacion fijo: 30 decimas = 3.0 s
    );
    Port ( CLK : in STD_LOGIC;
           RESET : in STD_LOGIC;
           BTNC : in STD_LOGIC;
           SW : in STD_LOGIC_VECTOR (15 downto 0);
           VGA_R : out STD_LOGIC_VECTOR (3 downto 0);
           VGA_G : out STD_LOGIC_VECTOR (3 downto 0);
           VGA_B : out STD_LOGIC_VECTOR (3 downto 0);
           VGA_HS : out STD_LOGIC;
           VGA_VS : out STD_LOGIC;
           AN : out STD_LOGIC_VECTOR (7 downto 0);
           SEG : out STD_LOGIC_VECTOR (6 downto 0);
           DP : out STD_LOGIC);
end top_color;

architecture Structural of top_color is
-- SECCION 1: DECLARACION DE COMPONENTES (las "cajas" del sistema)
    -- ========================================================================

    -- 1.1 Divisor de frecuencia / habilitador de reloj (1 pulso cada DIV ciclos)
    component clock_enable is
        generic (
            DIV : positive := 100_000
        );
        port (
            CLK   : in  std_logic;
            RESET : in  std_logic;
            CE    : out std_logic
        );
    end component;

    -- 1.2 Sincronizador de doble biestable para evitar metaestabilidad en entradas
    component sincronizador is
        generic (
            N : positive := 1
        );
        port (
            CLK      : in  std_logic;
            SYNC_IN  : in  std_logic_vector(N-1 downto 0);
            SYNC_OUT : out std_logic_vector(N-1 downto 0)
        );
    end component;

    -- 1.3 Filtro antirrebote mecanico para el pulsador BTNC
    component antirrebote is
        port (
            CLK     : in  std_logic;
            RESET   : in  std_logic;
            BTN_IN  : in  std_logic;
            BTN_OUT : out std_logic
        );
    end component;

    -- 1.4 Detector de flanco de subida (convierte pulsacion larga en pulso de 1 ciclo)
    component edge_detector is
        port (
            CLK     : in  std_logic;
            SYNC_IN : in  std_logic;
            EDGE    : out std_logic
        );
    end component;

    -- 1.5 Maquina de estados finitos del juego (7 estados -> saca fase de 2 bits)
    component fsm_color is
        port (
            CLK         : in  std_logic;
            RESET       : in  std_logic;
            BTN_START   : in  std_logic;                    -- Pulso de BTNC
            TIMER_DONE  : in  std_logic;                    -- Aviso de fin de cuenta atras
            PHASE       : out std_logic_vector(1 downto 0); -- 00=IDLE, 01=SHOW, 10=GUESS, 11=RESULT
            LOAD_ORIG   : out std_logic;                    -- Orden de guardar color aleatorio
            LOAD_USER   : out std_logic;                    -- Orden de capturar switches del jugador
            START_TIMER : out std_logic;                    -- Orden de cargar y arrancar temporizador
            SEL_T       : out std_logic                     -- '0'=tiempo SHOW (3s), '1'=tiempo GUESS
        );
    end component;

    -- 1.6 Selector de tiempo segun fase (SHOW/GUESS) y dificultad (SW[13:12])
    component sel_tiempo is
        generic (
            T_SHOW : natural := 30
        );
        port (
            SEL_T  : in  std_logic;
            DIFF   : in  std_logic_vector(1 downto 0);
            T_LOAD : out std_logic_vector(7 downto 0)
        );
    end component;

    -- 1.7 Temporizador monoestable de cuenta atras (en decimas de segundo)
    component timer_monoestable is
        port (
            CLK      : in  std_logic;
            RESET    : in  std_logic;
            TICK     : in  std_logic;
            LOAD     : in  std_logic;
            DATA_IN  : in  std_logic_vector(7 downto 0);
            TIME_REM : out std_logic_vector(7 downto 0);
            DONE     : out std_logic
        );
    end component;

    -- 1.8 Contador modulo N (usado para generar parpadeo lento de 1 Hz)
    component contador_mod is
        generic (
            MODULE : positive := 10;
            WIDTH  : positive := 4
        );
        port (
            CLK   : in  std_logic;
            RESET : in  std_logic;
            EN    : in  std_logic;
            Q     : out std_logic_vector(WIDTH-1 downto 0);
            WRAP  : out std_logic
        );
    end component;

    -- 1.9 Generador pseudoaleatorio LFSR de 12 bits (4 bits R + 4 bits G + 4 bits B)
    component lfsr12 is
        port (
            CLK   : in  std_logic;
            RESET : in  std_logic;
            RND   : out std_logic_vector(11 downto 0)
        );
    end component;

    -- 1.10 Registro de 12 bits para almacenar un color RGB
    component reg_color is
        port (
            CLK   : in  std_logic;
            RESET : in  std_logic;
            LOAD  : in  std_logic;
            D     : in  std_logic_vector(11 downto 0);
            Q     : out std_logic_vector(11 downto 0)
        );
    end component;

    -- 1.11 Calculador de error absoluto |R1-R2| + |G1-G2| + |B1-B2| (rango 0..45)
    component calc_error is
        port (
            COL_ORIG : in  std_logic_vector(11 downto 0);
            COL_USER : in  std_logic_vector(11 downto 0);
            ERR      : out std_logic_vector(5 downto 0)
        );
    end component;

    -- 1.12 Memoria ROM que convierte el error (0..45) en porcentaje BCD (000.0..100.0)
    component rom_porcentaje is
        port (
            ERR     : in  std_logic_vector(5 downto 0);
            PCT_BCD : out std_logic_vector(15 downto 0)
        );
    end component;

    -- 1.13 Sincronizador VGA 640x480 @ 60 Hz
    component vga_sync is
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

    -- 1.14 Generador de imagen VGA segun fase y colores
    component pixel_gen is
        port (
            X        : in  std_logic_vector(9 downto 0);
            Y        : in  std_logic_vector(9 downto 0);
            VIDEO_ON : in  std_logic;
            PHASE    : in  std_logic_vector(1 downto 0);
            COL_ORIG : in  std_logic_vector(11 downto 0);
            COL_USER : in  std_logic_vector(11 downto 0);
            COL_LIVE : in  std_logic_vector(11 downto 0); -- Color en vivo de los switches durante GUESS
            PCT_BCD  : in  std_logic_vector(15 downto 0);
            BLINK    : in  std_logic;
            R        : out std_logic_vector(3 downto 0);
            G        : out std_logic_vector(3 downto 0);
            B        : out std_logic_vector(3 downto 0)
        );
    end component;

    -- 1.15 Conversor de tiempo binario (8 bits) a 4 digitos BCD (16 bits)
    component bin2bcd is
        port (
            BIN : in  std_logic_vector(7 downto 0);
            BCD : out std_logic_vector(15 downto 0)
        );
    end component;

    -- 1.16 Controlador de los 8 displays segun fase (Paso 9)
    component display_ctrl is
        port (
            PHASE    : in  std_logic_vector(1 downto 0);
            TIME_BCD : in  std_logic_vector(15 downto 0);
            PCT_BCD  : in  std_logic_vector(15 downto 0);
            DIGITS   : out std_logic_vector(31 downto 0);
            BLANK    : out std_logic_vector(7 downto 0);
            DP       : out std_logic_vector(7 downto 0)
        );
    end component;

    -- 1.17 Multiplexor fisico de los 8 displays a 1 kHz (Paso 4)
    component display_mux is
        port (
            CLK     : in  std_logic;
            RESET   : in  std_logic;
            TICK_1K : in  std_logic;
            DIGITS  : in  std_logic_vector(31 downto 0);
            BLANK   : in  std_logic_vector(7 downto 0);
            DP      : in  std_logic_vector(7 downto 0);
            AN      : out std_logic_vector(7 downto 0);
            SEG     : out std_logic_vector(6 downto 0);
            DP_OUT  : out std_logic
        );
    end component;

    -- ========================================================================
    -- SECCION 2: CABLES INTERNOS (SIGNALS) QUE UNEN LOS BLOQUES ENTRE SI
    -- ========================================================================

    -- Cables de habilitacion de reloj (pulsos de 1 ciclo)
    signal ce_pixel    : std_logic;                     -- Pulso a 25 MHz para VGA
    signal ce_disp     : std_logic;                     -- Pulso a 1 kHz para refresco de displays
    signal ce_deci     : std_logic;                     -- Pulso a 10 Hz (0.1 s) para temporizador

    -- Cables de entradas limpias y sincronizadas
    signal btn_sync    : std_logic;                     -- BTNC tras sincronizador
    signal btn_clean   : std_logic;                     -- BTNC tras antirrebote
    signal btn_pulse   : std_logic;                     -- Pulso limpio de 1 ciclo al pulsar BTNC
    signal sw_sync     : std_logic_vector(15 downto 0); -- 16 switches sincronizados

    -- Cables de control de la FSM
    signal phase       : std_logic_vector(1 downto 0);  -- Fase actual del juego
    signal load_orig   : std_logic;                     -- Captura color objetivo
    signal load_user   : std_logic;                     -- Captura color del jugador
    signal start_timer : std_logic;                     -- Arranca cuenta atras
    signal sel_t       : std_logic;                     -- Elige duracion SHOW vs GUESS

    -- Cables del subsistema de tiempo
    signal t_load      : std_logic_vector(7 downto 0);  -- Tiempo inicial cargado en el timer
    signal time_rem    : std_logic_vector(7 downto 0);  -- Tiempo restante en binario (decimas)
    signal timer_done  : std_logic;                     -- '1' cuando la cuenta atras llega a 0
    signal blink_cnt   : std_logic_vector(3 downto 0);  -- Contador para parpadeo visual

    -- Cables de la ruta de datos (colores, error y porcentaje)
    signal rnd_color   : std_logic_vector(11 downto 0); -- Color aleatorio continuo del LFSR
    signal col_orig    : std_logic_vector(11 downto 0); -- Color objetivo congelado de la partida
    signal col_user    : std_logic_vector(11 downto 0); -- Color elegido congelado al confirmar
    signal error_val   : std_logic_vector(5 downto 0);  -- Error absoluto (0 a 45)
    signal pct_bcd     : std_logic_vector(15 downto 0); -- Porcentaje en BCD (4 digitos)

    -- Cables del subsistema VGA
    signal video_on    : std_logic;                     -- '1' dentro de zona visible 640x480
    signal pixel_x     : std_logic_vector(9 downto 0);  -- Coordenada horizontal X (0..639)
    signal pixel_y     : std_logic_vector(9 downto 0);  -- Coordenada vertical Y (0..479)

    -- Cables del subsistema de 7 segmentos
    signal time_bcd    : std_logic_vector(15 downto 0); -- Tiempo restante convertido a BCD
    signal digits_bus  : std_logic_vector(31 downto 0); -- 8 digitos BCD hacia display_mux
    signal blank_bus   : std_logic_vector(7 downto 0);  -- Mascara de displays apagados
    signal dp_bus      : std_logic_vector(7 downto 0);  -- Mascara de puntos decimales
begin
-- ========================================================================
    -- SECCION 3: INSTANCIACION Y CABLEADO DE TODOS LOS BLOQUES (PORT MAPS)
    -- ========================================================================

    -- ------------------------------------------------------------------------
    -- BLOQUE 1: GENERADORES DE PULSOS DE RELOJ (CLOCK ENABLES)
    -- ------------------------------------------------------------------------
    U_CE_PIXEL : clock_enable
        generic map (DIV => DIV_PIXEL)   -- 25 MHz para sincronismo VGA
        port map (
            CLK   => CLK100MHZ,
            RESET => CPU_RESETN,
            CE    => ce_pixel
        );

    U_CE_DISP : clock_enable
        generic map (DIV => DIV_DISP)    -- 1 kHz para multiplexar los 8 displays
        port map (
            CLK   => CLK100MHZ,
            RESET => CPU_RESETN,
            CE    => ce_disp
        );

    U_CE_DECI : clock_enable
        generic map (DIV => DIV_DECI)    -- 10 Hz (1 pulso cada 0.1 segundos)
        port map (
            CLK   => CLK100MHZ,
            RESET => CPU_RESETN,
            CE    => ce_deci
        );

    -- ------------------------------------------------------------------------
    -- BLOQUE 2: ACONDICIONAMIENTO DE ENTRADAS (BOTON Y 16 SWITCHES)
    -- ------------------------------------------------------------------------
    U_SYNC_BTN : sincronizador
        generic map (N => 1)             -- Ancho 1 bit para el boton BTNC
        port map (
            CLK         => CLK100MHZ,
            SYNC_IN(0)  => BTNC,         -- Se indexa (0) porque SYNC_IN es un vector de 1 bit
            SYNC_OUT(0) => btn_sync
        );

    U_DEBOUNCE : antirrebote
        port map (
            CLK     => CLK100MHZ,
            RESET   => CPU_RESETN,
            BTN_IN  => btn_sync,
            BTN_OUT => btn_clean
        );

    U_EDGE_BTN : edge_detector
        port map (
            CLK     => CLK100MHZ,
            SYNC_IN => btn_clean,
            EDGE    => btn_pulse         -- Pulso limpio de 1 ciclo de reloj hacia la FSM
        );

    U_SYNC_SW : sincronizador
        generic map (N => 16)            -- Ancho 16 bits para todos los switches SW[15:0]
        port map (
            CLK      => CLK100MHZ,
            SYNC_IN  => SW,
            SYNC_OUT => sw_sync
        );

    -- ------------------------------------------------------------------------
    -- BLOQUE 3: MAQUINA DE ESTADOS PRINCIPAL (CEREBRO DEL JUEGO)
    -- ------------------------------------------------------------------------
    U_FSM : fsm_color
        port map (
            CLK         => CLK100MHZ,
            RESET       => CPU_RESETN,
            BTN_START   => btn_pulse,
            TIMER_DONE  => timer_done,
            PHASE       => phase,        -- Envia la fase actual a pixel_gen y display_ctrl
            LOAD_ORIG   => load_orig,
            LOAD_USER   => load_user,
            START_TIMER => start_timer,
            SEL_T       => sel_t
        );

    -- ------------------------------------------------------------------------
    -- BLOQUE 4: TEMPORIZACION Y PARPADEO
    -- ------------------------------------------------------------------------
    U_SEL_TIEMPO : sel_tiempo
        generic map (T_SHOW => T_SHOW)   -- 3.0 segundos por defecto en fase SHOW
        port map (
            SEL_T  => sel_t,
            DIFF   => sw_sync(13 downto 12), -- SW[13:12] seleccionan el nivel de dificultad
            T_LOAD => t_load
        );

    U_TIMER : timer_monoestable
        port map (
            CLK      => CLK100MHZ,
            RESET    => CPU_RESETN,
            TICK     => ce_deci,         -- Descuenta 1 unidad cada 0.1 segundos
            LOAD     => start_timer,
            DATA_IN  => t_load,
            TIME_REM => time_rem,
            DONE     => timer_done
        );

    U_BLINK : contador_mod
        generic map (
            MODULE => 10,                -- Cuenta 10 decimas (1 segundo completo)
            WIDTH  => 4
        )
        port map (
            CLK   => CLK100MHZ,
            RESET => CPU_RESETN,
            EN    => ce_deci,
            Q     => blink_cnt,          -- blink_cnt(3) alterna cada ~0.5 s para parpadeo
            WRAP  => open
        );

    -- ------------------------------------------------------------------------
    -- BLOQUE 5: RUTA DE DATOS (COLOR ALEATORIO, REGISTROS, ERROR Y ROM %)
    -- ------------------------------------------------------------------------
    U_LFSR : lfsr12
        port map (
            CLK   => CLK100MHZ,
            RESET => CPU_RESETN,
            RND   => rnd_color           -- Genera colores aleatorios de 12 bits constantemente
        );

    U_REG_ORIG : reg_color
        port map (
            CLK   => CLK100MHZ,
            RESET => CPU_RESETN,
            LOAD  => load_orig,          -- Solo guarda cuando la FSM pasa por el estado GEN
            D     => rnd_color,
            Q     => col_orig
        );

    U_REG_USER : reg_color
        port map (
            CLK   => CLK100MHZ,
            RESET => CPU_RESETN,
            LOAD  => load_user,          -- Solo guarda cuando la FSM pasa por el estado CALC
            D     => sw_sync(11 downto 0), -- SW[11:8]=R, SW[7:4]=G, SW[3:0]=B
            Q     => col_user
        );

    U_CALC_ERR : calc_error
        port map (
            COL_ORIG => col_orig,
            COL_USER => col_user,
            ERR      => error_val        -- Error total entre 0 y 45
        );

    U_ROM_PCT : rom_porcentaje
        port map (
            ERR     => error_val,
            PCT_BCD => pct_bcd           -- Porcentaje ya listo en 4 digitos BCD
        );

    -- ------------------------------------------------------------------------
    -- BLOQUE 6A: SALIDA DE VIDEO VGA (640x480 @ 60 Hz)
    -- ------------------------------------------------------------------------
    U_VGA_SYNC : vga_sync
        port map (
            CLK      => CLK100MHZ,
            RESET    => CPU_RESETN,
            CE_PIXEL => ce_pixel,
            HS       => VGA_HS,
            VS       => VGA_VS,
            VIDEO_ON => video_on,
            X        => pixel_x,
            Y        => pixel_y
        );

    U_PIXEL_GEN : pixel_gen
        port map (
            X        => pixel_x,
            Y        => pixel_y,
            VIDEO_ON => video_on,
            PHASE    => phase,
            COL_ORIG => col_orig,
            COL_USER => col_user,
            COL_LIVE => sw_sync(11 downto 0), -- Permite ver en vivo el color de los switches en GUESS
            PCT_BCD  => pct_bcd,
            BLINK    => blink_cnt(3),
            R        => VGA_R,
            G        => VGA_G,
            B        => VGA_B
        );

    -- ------------------------------------------------------------------------
    -- BLOQUE 6B: SALIDA DE DISPLAYS DE 7 SEGMENTOS (8 DIGITOS)
    -- ------------------------------------------------------------------------
    U_BIN2BCD : bin2bcd
        port map (
            BIN => time_rem,             -- Tiempo restante en binario (0..100)
            BCD => time_bcd              -- Tiempo restante en 4 digitos BCD
        );

    U_DISP_CTRL : display_ctrl
        port map (
            PHASE    => phase,
            TIME_BCD => time_bcd,
            PCT_BCD  => pct_bcd,
            DIGITS   => digits_bus,
            BLANK    => blank_bus,
            DP       => dp_bus
        );

    U_DISP_MUX : display_mux
        port map (
            CLK     => CLK100MHZ,
            RESET   => CPU_RESETN,
            TICK_1K => ce_disp,
            DIGITS  => digits_bus,
            BLANK   => blank_bus,
            DP      => dp_bus,
            AN      => AN,
            SEG     => SEG,
            DP_OUT  => DP
        );

end Structural;
