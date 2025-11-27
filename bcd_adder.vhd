library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity bcd_adder is
    Port (
        bcd_in  : in  std_logic_vector(11 downto 0); 
        bcd_sum : out std_logic_vector(11 downto 0)  
    );
end bcd_adder;

architecture Behavioral of bcd_adder is

   
    constant BCD_OFFSET : std_logic_vector(11 downto 0) := X"273";
   
   
    function bcd_digit_add(
        digit_A, digit_B  : std_logic_vector(3 downto 0);
        carry_in : std_logic
    ) return std_logic_vector is
        variable sum_raw : unsigned(4 downto 0);
        variable digit_A_extended, digit_B_extended, carry_extended : std_logic_vector(4 downto 0);
        variable sum_corr : unsigned(4 downto 0);
    begin
        carry_extended := "0000" & carry_in;
        digit_A_extended := "0" & digit_A;
        digit_B_extended := "0" & digit_B;

        sum_raw := unsigned(digit_A_extended) + unsigned(digit_B_extended) + unsigned(carry_extended);

     
        if sum_raw > 9 then
            sum_corr := sum_raw + 6;
        else
            sum_corr := sum_raw;
        end if;

        return std_logic_vector(sum_corr);
    end function;

begin

    process(bcd_in)
        variable ones, tens, hundreds : std_logic_vector(4 downto 0);
        variable c1, c2 : std_logic;
    begin

      
        ones := bcd_digit_add(
                    bcd_in(3 downto 0),
                    BCD_OFFSET(3 downto 0),
                    '0');

        c1 := ones(4);

        
        tens := bcd_digit_add(
                    bcd_in(7 downto 4),
                    BCD_OFFSET(7 downto 4),
                    c1);

        c2 := tens(4);

      
        hundreds := bcd_digit_add(
                        bcd_in(11 downto 8),
                        BCD_OFFSET(11 downto 8),
                        c2);

       
        bcd_sum(3 downto 0)   <= ones(3 downto 0);
        bcd_sum(7 downto 4)   <= tens(3 downto 0);
        bcd_sum(11 downto 8)  <= hundreds(3 downto 0);

    end process;

end Behavioral;