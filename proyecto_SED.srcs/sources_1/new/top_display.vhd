----------------------------------------------------------------------------------
-- MODULO: top_display   (TOP PROVISIONAL, solo para probar el paso 4)
--
-- QUE HACE EN LA PLACA:
--   * Los 4 digitos de la IZQUIERDA muestran siempre "1234".
--       -> Sirve para comprobar que el ORDEN de los digitos y la FORMA de
--          los numeros es correcta. Si ves "4321" o un numero raro, hay un
--          fallo en AN o en SEG (o en el .xdc).
--   * Los 4 digitos de la DERECHA muestran un cronometro en decimas de segundo
--     con punto decimal:  000.0  ->  025.5  y vuelve a 000.0
--       -> Una decima cada 0,1 s. Prueba bin2bcd + display_mux + dec7seg.
--   * SW0 = 1  -> pausa el cronometro.
--   * SW1 = 1  -> apaga los 4 digitos de la izquierda (prueba de BLANK).
--   * CPU RESET (boton rojo) -> pone el cronometro a 0.
--
-- POR QUE NO USO contador_8bits.vhd DE LA PRACTICA:
--   Ese contador (a) cuenta en CADA ciclo de reloj (100 MHz), asi que el numero
--   cambiaria 100 millones de veces por segundo y no se veria nada, (b) no tiene
--   entrada de habilitacion (EN) y (c) su reset es activo a '1', al reves que el
--   resto del proyecto. contador_mod hace lo mismo con MODULE => 256, tiene EN
--   y reset activo a '0', asi que encaja con todo lo demas.
--
-- GENERICOS: los valores por defecto son los de la placa. En un testbench se
--   pueden bajar (por ejemplo DIV_DECI => 20) para no esperar segundos reales.
--
-- ESTRUCTURA (solo conecta bloques):
--
--   CLK ---> clock_enable (1 kHz)  ----------------------------> display_mux
--   CLK ---> clock_enable (10 Hz) --+
--   SW0 ---> sincronizador ---------+--> (AND) --> contador_mod --> bin2bcd --+
--                                                                              |
--   "1234" fijo -----------------------------------------------------------+   |
--                                            DIGITS(31:0) <-----------------+---+
--   SW1 ---> sincronizador --> BLANK (digitos izq.)  --------> display_mux --> AN, SEG, DP
--
-- INDICE (buscar con Ctrl+F):
--   [1] Librerias
--   [2] Entradas y salidas (nombres = los del .xdc)
--   [3] Componentes
--   [4] Cables internos
--   [5] Relojes lentos
--   [6] Entradas sincronizadas
--   [7] Cronometro
--   [8] Preparar lo que se muestra
--   [9] Display
----------------------------------------------------------------------------------

-- [1] LIBRERIAS -----------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- [2] ENTRADAS Y SALIDAS --------------------------------------------------------
-- IMPORTANTE: los nombres de aqui deben ser IDENTICOS a los del fichero .xdc
-- (CLK100MHZ, CPU_RESETN, SW, AN, SEG, DP). Si no, Vivado no sabe que pin es cual.
entity top_display is
    generic (
        DIV_DISP : positive := 100_000;     -- 100 MHz / 100 000 = 1 kHz (refresco)
        DIV_DECI : positive := 10_000_000   -- 100 MHz / 10 000 000 = 10 Hz (decima)
    );
    port (
        CLK100MHZ  : in  std_logic;                       -- reloj 100 MHz
        CPU_RESETN : in  std_logic;                       -- boton reset, activo a '0'
        SW         : in  std_logic_vector(1 downto 0);    -- SW0 pausa, SW1 apaga izq.
        AN         : out std_logic_vector(7 downto 0);    -- anodos, activo a '0'
        SEG        : out std_logic_vector(6 downto 0);    -- SEG(0)=CA ... SEG(6)=CG
        DP         : out std_logic                        -- punto decimal, activo a '0'
    );
end entity;

