----------------------------------------------------------------------------------
-- MODULO: dec7seg
--
-- QUE ES: un "traductor". Recibe un numero de 0 a 9 (en binario, 4 bits) y
--         devuelve que segmentos del display hay que encender para dibujarlo.
--         No tiene reloj ni memoria: es COMBINACIONAL (la salida cambia en
--         cuanto cambia la entrada).
--
-- COMO ES UN DISPLAY DE 7 SEGMENTOS (cada letra es un segmento / un LED):
--
--          --a--
--         |     |
--         f     b
--         |     |
--          --g--
--         |     |
--         e     c
--         |     |
--          --d--
--
-- OJO 1: ACTIVO A '0'
--   En la Nexys el segmento se ENCIENDE con un '0' y se APAGA con un '1'.
--   (Es al reves de lo que parece. Por eso el 8, que enciende todo, es 0000000.)
--
-- OJO 2: ORDEN DE LOS BITS DE SEG
--   SEG(0) = a  (pin CA de la placa)      SEG(4) = e  (pin CE)
--   SEG(1) = b  (pin CB)                  SEG(5) = f  (pin CF)
--   SEG(2) = c  (pin CC)                  SEG(6) = g  (pin CG)
--   SEG(3) = d  (pin CD)
--   Escrito como texto, el bit de la izquierda es SEG(6):  "g f e d c b a"
--   (En la practica 2 el decoder usaba el orden inverso "a b c d e f g".
--    Aqui se sigue el de la propuesta del trabajo: SEG[0] = CA.)
--
-- CODIGOS ESPECIALES:
--   "1010" (10) -> un guion "-"  (solo se enciende el segmento g)
--   cualquier otro valor 11..15 -> tambien guion (asi nunca sale basura)
--   Para APAGAR un digito entero no se usa este modulo: se usa BLANK en
--   display_mux.
--
-- INDICE (buscar con Ctrl+F):
--   [1] Librerias
--   [2] Entradas y salidas
--   [3] Tabla de verdad
----------------------------------------------------------------------------------

-- [1] LIBRERIAS -----------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;   -- tipos std_logic y std_logic_vector

-- [2] ENTRADAS Y SALIDAS --------------------------------------------------------
entity dec7seg is
    port (
        BCD : in  std_logic_vector(3 downto 0);  -- numero a dibujar (0..9)
        SEG : out std_logic_vector(6 downto 0)   -- segmentos g f e d c b a (activo a '0')
    );
end entity;

architecture Dataflow of dec7seg is
begin

    -- [3] TABLA DE VERDAD -------------------------------------------------------
    -- "with ... select" = "segun el valor de BCD, SEG vale esto".
    --                          g f e d c b a
    with BCD select
        SEG <= "1000000" when "0000",   -- 0: todo menos g
               "1111001" when "0001",   -- 1: solo b y c
               "0100100" when "0010",   -- 2: a b d e g
               "0110000" when "0011",   -- 3: a b c d g
               "0011001" when "0100",   -- 4: b c f g
               "0010010" when "0101",   -- 5: a c d f g
               "0000010" when "0110",   -- 6: a c d e f g
               "1111000" when "0111",   -- 7: a b c
               "0000000" when "1000",   -- 8: todos
               "0010000" when "1001",   -- 9: a b c d f g
               "0111111" when others;   -- 10..15: guion "-" (solo g)

end architecture;
