----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 13.12.2026 12:27:14
-- Design Name: 
-- Module Name: fsm_color - Behavioral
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

entity fsm_color is
    port (
        CLK         : in  std_logic;
        RESET       : in  std_logic;
        START       : in  std_logic; 
        TIMER_DONE  : in  std_logic; 
        TIMER_START : out std_logic; 
        TIMER_SEL   : out std_logic; 
        LATCH_ORIG  : out std_logic; 
        LATCH_USER  : out std_logic; 
        PHASE       : out std_logic_vector(1 downto 0) 
    );
end fsm_color;

architecture Behavioral of fsm_color is

    type state_t is (
        IDLE,
        GEN,
        SHOW,
        START_GUESS,
        GUESS,
        CALC,
        RESULT
    );

    signal current_state, next_state : state_t;

begin

    
    process(CLK, RESET)
    begin
        if RESET = '0' then
            current_state <= IDLE;
        elsif rising_edge(CLK) then
            current_state <= next_state;
        end if;
    end process;

    
    process(current_state, START, TIMER_DONE)
    begin
       
        next_state  <= current_state;
        TIMER_START <= '0';
        TIMER_SEL   <= '0';
        LATCH_ORIG  <= '0';
        LATCH_USER  <= '0';
        PHASE       <= "00";

        case current_state is

            when IDLE =>
                PHASE <= "00";
                if START = '1' then
                    next_state <= GEN;
                end if;

            when GEN =>
                PHASE       <= "01";
                LATCH_ORIG  <= '1'; 
                TIMER_SEL   <= '0'; 
                TIMER_START <= '1'; 
                next_state  <= SHOW;

            when SHOW =>
                PHASE     <= "01";
                TIMER_SEL <= '0';
                if TIMER_DONE = '1' then
                    next_state <= START_GUESS;
                end if;

            when START_GUESS =>
                PHASE       <= "10";
                TIMER_SEL   <= '1'; 
                TIMER_START <= '1';
                next_state  <= GUESS;

            when GUESS =>
                PHASE     <= "10";
                TIMER_SEL <= '1';
                LATCH_USER <= '1';
                
                if (TIMER_DONE = '1' or START = '1') then
                    next_state <= CALC;
                end if;
                
            when CALC =>
                PHASE      <= "11";
                LATCH_USER <= '1'; 
                next_state <= RESULT; 

            when RESULT =>
                PHASE <= "11";
                if START = '1' then
                    next_state <= IDLE; 
                end if;

            when others =>
                next_state <= IDLE;

        end case;
    end process;

end Behavioral;