library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity shift_reg is
    Port ( clk : in STD_LOGIC;
           reset : in STD_LOGIC;
           disp_temp : in STD_LOGIC_VECTOR (31 downto 0);
           disp : out STD_LOGIC_VECTOR (15 downto 0));
end entity shift_reg;

architecture Behavioral of shift_reg is

signal disp_out : std_logic_vector(31 downto 0);
signal cnt : integer := 0; 
begin

process (clk)

begin
   if clk'event and clk='1' then
    if reset = '1' then
        cnt <= 0;
        disp <= disp_temp(31 downto 16);
    else
        if (cnt = 4) then
            cnt <= 0;
        else
            cnt <= cnt + 1;
        end if;
     case (cnt) is
      when 0 =>
         disp <= disp_temp(31 downto 16);
      when 1 =>
         disp <= disp_temp(27 downto 12);
      when 2 =>
         disp <= disp_temp(23 downto 8);
      when 3 =>
         disp <= disp_temp(19 downto 4);
      when 4 =>
         disp <= disp_temp(15 downto 0);
      when others =>
         disp <= disp_temp(31 downto 16);
    end case;
   end if;
  end if;
   
end process;


end Behavioral;