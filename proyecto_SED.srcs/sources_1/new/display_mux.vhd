----------------------------------------------------------------------------------
-- MODULO: display_mux
--
-- QUE ES: el "director de orquesta" de los 8 displays de 7 segmentos.
--
-- EL PROBLEMA:
--   La Nexys tiene 8 digitos pero solo UN juego de 7 cables de segmentos
--   (SEG) compartido por todos. Si se enciende un 3 en un digito, saldria un 3
--   en TODOS. Los ANODOS (AN) sirven para elegir en que digito se dibuja.
--
-- LA SOLUCION (multiplexado):
--   Se enciende SOLO UN digito cada vez, y se va cambiando de digito muy
--   rapido (1 kHz = cada milisegundo). El ojo no ve el parpadeo y parece que
--   los 8 digitos estan encendidos a la vez.
--
--   instante 0: AN0 activo y SEG dibuja la cifra 0
--   instante 1: AN1 activo y SEG dibuja la cifra 1
--   ...
--   instante 7: AN7 activo y SEG dibuja la cifra 7
--   instante 8: vuelta a empezar
--
-- COMO SE ORGANIZAN LOS DATOS (muy importante):
--   DIGITS son 32 bits = 8 cifras de 4 bits. Digito 0 = el de la DERECHA.
--
--     digito 7   digito 6   digito 5   digito 4   digito 3  ...  digito 0
--     (izq.)                                                     (der.)
--     DIGITS     DIGITS     DIGITS     DIGITS     DIGITS         DIGITS
--     (31:28)    (27:24)    (23:20)    (19:16)    (15:12)        ( 3: 0)
--
--   BLANK(i) = '1'  -> el digito i se APAGA del todo (aunque DIGITS valga algo)
--   DP(i)    = '1'  -> se ENCIENDE el punto decimal del digito i
--                      (OJO: aqui el '1' significa encendido, como es natural.
--                       La inversion a "activo a 0" se hace dentro del modulo.)
--
-- SALIDAS HACIA LA PLACA (todas ACTIVAS A '0'):
--   AN     : 8 bits. El bit que vale '0' es el digito encendido en este instante.
--   SEG    : 7 bits. El segmento que vale '0' se enciende.
--   DP_OUT : 1 bit.  '0' = punto encendido.
--
-- NOTA SOBRE LAS ENTRADAS:
--   TICK_1K es un pulso de 1 ciclo cada milisegundo, lo da un clock_enable con
--   DIV = 100_000 (100 MHz / 100 000 = 1 kHz). El contador interno solo avanza
--   cuando llega ese pulso. He anadido RESET (no estaba en la tabla de la
--   propuesta) porque contador_mod lo necesita y todos los bloques lo llevan.
--
-- INDICE (buscar con Ctrl+F):
--   [1] Librerias
--   [2] Entradas y salidas
--   [3] Componentes que se usan por dentro
--   [4] Cables internos
--   [5] Contador de digito (0 a 7)
--   [6] Elegir las 4 cifras del digito activo
--   [7] Elegir que anodo se activa
--   [8] Segmentos y punto decimal
----------------------------------------------------------------------------------

-- [1] LIBRERIAS -----------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;   -- std_logic y std_logic_vector
use IEEE.NUMERIC_STD.ALL;      -- para convertir bits a numero entero

-- [2] ENTRADAS Y SALIDAS --------------------------------------------------------
entity display_mux is
    port (
        CLK     : in  std_logic;                       -- reloj de la placa (100 MHz)
        RESET   : in  std_logic;                       -- OJO: actua cuando vale '0'
        TICK_1K : in  std_logic;                       -- pulso cada 1 ms (clock_enable)
        DIGITS  : in  std_logic_vector(31 downto 0);   -- 8 cifras de 4 bits
        BLANK   : in  std_logic_vector(7 downto 0);    -- '1' = apagar ese digito
        DP      : in  std_logic_vector(7 downto 0);    -- '1' = encender su punto
        AN      : out std_logic_vector(7 downto 0);    -- anodos, activo a '0'
        SEG     : out std_logic_vector(6 downto 0);    -- segmentos, activo a '0'
        DP_OUT  : out std_logic                        -- punto decimal, activo a '0'
    );
