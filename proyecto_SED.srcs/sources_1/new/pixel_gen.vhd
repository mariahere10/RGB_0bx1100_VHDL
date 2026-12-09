----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 09.12.2026 18:37:06
-- Design Name: 
-- Module Name: pixel_gen - Behavioral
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

entity pixel_gen is
 port ( X        : in  std_logic_vector(9 downto 0);   -- de vga_sync
         Y        : in  std_logic_vector(9 downto 0);
         VIDEO_ON : in  std_logic;                      -- de vga_sync
         PHASE    : in  std_logic_vector(1 downto 0);   -- de fsm_color
         BLINK    : in  std_logic;                      -- parpadeo de 1 Hz
         COL_ORIG : in  std_logic_vector(11 downto 0);  -- color respuesta
         COL_USER : in  std_logic_vector(11 downto 0);  -- color del jugador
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

  process (X, Y, VIDEO_ON, PHASE, BLINK, COL_ORIG, COL_USER, TIME_BAR, PCT_INT,
           in_marco_e, in_marco_i, in_c, in_i, in_d)
    variable xi, yi, len : natural;
    variable rgb : std_logic_vector(11 downto 0);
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
