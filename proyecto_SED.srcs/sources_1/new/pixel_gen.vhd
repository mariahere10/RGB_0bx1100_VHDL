library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity pixel_gen is
 port ( X        : in  std_logic_vector(9 downto 0);   -- de vga_sync
         Y        : in  std_logic_vector(9 downto 0);
         VIDEO_ON : in  std_logic;                      -- de vga_sync
         PHASE    : in  std_logic_vector(1 downto 0);   -- de fsm_color
         BLINK    : in  std_logic;                      -- parpadeo de 1 Hz
         COL_ORIG : in  std_logic_vector(11 downto 0);  -- color respuesta
         COL_USER : in  std_logic_vector(11 downto 0);  -- color del jugador
         SW_LIVE  : in  std_logic_vector(11 downto 0);  -- switches SW[11:0] sincronizados
         SW_NIVEL : in  std_logic_vector(1 downto 0);   -- nivel elegido (0 a 3), lo calcula top_color
         TIME_BAR : in  std_logic_vector(7 downto 0);   -- tiempo restante (décimas)
         PCT_INT  : in  std_logic_vector(6 downto 0);   -- porcentaje (0 a 100)
         R        : out std_logic_vector(3 downto 0);
         G        : out std_logic_vector(3 downto 0);
         B        : out std_logic_vector(3 downto 0) );
end pixel_gen;

architecture Behavioral of pixel_gen is

  component zona_rect
    generic ( X_MIN, X_MAX, Y_MIN, Y_MAX : natural );
    port ( X, Y : in  std_logic_vector(9 downto 0);
           IN_REGION : out std_logic );
  end component;

  signal in_marco_e, in_marco_i : std_logic;   -- marco exterior e interior
  signal in_c, in_i, in_d       : std_logic;   -- cuadrado central, izquierdo, derecho

  -- Geometría de la barra (4 píxeles por unidad, máximo 400)
  constant BAR_X0 : natural := 120;
  constant BAR_Y0 : natural := 300;
  constant BAR_Y1 : natural := 319;

  -- Indicadores de los switches (solo en GUESS): letra R/G/B y 4 dígitos 0/1 debajo
  constant IND_X0 : natural := 132;    -- columna donde empieza el grupo R
  constant IND_DX : natural := 140;    -- separación entre grupos (R, G, B)
  constant LBL_Y  : natural := 420;    -- fila donde empieza la letra
  constant DIG_Y  : natural := 442;    -- fila donde empiezan los dígitos
  -- Cada carácter es una matriz de 8x8 dibujada con píxeles de 2x2 (16x16 en pantalla)

  type glyph_t is array (0 to 7) of std_logic_vector(7 downto 0);
  type font_t  is array (0 to 16) of glyph_t;
  -- Índices: 0 = '0', 1 = '1', 2 = 'R', 3 = 'G', 4 = 'B', 5 = 'E', 6 = 'M', 7 = 'P', 8 = 'Z', 9 = 'A', 10 = 'N', 11 = 'I', 12 = 'V', 13 = 'L', 14 = '2', 15 = '3', 16 = '4'
  constant FONT : font_t := (
    (x"3C", x"66", x"6E", x"76", x"66", x"66", x"3C", x"00"),   -- 0
    (x"18", x"38", x"18", x"18", x"18", x"18", x"7E", x"00"),   -- 1
    (x"7C", x"66", x"66", x"7C", x"78", x"6C", x"66", x"00"),   -- R
    (x"3C", x"66", x"60", x"6E", x"66", x"66", x"3C", x"00"),   -- G
    (x"7C", x"66", x"66", x"7C", x"66", x"66", x"7C", x"00"),   -- B
    (x"7E", x"60", x"60", x"7C", x"60", x"60", x"7E", x"00"),   -- E
    (x"63", x"77", x"7F", x"6B", x"63", x"63", x"63", x"00"),   -- M
    (x"7C", x"66", x"66", x"7C", x"60", x"60", x"60", x"00"),   -- P
    (x"7E", x"06", x"0C", x"18", x"30", x"60", x"7E", x"00"),   -- Z
    (x"18", x"3C", x"66", x"66", x"7E", x"66", x"66", x"00"),   -- A
    (x"63", x"73", x"7B", x"7F", x"6F", x"67", x"63", x"00"),   -- N
    (x"3C", x"18", x"18", x"18", x"18", x"18", x"3C", x"00"),   -- I
    (x"66", x"66", x"66", x"66", x"66", x"3C", x"18", x"00"),   -- V
    (x"60", x"60", x"60", x"60", x"60", x"60", x"7E", x"00"),   -- L
    (x"3C", x"66", x"06", x"0C", x"18", x"30", x"7E", x"00"),   -- 2
    (x"3C", x"66", x"06", x"1C", x"06", x"66", x"3C", x"00"),   -- 3
    (x"0C", x"1C", x"3C", x"6C", x"7E", x"0C", x"0C", x"00")    -- 4
  );

  -- Texto de la pantalla de espera: E M P E Z A R (letras de 32x32 con pixeles de 4x4)
  type texto_t is array (0 to 6) of natural;
  constant EMPEZAR : texto_t := (5, 6, 7, 5, 8, 9, 2);
  constant TXT_X0  : natural := 196;   -- columna donde empieza el texto (centrado)
  constant TXT_Y   : natural := 224;   -- fila donde empieza el texto

  -- Indicador de dificultad en IDLE: texto N I V E L y debajo los números 1 2 3 4 (el elegido en blanco, los demás en gris)
  type nivel_t is array (0 to 4) of natural;
  constant NIVEL   : nivel_t := (10, 11, 12, 5, 13);
  constant NIV_X0  : natural := 264;   -- columna donde empieza NIVEL (centrado)
  constant NIV_Y   : natural := 330;   -- fila del texto NIVEL
  constant NIVD_X0 : natural := 240;   -- columna del primer número (centrado)
  constant NIVD_Y  : natural := 352;   -- fila de los números
  type num_t is array (0 to 3) of natural;
  constant NUM_NIV : num_t := (1, 14, 15, 16);   -- glifos de '1', '2', '3', '4'
  -- Cada número va encima de su switch: SW15 = 1, SW14 = 2, SW13 = 3, SW12 = 4

