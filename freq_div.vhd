library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity Frequency_Divider is
  Port(
    clk    : in  std_logic;  
    reset  : in  std_logic;   
    clock1 : out std_logic;   
    clock2 : out std_logic    
    ); 
end Frequency_Divider;

architecture Behavioral of Frequency_Divider is
 
  signal clock1_reg : std_logic := '1';
  signal clock2_reg : std_logic := '1';
  
 
begin
  
 
  clock1 <= clock1_reg;
  clock2 <= clock2_reg; 

  
  clk_1kHz : process(clk, reset)
    variable a1 : integer range 0 to 50000; --50000000
  begin
    if reset = '1' then
      a1 := 50000; --50000
      clock1_reg <= '1';
    elsif rising_edge(clk) then
      if a1 = 0 then
        a1 := 50000; --50000
        clock1_reg <= not clock1_reg; 
      else
        a1 := a1 - 1;
      end if;
    end if;
  end process;


  clk_slow : process(clk, reset)
  variable b1: integer range 0 to 50000000;
  begin
    if reset = '1' then
      b1 := 50000000;
      clock2_reg <= '1';
    elsif rising_edge(clk) then
     
      if b1 = 0  then  
        b1 :=50000000;
        clock2_reg <= not clock2_reg;
      else
        b1 := b1- 1;
      end if;
    end if;
  end process;

end Behavioral;