end entity;

architecture rtl of display_mux is

    -- [3] COMPONENTES QUE SE USAN POR DENTRO ------------------------------------
    -- (hay que "presentarlos" antes del begin; igual que en la practica 2)

    -- Contador modulo N: aqui cuenta 0,1,2,...,7,0,1,...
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

    -- Decodificador de numero a segmentos
    component dec7seg
        port (
            BCD : in  std_logic_vector(3 downto 0);
            SEG : out std_logic_vector(6 downto 0)
        );
    end component;

    -- [4] CABLES INTERNOS -------------------------------------------------------
    signal sel      : std_logic_vector(2 downto 0);  -- digito activo ahora (0..7)
    signal idx      : integer range 0 to 7;          -- lo mismo pero como numero
    signal cifra    : std_logic_vector(3 downto 0);  -- cifra que toca dibujar
    signal seg_dec  : std_logic_vector(6 downto 0);  -- segmentos de esa cifra
    signal apagado  : std_logic;                     -- '1' si el digito activo esta apagado

begin

    -- [5] CONTADOR DE DIGITO (0 a 7) --------------------------------------------
    -- Avanza un paso cada vez que llega TICK_1K. Es decir, cambia de digito
    -- cada milisegundo.
    u_cont : contador_mod
        generic map (MODULE => 8, WIDTH => 3)
        port map (CLK   => CLK,
                  RESET => RESET,
                  EN    => TICK_1K,
                  Q     => sel,
                  WRAP  => open);        -- "open" = esta salida no la uso

    idx <= to_integer(unsigned(sel));    -- "101" -> 5

    -- [6] ELEGIR LAS 4 CIFRAS DEL DIGITO ACTIVO ---------------------------------
    -- Es un multiplexor de 8 a 1: segun sel, se coge un trozo distinto de DIGITS.
    with sel select
        cifra <= DIGITS( 3 downto  0) when "000",   -- digito 0 (derecha)
                 DIGITS( 7 downto  4) when "001",
                 DIGITS(11 downto  8) when "010",
                 DIGITS(15 downto 12) when "011",
                 DIGITS(19 downto 16) when "100",
                 DIGITS(23 downto 20) when "101",
                 DIGITS(27 downto 24) when "110",
                 DIGITS(31 downto 28) when others;  -- "111" -> digito 7 (izquierda)

    -- Esa cifra se traduce a segmentos con el decodificador
    u_dec : dec7seg
        port map (BCD => cifra,
                  SEG => seg_dec);

    -- [7] ELEGIR QUE ANODO SE ACTIVA --------------------------------------------
    -- Activo a '0': un solo '0' y siete '1'.
    with sel select
        AN <= "11111110" when "000",    -- AN0 (digito de la derecha)
              "11111101" when "001",
              "11111011" when "010",
              "11110111" when "011",
              "11101111" when "100",
              "11011111" when "101",
              "10111111" when "110",
              "01111111" when others;   -- AN7 (digito de la izquierda)

    -- [8] SEGMENTOS Y PUNTO DECIMAL ---------------------------------------------
    -- Se mira si el digito activo tiene BLANK a '1'.
    apagado <= BLANK(idx);

    -- Si esta apagado, todos los segmentos a '1' (= apagados, recuerda: activo a 0)
    SEG <= "1111111" when apagado = '1' else seg_dec;

    -- Punto: entrada DP positiva ('1' = encendido) -> salida activa a '0'.
    -- Si el digito esta apagado, tambien se apaga el punto.
    DP_OUT <= '1' when apagado = '1' else
              not DP(idx);

end architecture;