begin

  u_marco_e : zona_rect
    generic map (X_MIN => 20,  X_MAX => 619, Y_MIN => 20,  Y_MAX => 459)
    port map (X => X, Y => Y, IN_REGION => in_marco_e);

  u_marco_i : zona_rect
    generic map (X_MIN => 30,  X_MAX => 609, Y_MIN => 30,  Y_MAX => 449)
    port map (X => X, Y => Y, IN_REGION => in_marco_i);

  u_cuad_c : zona_rect
    generic map (X_MIN => 240, X_MAX => 399, Y_MIN => 100, Y_MAX => 259)
    port map (X => X, Y => Y, IN_REGION => in_c);

  u_cuad_i : zona_rect
    generic map (X_MIN => 120, X_MAX => 279, Y_MIN => 100, Y_MAX => 259)
    port map (X => X, Y => Y, IN_REGION => in_i);

  u_cuad_d : zona_rect
    generic map (X_MIN => 360, X_MAX => 519, Y_MIN => 100, Y_MAX => 259)
    port map (X => X, Y => Y, IN_REGION => in_d);

  process (X, Y, VIDEO_ON, PHASE, BLINK, COL_ORIG, COL_USER, SW_LIVE, SW_NIVEL, TIME_BAR, PCT_INT,
           in_marco_e, in_marco_i, in_c, in_i, in_d)
    variable xi, yi, len : natural;
    variable gx, dx, ch  : natural;
    variable rgb, lc     : std_logic_vector(11 downto 0);
  begin
    xi  := to_integer(unsigned(X));
    yi  := to_integer(unsigned(Y));
    rgb := x"000";                                   -- valor por defecto: negro

    case PHASE is

      when "00" =>                                   -- IDLE
        rgb := x"222";                               -- fondo gris oscuro
        if in_marco_e = '1' and in_marco_i = '0' and BLINK = '1' then
          rgb := x"FFF";                             -- marco blanco parpadeante
        end if;

        -- Texto EMPEZAR en el centro
        for k in 0 to 6 loop --Repite lo de dentro 7 veces, una por cada letra de la palabra.
          dx := TXT_X0 + 36 * k; --Calcula en qué columna empieza esa letra. Parte de TXT_X0 (196, donde empieza la primera) y suma 36 por cada letra anterior
          if yi >= TXT_Y and yi < TXT_Y + 32 and
             xi >= dx and xi < dx + 32 then --Pregunta si el píxel que se está dibujando ahora (xi, yi) cae dentro del cuadrado de esa letra.
            if FONT(EMPEZAR(k))((yi - TXT_Y) / 4)(7 - (xi - dx) / 4) = '1' then
            --EMPEZAR(k) es el número de la letra que toca.
            -- FONT(...) busca ese carácter en la tabla de letras, que es una cuadrícula de 8×8 puntos
            -- yi - TXT_Y) / 4 dice en qué fila de esa cuadrícula (0 a 7)
            -- (7 - (xi - dx) / 4) dice en qué columna (0 a 7)
            -- = '1' comprueba si ese punto de la letra está encendido
              rgb := x"FFF"; --Si el punto está encendido, pinta el píxel de blanco
            end if;
          end if;
        end loop;

        -- Indicador de dificultad: texto NIVEL (amarillo)
        for k in 0 to 4 loop
          dx := NIV_X0 + 24 * k;
          if yi >= NIV_Y and yi < NIV_Y + 16 and
             xi >= dx and xi < dx + 16 then
            if FONT(NIVEL(k))((yi - NIV_Y) / 2)(7 - (xi - dx) / 2) = '1' then
              rgb := x"FF0";
            end if;
          end if;
        end loop;

        -- Números 1 2 3 4 (uno por switch): el nivel elegido en blanco, los demás en gris
        for k in 0 to 3 loop
          dx := NIVD_X0 + 48 * k;
          if yi >= NIVD_Y and yi < NIVD_Y + 16 and
             xi >= dx and xi < dx + 16 then
            if k = to_integer(unsigned(SW_NIVEL)) then
              lc := x"FFF";                          -- elegido: blanco
            else
              lc := x"666";                          -- no elegido: gris
            end if;
            if FONT(NUM_NIV(k))((yi - NIVD_Y) / 2)(7 - (xi - dx) / 2) = '1' then
              rgb := lc;
            end if;
          end if;
        end loop;

      when "01" | "10" =>                            -- SHOW y GUESS
        if in_c = '1' then
          if PHASE = "01" then
            rgb := COL_ORIG;                         -- SHOW: color respuesta
          else
            rgb := COL_USER;                         -- GUESS: color del jugador
          end if;
        end if;
        len := to_integer(unsigned(TIME_BAR));
        if len > 100 then len := 100; end if;
        if yi >= BAR_Y0 and yi <= BAR_Y1 and
           xi >= BAR_X0 and xi < BAR_X0 + 4*len then
          rgb := x"FFF";                             -- barra de tiempo
        end if;

        -- Indicadores de los switches (solo en GUESS)
        if PHASE = "10" then
          for g in 0 to 2 loop                       -- g = 0: R, 1: G, 2: B
            gx := IND_X0 + IND_DX * g;

            -- Letra del canal, centrada sobre sus 4 dígitos
            if yi >= LBL_Y and yi < LBL_Y + 16 and
               xi >= gx + 40 and xi < gx + 56 then
              if g = 0 then
                lc := x"F00";                        -- R en rojo
              elsif g = 1 then
                lc := x"0F0";                        -- G en verde
              else
                lc := x"44F";                        -- B en azul
              end if;
              if FONT(2 + g)((yi - LBL_Y) / 2)(7 - (xi - gx - 40) / 2) = '1' then
              --FONT(2 + g) elige la letra.
              -- (yi - LBL_Y) / 2 dice en qué fila (0 a 7)
              -- 7 - (xi - gx - 40) / 2 dice en qué columna (0 a 7) estamos. xi - gx - 40 son los píxeles desde el borde izquierdo
              -- = '1' comprueba si ese punto de la letra está encendido
                rgb := lc;
              end if;
            end if;

            -- Los 4 dígitos del canal: 1 en blanco, 0 en gris
            for i in 0 to 3 loop
              dx := gx + 24 * i + 4;
              if yi >= DIG_Y and yi < DIG_Y + 16 and
                 xi >= dx and xi < dx + 16 then
                if SW_LIVE(11 - (4 * g + i)) = '1' then
                  ch := 1;
                  lc := x"FFF";
                else
                  ch := 0;
                  lc := x"666";
                end if;
                if FONT(ch)((yi - DIG_Y) / 2)(7 - (xi - dx) / 2) = '1' then
                  rgb := lc;
                end if;
              end if;
            end loop;
          end loop;
        end if;

      when "11" =>                                   -- RESULT
        if in_i = '1' then rgb := COL_ORIG; end if;  -- respuesta a la izquierda
        if in_d = '1' then rgb := COL_USER; end if;  -- jugador a la derecha
        len := to_integer(unsigned(PCT_INT));
        if len > 100 then len := 100; end if;
        if yi >= BAR_Y0 and yi <= BAR_Y1 and
           xi >= BAR_X0 and xi < BAR_X0 + 4*len then
          rgb := x"FFF";                             -- barra de porcentaje
        end if;

      when others =>
        null;

    end case;

    if VIDEO_ON = '0' then
      rgb := x"000";                                 -- negro fuera de la zona visible
    end if;

    R <= rgb(11 downto 8);
    G <= rgb(7 downto 4);
    B <= rgb(3 downto 0);
  end process;

end Behavioral;