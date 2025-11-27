library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity time_mult is
  Port(
    clk           : in  std_logic;                   
    reset         : in  std_logic;                     
    display_value : in  std_logic_vector(15 downto 0); 
    seg           : out std_logic_vector(6 downto 0);  
    anode         : out std_logic_vector(3 downto 0)   
  );
end time_mult;

architecture Behavioral of time_mult is
  signal anode_reg : std_logic_vector(3 downto 0) := "1110"; 
begin

  SelectLED : process(clk, reset)
  begin
    if reset = '1' then
      anode_reg <= "1110";            
    elsif rising_edge(clk) then
      anode_reg <= anode_reg(0) & anode_reg(3 downto 1);
    end if;
  end process;

  anode <= anode_reg;

  display : process(anode_reg, display_value)
    variable dispLED : std_logic_vector(3 downto 0);
  begin
    case anode_reg is
      when "1110" => dispLED := display_value(3  downto 0);   
      when "1101" => dispLED := display_value(7  downto 4);
      when "1011" => dispLED := display_value(11 downto 8);
      when "0111" => dispLED := display_value(15 downto 12); 
      when others => dispLED := "1110";
    end case;

    case dispLED is
      when "0000" => seg <= "1000000"; -- 0
      when "0001" => seg <= "1111001"; -- 1
      when "0010" => seg <= "0100100"; -- 2
      when "0011" => seg <= "0110000"; -- 3
      when "0100" => seg <= "0011001"; -- 4
      when "0101" => seg <= "0010010"; -- 5
      when "0110" => seg <= "0000010"; -- 6
      when "0111" => seg <= "1111000"; -- 7
      when "1000" => seg <= "0000000"; -- 8
      when "1001" => seg <= "0010000"; -- 9
      when "1010" => seg <= "1111110"; -- '-'
      when "1011" => seg <= "0011100";-- degree symbol
      when "1100" => seg <= "1111111"; -- blanks
      when "1101" => seg <= "1000110"; -- 'C'
      when "1110" => seg <= "0000110"; -- 'E'
      when "1111" => seg <= "0000111"; -- 'F 
      when others => seg <= "1111111"; 
    end case;
  end process;

end Behavioral;