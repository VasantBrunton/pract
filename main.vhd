library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity temp_circuit_main is
  Port(
       clk          : in  std_logic;                      
       reset        : in  std_logic;                      
       binary_value : in  std_logic_vector(7 downto 0);   
       mode  : in  std_logic;                      
       seg          : out std_logic_vector(6 downto 0);   
       anode        : out std_logic_vector(3 downto 0)    
  );
end temp_circuit_main;

architecture Behavioral of temp_circuit_main is

  
  component frequency_divider
    Port(
      clk    : in    std_logic;
      reset  : in    std_logic;
      clock1 : out   std_logic;           
      clock2 : out   std_logic           
    );
  end component;

  component temp_lut
    Port(
      binary_value : in  std_logic_vector(7 downto 0);
      bcd_value    : out std_logic_vector(11 downto 0)
    );
  end component;

  component time_mult
    Port(
      clk           : in  std_logic;                     
      reset         : in  std_logic;
      display_value : in  std_logic_vector(15 downto 0);  
      seg           : out std_logic_vector(6 downto 0);
      anode         : out std_logic_vector(3 downto 0)
    );
  end component;
  
  component shift_reg is
    Port ( 
      clk : in STD_LOGIC;
      reset : in STD_LOGIC;
      disp_temp : in STD_LOGIC_VECTOR (31 downto 0);
      disp : out STD_LOGIC_VECTOR (15 downto 0)
    );
  end component;
  
  component bcd_adder is
    Port(
      bcd_in : in  std_logic_vector(11 downto 0);
      bcd_sum : out std_logic_vector(11 downto 0)
    );
  end component;

  ----------------------- Signals ------------------------
  -- Frequency divider
  signal clk_1kHz : std_logic;  
  signal clk_1Hz  : std_logic;  

  -- Temperature representations
  signal bcd_in : std_logic_vector(11 downto 0);
  signal bcd_sum  : std_logic_vector(11 downto 0);
  signal display_value_sig : std_logic_vector(15 downto 0);

  -- Shift register signals
  signal disp_temp : std_logic_vector(31 downto 0);

begin

  fd_inst : frequency_divider
    port map(
      clk => clk, 
      reset => reset, 
      clock1 => clk_1kHz,
      clock2 => clk_1Hz  
    );

 
  lut_inst : temp_lut
    port map(
      binary_value => binary_value,  
      bcd_value    => bcd_in
    );


  bcd_adder_inst : bcd_adder
    port map(
      bcd_in => bcd_in,
      bcd_sum => bcd_sum
    );

----------------------------------------------------------------
  -- DISPLAY FORMATTING --- this was shift register
  ----------------------------------------------------------------
  process(bcd_in, bcd_sum, mode)
  begin
    -- CHECK FOR ERROR FIRST
    -- If the LUT says "EEE" (Out of Range), we must display EEE regardless of mode.
    if bcd_in = x"EEE" then
        if mode = '1' then
            -- Kelvin Error: [E][E][E][°][K][Blank][Blank][Blank]
            -- EEE = x"EEE"
            -- °   = "1011" (B)
            -- K   = "1111" (F)
            -- Blank = "1100" (C)
            disp_temp <= x"EEE" & "1011" & "1111" & "1100" & "1100" & "1100";
        else
            -- Celsius Error: [E][E][E][°][C][Blank][Blank][Blank]
            disp_temp <= x"EEE" & "1011" & "1101" & "1100" & "1100" & "1100";
        end if;

    -- IF NO ERROR, PROCEED NORMALLY
    else
        if mode = '1' then
          -- Kelvin mode: [Blank][0][Hundreds][Tens][Ones][°][K][Blank]
          disp_temp <= "1100" & "0000" & bcd_sum & "1011" & "1111" & "1100";
        else
          -- Celsius mode
          if bcd_in(11 downto 8) = "1010" then
            -- Negative: [Blank][A][Tens][Ones][°][C][Blank][Blank]
            disp_temp <= "1010" & bcd_in & "1011" & "1101" & "1100" & "1100";
          else
            -- Positive: [Blank][0][Hundreds][Tens][Ones][°][C][Blank][Blank]  
            disp_temp <= "1100" & bcd_in & "1011" & "1101" & "1100" & "1100";
          end if;
        end if;
    end if;
  end process; -- this was the end of shift register


  sreg_inst: shift_reg
    port map(
      clk => clk_1Hz,      
      reset => reset,
      disp_temp => disp_temp,
      disp => display_value_sig  
    );

  disp_inst : time_mult
    port map(
      clk           => clk_1kHz,
      reset         => reset,
      display_value => display_value_sig,
      seg           => seg,
      anode         => anode
    );

end Behavioral;