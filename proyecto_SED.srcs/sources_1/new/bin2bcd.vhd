----------------------------------------------------------------------------------
-- MODULO: bin2bcd
--
-- QUE ES: un convertidor de binario a "digitos decimales" (BCD).
--         Es COMBINACIONAL: no tiene reloj, la salida cambia al cambiar la entrada.
--
-- POR QUE HACE FALTA:
--   El timer cuenta en binario puro. Por ejemplo 73 decimas es 01001001.
--   Pero el display necesita cada cifra por separado: un 7 y un 3.
--   BCD = cada cifra decimal guardada en 4 bits.
--
--   Ejemplo:  BIN = 73 = "01001001"
--             BCD = "0000 0000 0111 0011"
--                     (0)  (0)  (7)  (3)    -> cifras 0, 0, 7, 3
--
-- COMO SE LEE LA SALIDA (4 digitos de 4 bits):
--   BCD(15 downto 12) = millares  (con 8 bits de entrada siempre vale 0)
--   BCD(11 downto  8) = centenas
--   BCD( 7 downto  4) = decenas
--   BCD( 3 downto  0) = unidades
--
-- UNIDADES: si BIN son decimas de segundo, 73 se lee "07.3 s".
--           El punto decimal lo pone display_ctrl / display_mux, no este modulo.
--           Maximo: 255 decimas = 25.5 s.
--
-- COMO FUNCIONA (algoritmo "double dabble", es un truco clasico):
--   1) Se prepara un registro grande: [ 16 bits de BCD | 8 bits del numero ].
--   2) Se repite 8 veces (una por cada bit del numero):
--        a) Mirar cada cifra BCD. Si vale 5 o mas, sumarle 3.
--        b) Desplazar TODO el registro 1 bit a la izquierda.
--      Cada desplazamiento "mete" un bit del numero en las cifras BCD.
--      Sumar 3 antes de duplicar corrige el salto de 9 a 10 en decimal.
--   3) Al terminar, los 16 bits de la izquierda son las cifras.
--   Es solo un bucle "for" que el sintetizador desenrolla en puertas
--   (no hay divisiones, que serian muy caras en una FPGA).
--
-- INDICE (buscar con Ctrl+F):
--   [1] Librerias
--   [2] Entradas y salidas
--   [3] Proceso de conversion
----------------------------------------------------------------------------------

-- [1] LIBRERIAS -----------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;   -- std_logic y std_logic_vector
use IEEE.NUMERIC_STD.ALL;      -- unsigned, para poder sumar y desplazar

-- [2] ENTRADAS Y SALIDAS --------------------------------------------------------
entity bin2bcd is
    port (
        BIN : in  std_logic_vector(7 downto 0);    -- numero en binario (0..255)
        BCD : out std_logic_vector(15 downto 0)    -- 4 cifras decimales de 4 bits
    );
end entity;

architecture Behavioral of bin2bcd is
begin

    -- [3] PROCESO DE CONVERSION -------------------------------------------------
    -- Se ejecuta cada vez que cambia BIN (no hay reloj).
    process (BIN)
        -- "reg" es una VARIABLE: toma el valor al instante (a diferencia de las
        -- senales). Bits 23..8 = las 4 cifras BCD, bits 7..0 = el numero.
        variable reg : unsigned(23 downto 0);
    begin
        -- Paso 1: todo a cero y se coloca el numero en los 8 bits de la derecha
        reg            := (others => '0');
        reg(7 downto 0) := unsigned(BIN);

        -- Paso 2: repetir 8 veces (una por cada bit del numero)
        for i in 0 to 7 loop

            -- 2a) Revisar las 4 cifras (d = 0 unidades ... d = 3 millares).
            --     La cifra d ocupa los bits (8+4d) hasta (11+4d).
            for d in 0 to 3 loop
                if reg(11 + 4*d downto 8 + 4*d) >= 5 then
                    reg(11 + 4*d downto 8 + 4*d) := reg(11 + 4*d downto 8 + 4*d) + 3;
                end if;
            end loop;

            -- 2b) Desplazar todo 1 bit a la izquierda
            reg := shift_left(reg, 1);

        end loop;

        -- Paso 3: las 4 cifras estan en los bits 23..8
        BCD <= std_logic_vector(reg(23 downto 8));
    end process;

end architecture;