architecture struct of top_display is

    -- [3] COMPONENTES -----------------------------------------------------------
    component clock_enable
        generic (DIV : positive := 4);
        port (
            CLK   : in  std_logic;
            RESET : in  std_logic;
            TICK  : out std_logic
        );
    end component;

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

    component sincronizador
        port (
            clk     : in  std_logic;
            rst_n   : in  std_logic;
            btn_in  : in  std_logic;
            btn_out : out std_logic
        );
    end component;

    component bin2bcd
        port (
            BIN : in  std_logic_vector(7 downto 0);
            BCD : out std_logic_vector(15 downto 0)
        );
    end component;

    component display_mux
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

    -- [4] CABLES INTERNOS -------------------------------------------------------
    signal tick_1k   : std_logic;                      -- pulso cada 1 ms
    signal tick_deci : std_logic;                      -- pulso cada 0,1 s
    signal sw_s      : std_logic_vector(1 downto 0);   -- switches ya sincronizados
    signal en_cuenta : std_logic;                      -- "cuenta una decima mas"
    signal cuenta    : std_logic_vector(7 downto 0);   -- cronometro en binario (0..255)
    signal bcd_cnt   : std_logic_vector(15 downto 0);  -- cronometro en 4 cifras
    signal digitos   : std_logic_vector(31 downto 0);  -- las 8 cifras a mostrar
    signal apagar    : std_logic_vector(7 downto 0);   -- BLANK de display_mux
    signal puntos    : std_logic_vector(7 downto 0);   -- DP de display_mux

begin

    -- [5] RELOJES LENTOS --------------------------------------------------------
    -- Cada clock_enable da un pulso de 1 ciclo cada DIV ciclos de reloj.
    u_ce_disp : clock_enable
        generic map (DIV => DIV_DISP)
        port map (CLK => CLK100MHZ, RESET => CPU_RESETN, TICK => tick_1k);

    u_ce_deci : clock_enable
        generic map (DIV => DIV_DECI)
        port map (CLK => CLK100MHZ, RESET => CPU_RESETN, TICK => tick_deci);

    -- [6] ENTRADAS SINCRONIZADAS ------------------------------------------------
    -- Todo lo que viene de fuera (switches, botones) pasa antes por un
    -- sincronizador de 2 flip-flops para evitar metaestabilidad.
    u_sync0 : sincronizador
        port map (clk => CLK100MHZ, rst_n => CPU_RESETN, btn_in => SW(0), btn_out => sw_s(0));

    u_sync1 : sincronizador
        port map (clk => CLK100MHZ, rst_n => CPU_RESETN, btn_in => SW(1), btn_out => sw_s(1));

    -- [7] CRONOMETRO ------------------------------------------------------------
    -- Cuenta una unidad cada decima, salvo si SW0 (pausa) esta a '1'.
    en_cuenta <= tick_deci and (not sw_s(0));

    -- Contador de 0 a 255 (modulo 256, 8 bits). Al llegar a 255 vuelve a 0.
    u_cuenta : contador_mod
        generic map (MODULE => 256, WIDTH => 8)
        port map (CLK   => CLK100MHZ,
                  RESET => CPU_RESETN,
                  EN    => en_cuenta,
                  Q     => cuenta,
                  WRAP  => open);

    -- Binario -> cifras decimales
    u_bcd : bin2bcd
        port map (BIN => cuenta, BCD => bcd_cnt);

    -- [8] PREPARAR LO QUE SE MUESTRA --------------------------------------------
    -- DIGITS: digitos 7..4 = "1234" fijo (x"1234"), digitos 3..0 = cronometro.
    -- (el operador & pega los dos trozos: 16 bits + 16 bits = 32 bits)
    digitos <= x"1234" & bcd_cnt;

    -- BLANK: los 4 digitos de la izquierda (7..4) se apagan con SW1; los 4 de
    -- la derecha (3..0) nunca se apagan.
    apagar <= sw_s(1) & sw_s(1) & sw_s(1) & sw_s(1) & "0000";

    -- DP: punto decimal solo en el digito 1  ->  "025.5"
    --                digito 7 6 5 4 3 2 1 0
    puntos <=                "00000010";

    -- [9] DISPLAY ---------------------------------------------------------------
    u_display : display_mux
        port map (CLK     => CLK100MHZ,
                  RESET   => CPU_RESETN,
                  TICK_1K => tick_1k,
                  DIGITS  => digitos,
                  BLANK   => apagar,
                  DP      => puntos,
                  AN      => AN,
                  SEG     => SEG,
                  DP_OUT  => DP);

end architecture;
